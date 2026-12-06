<?php
declare(strict_types=1);

namespace DailyPass\Shared;

final class NotificationRepository
{
    public function __construct(private Store $db) {}

    public function recordAndCheckIfLatest(string $id, string $event, string $at): bool
    {
        $inserted = $this->db->query('INSERT OR IGNORE INTO notification(subscriber,event,at) VALUES (?,?,?)',
            [$id, $event, $at])->rowCount();
        if (!$inserted) {
            return false;
        }

        $latest = $this->db->query("SELECT event, at FROM notification WHERE subscriber=?
            ORDER BY substr(at, 1, 19) DESC,
                CASE WHEN instr(at, '.') > 0 THEN substr(at, 21, 6)
                     WHEN event='UNREGISTERED' THEN 'last' ELSE '' END DESC,
                event DESC LIMIT 1", [$id])->fetch();
        return $latest['at'] === $at && $latest['event'] === $event;
    }
}
