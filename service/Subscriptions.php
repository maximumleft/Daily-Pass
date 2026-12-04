<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Input, Problem, Store};

final class Subscriptions
{
    public function __construct(private Store $db) {}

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

    public function current(string $id): array|false
    {
        return $this->db->query('SELECT * FROM subscriber WHERE id=?', [$id])->fetch();
    }

    public function change(string $id, string $state, string $time): void
    {
        $this->db->query('INSERT INTO subscriber (id,state,changed) VALUES (?,?,?) ON CONFLICT(id) DO UPDATE SET
            state=excluded.state, changed=excluded.changed', [$id, $state, $time]);
    }

    public function register(string $id): void
    {
        $this->locked($id, function () use ($id) {
            $state = $this->current($id)['state'] ?? null;
            if ($state === 'ACTIVE') {
                return;
            }
            Problem::check($state !== 'WELCOME_UNCONFIRMED', 'Welcome SMS outcome requires reconciliation', 503);
            if ($state !== 'ACTIVATING') {
                Carrier::subscription($id, true);
                $this->db->atomic(function () use ($id) {
                    $this->change($id, 'ACTIVATING', Input::now());
                    $this->db->query('UPDATE subscriber SET goodbye=NULL WHERE id=?', [$id]);
                });
            }

            $this->change($id, 'WELCOME_UNCONFIRMED', Input::now());
            $code = Carrier::sendSms($id, 'Welcome to Daily Pass');
            if ($code === 'S1000') {
                $this->change($id, 'ACTIVE', Input::now());
            } elseif (Carrier::smsWasRejected($code)) {
                $this->change($id, 'ACTIVATING', Input::now());
            }
            Problem::check($code === 'S1000', 'Operator did not confirm welcome SMS', 502);
        });
    }

    public function stop(string $id): void
    {
        $this->locked($id, function () use ($id) {
            $row = $this->current($id);
            if (($row['goodbye'] ?? null) === null) {
                $this->db->atomic(function () use ($id) {
                    $this->change($id, 'STOPPING', Input::now());
                    $this->db->query("UPDATE subscriber SET goodbye='PENDING' WHERE id=?", [$id]);
                });
                $row = $this->current($id);
            }
            if ($row['state'] === 'STOPPING') {
                Carrier::subscription($id, false);
                if (getenv('UNREGISTER_BLOCKS_PENDING_DEBITS') !== '1') {
                    $unresolved = $this->db->query("SELECT 1 FROM attempt WHERE subscriber=?
                        AND status NOT IN ('S1000','E1308','E1318','E1326') LIMIT 1", [$id])->fetchColumn();
                    Problem::check(!$unresolved, 'Debit outcome requires reconciliation', 503);
                }
                $this->change($id, 'INACTIVE', Input::now());
            }
            if ($row['goodbye'] === 'SENT') {
                return;
            }
            Problem::check($row['goodbye'] === 'PENDING', 'Goodbye SMS outcome requires reconciliation', 503);
            $this->db->query("UPDATE subscriber SET goodbye='SENDING' WHERE id=?", [$id]);
            $code = Carrier::sendSms($id, 'Goodbye from Daily Pass');
            if ($code === 'S1000' || Carrier::smsWasRejected($code)) {
                $this->db->query('UPDATE subscriber SET goodbye=? WHERE id=?', [$code === 'S1000' ? 'SENT' : 'PENDING', $id]);
            }
            Problem::check($code === 'S1000', 'Operator rejected goodbye SMS', 502);
        });
    }

    public function notify(array $body): void
    {
        $id = Input::subscriber($body['subscriberId'] ?? null);
        $event = $body['status'] ?? null;
        Problem::check(in_array($event, ['REGISTERED', 'UNREGISTERED'], true), 'Unsupported subscription event');
        $at = Input::eventTime($body['timeStamp'] ?? null);
        $this->locked($id, fn () => $this->db->atomic(function () use ($id, $event, $at) {
            $fresh = $this->db->query('INSERT OR IGNORE INTO notification VALUES (?,?,?)', [$id, $event, $at])->rowCount();
            $row = $this->current($id);
            if (!$fresh || ($row['goodbye'] ?? null) !== null) {
                return;
            }
            $last = $row['eventAt'] ?? '';
            $precision = str_contains($at, '.') && str_contains($last, '.') ? 26 : 19;
            $order = strncmp($at, $last, $precision);
            $register = $event === 'REGISTERED';
            if ($order < 0 || ($register && $order === 0 && $row['state'] === 'INACTIVE')
                || ($register && ($row['state'] ?? null) === 'SUSPENDED')) {
                return;
            }
            $welcomeOutstanding = in_array($row['state'] ?? null, ['ACTIVATING', 'WELCOME_UNCONFIRMED'], true);
            if (!$register || !$welcomeOutstanding) {
                $this->change($id, $register ? 'ACTIVE' : 'INACTIVE', Input::now());
            }
            $this->db->query('UPDATE subscriber SET eventAt=? WHERE id=?', [$at, $id]);
        }));
    }
}
