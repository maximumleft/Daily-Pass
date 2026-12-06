<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\Store;

final class JobRepository
{
    public const RUNNING = 'RUNNING';
    public const DONE = 'DONE';
    public const FAILED = 'FAILED';
    public const INTERRUPTED = 'INTERRUPTED';

    public function __construct(private Store $db) {}

    public function find(string $name): array|false
    {
        return $this->db->query('SELECT * FROM job WHERE id=?', [$name])->fetch();
    }

    public function startIfNew(string $name, string $day): bool
    {
        return $this->db->query('INSERT OR IGNORE INTO job(id,day,state) VALUES (?,?,?)',
            [$name, $day, self::RUNNING])->rowCount() > 0;
    }

    public function finish(string $name, string $state): void
    {
        $this->db->query('UPDATE job SET state=? WHERE id=?', [$state, $name]);
    }

    public function interruptRunning(): void
    {
        $this->db->query('UPDATE job SET state=? WHERE state=?', [self::INTERRUPTED, self::RUNNING]);
    }
}
