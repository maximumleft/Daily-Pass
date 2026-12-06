<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\{Carrier, Input, NotificationRepository, Problem, Store};

final class Operator
{
    private const CODES = [
        Carrier::SUCCESS => 'Success',
        Carrier::INSUFFICIENT_BALANCE => 'Insufficient balance',
        Carrier::PERMANENT_CHARGING_ERROR => 'Permanent charging error',
        Carrier::DUPLICATE_REQUEST => 'Duplicate request',
        Carrier::RATE_LIMIT_EXCEEDED => 'Transaction limit exceeded',
    ];
    private const FAULTS = [
        'none', 'holdBeforeDebit', 'loseReply', 'loseSmsReply', 'omitReference', 'rejectSms', 'rejectSubscription',
    ];

    public function __construct(
        private Store $db,
        private BehaviorRepository $behavior,
        private DebitRepository $debits,
        private SubscriberRepository $subscribers,
        private NotificationRepository $notifications
    ) {}

    public function configure(string $id, array $body): void
    {
        $codes = $body['codes'] ?? [Carrier::SUCCESS];
        $hold = $body['hold'] ?? false;
        $fault = $body['fault'] ?? 'none';
        $this->validateResponseCodes($codes);
        Problem::check(is_bool($hold) && in_array($fault, self::FAULTS, true), 'Invalid fault settings');
        $this->behavior->configure($id, $codes, $hold, $fault);
    }

    private function validateResponseCodes(mixed $codes): void
    {
        Problem::check(is_array($codes) && array_is_list($codes) && count($codes) > 0 && count($codes) <= 50, 'Invalid response codes');
        foreach ($codes as $code) {
            Problem::check(is_string($code) && isset(self::CODES[$code]), 'Invalid response codes');
        }
    }

    private function reply(string $code, array $fields = []): array
    {
        return ['statusCode' => $code, 'statusDetail' => self::CODES[$code]] + $fields;
    }

    public function subscribe(array $body): array
    {
        $id = Input::subscriber($body['subscriberId'] ?? null);
        $action = $body['action'] ?? null;
        Problem::check(in_array($action, ['0', '1'], true), 'Invalid subscription action');
        if (($this->behavior->find($id)['fault'] ?? null) === 'rejectSubscription') {
            return $this->reply(Carrier::PERMANENT_CHARGING_ERROR);
        }
        $state = $action === '1' ? Carrier::REGISTERED : Carrier::UNREGISTERED;
        $requestId = bin2hex(random_bytes(16));
        return $this->db->atomic(function () use ($id, $state, $requestId) {
            $at = Input::now();
            if ($state === Carrier::REGISTERED) {
                $renewal = $this->subscribers->exists($id);
                $this->notifications->openPeriod($id, $requestId, $renewal ? $at : null);
            }
            $this->changeSubscription($id, $state, $state === Carrier::UNREGISTERED);
            return $this->reply(Carrier::SUCCESS, [
                'version' => '1.0', 'requestId' => $requestId, 'subscriptionStatus' => $state, 'timeStamp' => $at,
            ]);
        });
    }

    public function applyNotification(string $id, mixed $event, mixed $timestamp): ?string
    {
        if (!in_array($event, [Carrier::REGISTERED, Carrier::UNREGISTERED], true)) {
            return null;
        }
        try {
            $at = Input::eventTime($timestamp);
        } catch (Problem) {
            return null;
        }
        return $this->db->atomic(function () use ($id, $event, $at) {
            if ($this->notifications->recordAndCheckIfLatest($id, $event, $at) && !$this->subscribers->explicitlyStopped($id)) {
                $this->changeSubscription($id, $event, false);
            }
            return $this->notifications->origin($id, $event, $at);
        });
    }

    private function changeSubscription(string $id, string $state, bool $stopped): void
    {
        $this->subscribers->setSubscription($id, $state, $stopped);
        if ($state === Carrier::UNREGISTERED) {
            $this->debits->revokePending($id);
        }
    }

    public function sms(array $body): array
    {
        $recipients = $body['destinationAddresses'] ?? null;
        $message = $body['message'] ?? null;
        Problem::check(is_array($recipients) && array_is_list($recipients) && $recipients && is_string($message) && $message !== '', 'Invalid SMS');
        $result = $this->db->atomic(fn () => $this->deliverSms($recipients, $message));
        Problem::check(($this->behavior->find($recipients[0])['fault'] ?? null) !== 'loseSmsReply', 'SMS acknowledgement unavailable', 503);
        return $result;
    }

    private function deliverSms(array $recipients, string $message): array
    {
        foreach ($recipients as $recipient) {
            $id = Input::subscriber($recipient);
            if (($this->behavior->find($id)['fault'] ?? '') === 'rejectSms') {
                return $this->reply(Carrier::PERMANENT_CHARGING_ERROR);
            }
        }
        foreach ($recipients as $id) {
            $this->subscribers->recordSms($id, $message);
        }
        return $this->reply(Carrier::SUCCESS);
    }

    public function debit(array $body): array
    {
        [$id, $amount, $key] = $this->parseDebitRequest($body);
        $request = $this->debits->receive($id, $key);
        $this->waitBeforeSettlement($id);

        [$reply, $settings] = $this->db->atomic(fn () => $this->settleDebit($id, $amount, $key, $request));
        $this->waitForDebitReply($id, $settings);
        return $reply;
    }

    private function parseDebitRequest(array $body): array
    {
        $id = Input::subscriber($body['subscriberId'] ?? null);
        $amount = Input::amount($body['amount'] ?? null);
        $key = $body['externalTrxId'] ?? null;
        Problem::check(is_string($key) && $key !== '' && strlen($key) <= 128, 'Invalid externalTrxId');
        $mobileAccount = ($body['paymentInstrumentName'] ?? null) === 'Mobile Account';
        Problem::check(($body['currency'] ?? null) === 'XTS' && $mobileAccount, 'Invalid payment instrument or currency');
        return [$id, $amount, $key];
    }

    private function waitBeforeSettlement(string $id): void
    {
        if (($this->behavior->find($id)['fault'] ?? null) === 'holdBeforeDebit') {
            Input::wait(fn () => $this->behavior->find($id)['fault'] !== 'holdBeforeDebit', 45);
        }
    }

    private function settleDebit(string $id, string $amount, string $key, int $request): array
    {
        $settings = $this->behavior->find($id);
        $fields = ['externalTrxId' => $key, 'timeStamp' => Input::now()];
        $day = substr($fields['timeStamp'], 0, 10);
        $code = $this->nextDebitStatus($id, $key, $request, $day, $settings['codes'] ?? [Carrier::SUCCESS]);
        if ($code === Carrier::SUCCESS) {
            $reference = sprintf('%032x', $request);
            $this->debits->recordCharge($key, $id, $amount, $reference, $fields['timeStamp']);
            if (($settings['fault'] ?? null) !== 'omitReference') {
                $fields += ['referenceId' => $reference, 'internalTrxId' => $reference];
            }
        }
        $this->debits->finish($request, $code);
        return [$this->reply($code, $fields), $settings];
    }

    private function nextDebitStatus(string $id, string $key, int $request, string $day, array $codes): string
    {
        if ($this->debits->hasCharge($key)) {
            return Carrier::DUPLICATE_REQUEST;
        }
        if ($this->subscribers->isUnregistered($id) || $this->debits->isRevoked($request)) {
            return Carrier::PERMANENT_CHARGING_ERROR;
        }
        if ($this->debits->chargedOn($id, $day)) {
            return Carrier::RATE_LIMIT_EXCEEDED;
        }
        $code = array_shift($codes);
        if ($codes) {
            $this->behavior->setRemainingCodes($id, $codes);
        }
        return $code;
    }

    private function waitForDebitReply(string $id, array|false $settings): void
    {
        if ($settings['hold'] ?? false) {
            Input::wait(fn () => !$this->behavior->find($id)['hold'], 10);
        }
        Problem::check(($settings['fault'] ?? null) !== 'loseReply', 'Response unavailable after processing', 503);
    }
}
