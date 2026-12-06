<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\{Carrier, Store};

final class SubscriberRepository
{
    public function __construct(private Store $db) {}

    public function setSubscription(string $subscriber, string $state, bool $stopped): void
    {
        $this->db->query('INSERT INTO subscription(subscriber,state,stopped) VALUES (?,?,?)
            ON CONFLICT(subscriber) DO UPDATE SET state=excluded.state, stopped=excluded.stopped',
            [$subscriber, $state, (int) $stopped]);
    }

    public function exists(string $subscriber): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM subscription WHERE subscriber=?', [$subscriber])->fetchColumn();
    }

    public function explicitlyStopped(string $subscriber): bool
    {
        return (bool) $this->db->query('SELECT stopped FROM subscription WHERE subscriber=?', [$subscriber])->fetchColumn();
    }

    public function isUnregistered(string $subscriber): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM subscription WHERE subscriber=? AND state=?', [$subscriber, Carrier::UNREGISTERED])->fetchColumn();
    }

    public function recordSms(string $subscriber, string $message): void
    {
        $this->db->query('INSERT INTO sms(subscriber,message) VALUES (?,?)', [$subscriber, $message]);
    }
}
