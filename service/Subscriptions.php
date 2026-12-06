<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Input, NotificationRepository, Problem, Store};

final class Subscriptions
{
    private const GOODBYE_PENDING = 'PENDING';
    private const GOODBYE_SENDING = 'SENDING';
    private const GOODBYE_SENT = 'SENT';

    public function __construct(
        private Store $db,
        private SubscriberRepository $subscribers,
        private ChargeAttemptRepository $attempts,
        private NotificationRepository $notifications
    ) {}

    public function locked(string $id, callable $work): mixed
    {
        $handle = fopen('/data/lock-' . substr(hash('sha256', $id), 0, 3), 'c');
        Problem::check($handle && flock($handle, LOCK_EX), 'Subscriber lock unavailable', 503);
        try {
            return $work();
        } finally {
            fclose($handle);
        }
    }

    public function register(string $id): void
    {
        $this->locked($id, function () use ($id) {
            $state = $this->subscribers->find($id)['state'] ?? null;
            if ($state === SubscriberRepository::ACTIVE) {
                return;
            }
            Problem::check($state !== SubscriberRepository::WELCOME_UNCONFIRMED, 'Welcome SMS outcome requires reconciliation', 503);
            if ($state !== SubscriberRepository::ACTIVATING) {
                $this->startRegistration($id, $state !== null);
            }
            $this->sendWelcome($id);
        });
    }

    private function startRegistration(string $id, bool $renewal): void
    {
        $started = Input::now();
        $confirmation = Carrier::subscription($id, true);
        $at = $renewal ? Input::eventTime($confirmation['timeStamp'] ?? $started) : null;
        $this->db->atomic(function () use ($id, $confirmation, $at) {
            $this->notifications->openPeriod($id, $confirmation['requestId'], $at);
            $this->subscribers->changeState($id, SubscriberRepository::ACTIVATING, Input::now());
            $this->subscribers->setGoodbyeStatus($id, null);
        });
    }

    private function sendWelcome(string $id): void
    {
        $this->subscribers->changeState($id, SubscriberRepository::WELCOME_UNCONFIRMED, Input::now());
        $code = Carrier::sendSms($id, 'Welcome to Daily Pass');
        if ($code === Carrier::SUCCESS) {
            $this->subscribers->changeState($id, SubscriberRepository::ACTIVE, Input::now());
        } elseif (Carrier::smsWasRejected($code)) {
            $this->subscribers->changeState($id, SubscriberRepository::ACTIVATING, Input::now());
        }
        Problem::check($code === Carrier::SUCCESS, 'Operator did not confirm welcome SMS', 502);
    }

    public function stop(string $id): void
    {
        $this->locked($id, function () use ($id) {
            $subscriber = $this->prepareCancellation($id);
            if ($subscriber['state'] === SubscriberRepository::STOPPING) {
                $this->confirmCancellation($id);
            }
            $this->sendGoodbye($id, $subscriber['goodbye']);
        });
    }

    private function prepareCancellation(string $id): array
    {
        $subscriber = $this->subscribers->find($id);
        if (($subscriber['goodbye'] ?? null) !== null) {
            return $subscriber;
        }
        $this->db->atomic(function () use ($id) {
            $this->subscribers->changeState($id, SubscriberRepository::STOPPING, Input::now());
            $this->subscribers->setGoodbyeStatus($id, self::GOODBYE_PENDING);
        });
        return $this->subscribers->find($id);
    }

    private function confirmCancellation(string $id): void
    {
        Carrier::subscription($id, false);
        if (getenv('UNREGISTER_BLOCKS_PENDING_DEBITS') !== '1') {
            Problem::check(!$this->attempts->hasUnresolved($id), 'Debit outcome requires reconciliation', 503);
        }
        $this->subscribers->changeState($id, SubscriberRepository::INACTIVE, Input::now());
    }

    private function sendGoodbye(string $id, string $status): void
    {
        if ($status === self::GOODBYE_SENT) {
            return;
        }
        Problem::check($status === self::GOODBYE_PENDING, 'Goodbye SMS outcome requires reconciliation', 503);
        $this->subscribers->setGoodbyeStatus($id, self::GOODBYE_SENDING);
        $code = Carrier::sendSms($id, 'Goodbye from Daily Pass');
        if ($code === Carrier::SUCCESS || Carrier::smsWasRejected($code)) {
            $deliveryStatus = $code === Carrier::SUCCESS ? self::GOODBYE_SENT : self::GOODBYE_PENDING;
            $this->subscribers->setGoodbyeStatus($id, $deliveryStatus);
        }
        Problem::check($code === Carrier::SUCCESS, 'Operator rejected goodbye SMS', 502);
    }

    public function notify(array $body): void
    {
        $id = Input::subscriber($body['subscriberId'] ?? null);
        $event = $body['status'] ?? null;
        Problem::check(in_array($event, [Carrier::REGISTERED, Carrier::UNREGISTERED], true), 'Unsupported subscription event');
        $at = Input::eventTime($body['timeStamp'] ?? null);
        $origin = $body['subscriptionRequestId'] ?? null;
        Problem::check($origin === null || is_string($origin), 'Invalid subscription request ID');
        $this->locked($id, function () use ($id, $event, $at, $origin) {
            $this->db->atomic(fn () => $this->applyNotification($id, $event, $at, $origin));
        });
    }

    private function applyNotification(string $id, string $event, string $at, ?string $origin): void
    {
        if (!$this->notifications->recordAndCheckIfLatest($id, $event, $at, $origin)) {
            return;
        }
        $subscriber = $this->subscribers->find($id);
        if (($subscriber['goodbye'] ?? null) !== null) {
            return;
        }
        if ($event === Carrier::REGISTERED && in_array($subscriber['state'] ?? null, [
            SubscriberRepository::ACTIVATING, SubscriberRepository::WELCOME_UNCONFIRMED, SubscriberRepository::SUSPENDED,
        ], true)) {
            return;
        }
        $state = $event === Carrier::REGISTERED ? SubscriberRepository::ACTIVE : SubscriberRepository::INACTIVE;
        $this->subscribers->changeState($id, $state, Input::now());
    }
}
