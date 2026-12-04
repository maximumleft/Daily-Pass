<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\{Input, Problem, Store};
use PDO;

final class Operator
{
    private const CODES = ['S1000' => 'Success', 'E1326' => 'Insufficient balance', 'E1308' => 'Permanent charging error',
        'E1337' => 'Duplicate request', 'E1318' => 'Transaction limit exceeded'];

    public function __construct(private Store $db) {}

    private function settings(string $id): array|false
    {
        return $this->db->query('SELECT * FROM behavior WHERE subscriber=?', [$id])->fetch();
    }

    public function configure(string $id, array $body): void
    {
        $codes = $body['codes'] ?? ['S1000'];
        $hold = $body['hold'] ?? false;
        $fault = $body['fault'] ?? 'none';
        Problem::check(is_array($codes) && array_is_list($codes) && count($codes) > 0 && count($codes) <= 50, 'Invalid response codes');
        foreach ($codes as $code) {
            Problem::check(is_string($code) && isset(self::CODES[$code]), 'Invalid response codes');
        }
        Problem::check(is_bool($hold) && in_array($fault, ['none', 'holdBeforeDebit', 'loseReply', 'loseSmsReply', 'omitReference', 'rejectSms', 'rejectSubscription'], true),
            'Invalid fault settings');
        $this->db->query('INSERT OR REPLACE INTO behavior VALUES (?,?,?,?)', [$id, json_encode($codes), (int) $hold, $fault]);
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
        if (($this->settings($id)['fault'] ?? null) === 'rejectSubscription') {
            return $this->reply('E1308');
        }
        $state = $action === '1' ? 'REGISTERED' : 'UNREGISTERED';
        $this->db->atomic(function () use ($id, $state) {
            $this->db->query('INSERT OR REPLACE INTO subscription VALUES (?,?)', [$id, $state]);
            if ($state === 'UNREGISTERED') {
                $this->db->query("UPDATE request SET status='REVOKED' WHERE subscriber=? AND status='RECEIVED'", [$id]);
            }
        });
        return $this->reply('S1000', ['version' => '1.0', 'requestId' => bin2hex(random_bytes(16)), 'subscriptionStatus' => $state]);
    }

    public function sms(array $body): array
    {
        $recipients = $body['destinationAddresses'] ?? null;
        $message = $body['message'] ?? null;
        Problem::check(is_array($recipients) && array_is_list($recipients) && $recipients && is_string($message) && $message !== '', 'Invalid SMS');
        $result = $this->db->atomic(function () use ($recipients, $message) {
            foreach ($recipients as $recipient) {
                $id = Input::subscriber($recipient);
                if (($this->settings($id)['fault'] ?? '') === 'rejectSms') {
                    return $this->reply('E1308');
                }
            }
            foreach ($recipients as $id) {
                $this->db->query('INSERT INTO sms(subscriber,message) VALUES (?,?)', [$id, $message]);
            }
            return $this->reply('S1000');
        });
        Problem::check(($this->settings($recipients[0])['fault'] ?? null) !== 'loseSmsReply', 'SMS acknowledgement unavailable', 503);
        return $result;
    }

    public function debit(array $body): array
    {
        $id = Input::subscriber($body['subscriberId'] ?? null);
        $amount = Input::amount($body['amount'] ?? null);
        $key = $body['externalTrxId'] ?? null;
        Problem::check(is_string($key) && $key !== '' && strlen($key) <= 128, 'Invalid externalTrxId');
        Problem::check(($body['currency'] ?? null) === 'XTS' && ($body['paymentInstrumentName'] ?? null) === 'Mobile Account',
            'Invalid payment instrument or currency');

        $request = $this->db->query("INSERT INTO request(subscriber,externalTrxId,status) VALUES (?,?,'RECEIVED') RETURNING id",
            [$id, $key])->fetchColumn();
        if (($this->settings($id)['fault'] ?? null) === 'holdBeforeDebit') {
            Input::wait(fn () => $this->settings($id)['fault'] !== 'holdBeforeDebit', 45);
        }
        [$response, $settings] = $this->db->atomic(function () use ($id, $amount, $key, $request) {
            $settings = $this->settings($id);
            $codes = json_decode($settings['codes'] ?? '["S1000"]', true, flags: JSON_THROW_ON_ERROR);
            $fields = ['externalTrxId' => $key, 'timeStamp' => Input::now()];
            if ($this->db->query('SELECT 1 FROM debit WHERE externalTrxId=?', [$key])->fetchColumn()) {
                $code = 'E1337';
            } elseif ($this->db->query("SELECT 1 FROM subscription WHERE subscriber=? AND state='UNREGISTERED'", [$id])->fetchColumn()
                || $this->db->query("SELECT 1 FROM request WHERE id=? AND status='REVOKED'", [$request])->fetchColumn()) {
                $code = 'E1308';
            } else {
                $code = array_shift($codes);
                if ($codes) {
                    $this->db->query('UPDATE behavior SET codes=? WHERE subscriber=?', [json_encode($codes), $id]);
                }
                if ($code === 'S1000') {
                    $reference = bin2hex(random_bytes(16));
                    $this->db->query('INSERT INTO debit VALUES (?,?,?,?,?)', [$key, $id, $amount, $reference, $fields['timeStamp']]);
                    if (($settings['fault'] ?? null) !== 'omitReference') {
                        $fields += ['referenceId' => $reference, 'internalTrxId' => $reference];
                    }
                }
            }
            $this->db->query('UPDATE request SET status=? WHERE id=?', [$code, $request]);
            return [$this->reply($code, $fields), $settings];
        });
        if ($settings['hold'] ?? false) {
            Input::wait(fn () => !$this->settings($id)['hold'], 10);
        }
        Problem::check(($settings['fault'] ?? null) !== 'loseReply', 'Response unavailable after processing', 503);
        return $response;
    }

    public function ledger(string $id): array
    {
        $charges = $this->db->query('SELECT externalTrxId,referenceId,amount FROM debit WHERE subscriber=? ORDER BY rowid', [$id])->fetchAll();
        $calls = $this->db->query('SELECT externalTrxId,status FROM request WHERE subscriber=? ORDER BY id', [$id])->fetchAll();
        $messages = $this->db->query('SELECT message FROM sms WHERE subscriber=? ORDER BY id', [$id])->fetchAll(PDO::FETCH_COLUMN);
        $state = $this->db->query('SELECT state FROM subscription WHERE subscriber=?', [$id])->fetchColumn();
        return ['subscription' => $state ?: null, 'chargeCount' => count($charges), 'charges' => $charges,
            'requestCount' => count($calls), 'requestKeys' => count(array_unique(array_column($calls, 'externalTrxId'))),
            'codes' => array_column($calls, 'status'), 'sms' => $messages, 'smsCount' => count($messages)];
    }
}
