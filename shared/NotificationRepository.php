<?php
declare(strict_types=1);

namespace DailyPass\Shared;

final class NotificationRepository
{
    public function __construct(private Store $db) {}

    public function openPeriod(string $id, string $requestId, ?string $startedAt): void
    {
        $this->db->query('INSERT INTO subscription_period(subscriber,requestId,startedAt) VALUES (?,?,?)
            ON CONFLICT(subscriber) DO UPDATE SET requestId=excluded.requestId, startedAt=excluded.startedAt',
            [$id, $requestId, $startedAt]);
    }

    public function origin(string $id, string $event, string $at): string
    {
        return $this->db->query('SELECT requestId FROM notification WHERE subscriber=? AND event=? AND at=?',
            [$id, $event, $at])->fetchColumn();
    }

    public function recordAndCheckIfLatest(string $id, string $event, string $at, ?string $origin = null): bool
    {
        $period = $this->db->query('SELECT requestId, startedAt FROM subscription_period WHERE subscriber=?', [$id])->fetch();
        $current = $period['requestId'] ?? '';
        $origin ??= $current;
        $inserted = $this->db->query('INSERT OR IGNORE INTO notification(subscriber,event,at,requestId) VALUES (?,?,?,?)',
            [$id, $event, $at, $origin])->rowCount();
        if (!$inserted || $origin !== $current || $this->precedesPeriod($at, $period['startedAt'] ?? null)) {
            return false;
        }

        $latest = $this->db->query("SELECT event, at FROM notification WHERE subscriber=? AND requestId=?
            ORDER BY substr(at, 1, 19) DESC,
                CASE WHEN instr(at, '.') > 0 THEN substr(at, 21, 6)
                     WHEN event='UNREGISTERED' THEN 'last' ELSE '' END DESC,
                event DESC LIMIT 1", [$id, $current])->fetch();
        return $latest['at'] === $at && $latest['event'] === $event;
    }

    private function precedesPeriod(string $at, ?string $start): bool
    {
        $precision = str_contains($at, '.') ? 26 : 19;
        return $start !== null && strncmp($at, $start, $precision) < 0;
    }
}
