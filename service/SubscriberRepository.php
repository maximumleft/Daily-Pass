<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\Store;
use PDO;

final class SubscriberRepository
{
    public const ACTIVATING = 'ACTIVATING';
    public const WELCOME_UNCONFIRMED = 'WELCOME_UNCONFIRMED';
    public const ACTIVE = 'ACTIVE';
    public const STOPPING = 'STOPPING';
    public const INACTIVE = 'INACTIVE';
    public const SUSPENDED = 'SUSPENDED';

    public function __construct(private Store $db) {}

    public function find(string $id): array|false
    {
        return $this->db->query('SELECT * FROM subscriber WHERE id=?', [$id])->fetch();
    }

    public function activeIds(): array
    {
        return $this->db->query('SELECT id FROM subscriber WHERE state=? ORDER BY id', [self::ACTIVE])->fetchAll(PDO::FETCH_COLUMN);
    }

    public function changeState(string $id, string $state, string $time): void
    {
        $this->db->query('INSERT INTO subscriber (id,state,changed) VALUES (?,?,?) ON CONFLICT(id) DO UPDATE SET
            state=excluded.state, changed=excluded.changed', [$id, $state, $time]);
    }

    public function setGoodbyeStatus(string $id, ?string $status): void
    {
        $this->db->query('UPDATE subscriber SET goodbye=? WHERE id=?', [$status, $id]);
    }
}
