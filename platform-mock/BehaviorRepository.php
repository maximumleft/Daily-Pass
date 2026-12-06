<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\Store;

final class BehaviorRepository
{
    public function __construct(private Store $db) {}

    public function find(string $subscriber): array|false
    {
        $settings = $this->db->query('SELECT * FROM behavior WHERE subscriber=?', [$subscriber])->fetch();
        if ($settings !== false) {
            $settings['codes'] = json_decode($settings['codes'], true, flags: JSON_THROW_ON_ERROR);
        }
        return $settings;
    }

    public function configure(string $subscriber, array $codes, bool $hold, string $fault): void
    {
        $this->db->query('INSERT OR REPLACE INTO behavior(subscriber,codes,hold,fault) VALUES (?,?,?,?)',
            [$subscriber, json_encode($codes), (int) $hold, $fault]);
    }

    public function setRemainingCodes(string $subscriber, array $codes): void
    {
        $this->db->query('UPDATE behavior SET codes=? WHERE subscriber=?', [json_encode($codes), $subscriber]);
    }
}
