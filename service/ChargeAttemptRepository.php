<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Store};

final class ChargeAttemptRepository
{
    public const PENDING = 'PENDING';
    public const UNKNOWN = 'UNKNOWN';
    public const RECEIPT_SENT = 'SENT';
    public const RECEIPT_UNCONFIRMED = 'UNCONFIRMED';

    public function __construct(private Store $db) {}

    public function latest(string $subscriber, string $day): array|false
    {
        return $this->db->query('SELECT sequence,retryAt FROM attempt WHERE subscriber=? AND day=?
            ORDER BY sequence DESC LIMIT 1', [$subscriber, $day])->fetch();
    }

    public function createPending(string $subscriber, string $day, int $sequence, string $key, string $started): int
    {
        return $this->db->query('INSERT INTO attempt(subscriber,day,sequence,externalTrxId,status,started)
            VALUES (?,?,?,?,?,?) RETURNING id', [$subscriber, $day, $sequence, $key, self::PENDING, $started])->fetchColumn();
    }

    public function chargedOn(string $subscriber, string $day): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM attempt WHERE subscriber=? AND substr(settledAt, 1, 10)=? LIMIT 1',
            [$subscriber, $day])->fetchColumn();
    }

    public function recordResult(int $id, string $code, mixed $reference, ?float $retryAt, ?string $settledAt): void
    {
        $this->db->query('UPDATE attempt SET status=?,referenceId=?,retryAt=?,settledAt=? WHERE id=?',
            [$code, $reference, $retryAt, $settledAt, $id]);
    }

    public function recordReceipt(int $id, string $status): void
    {
        $this->db->query('UPDATE attempt SET receipt=? WHERE id=?', [$status, $id]);
    }

    public function hasUnresolved(string $subscriber): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM attempt WHERE subscriber=? AND status NOT IN (?,?,?,?) LIMIT 1', [
            $subscriber,
            Carrier::SUCCESS,
            Carrier::PERMANENT_CHARGING_ERROR,
            Carrier::RATE_LIMIT_EXCEEDED,
            Carrier::INSUFFICIENT_BALANCE,
        ])->fetchColumn();
    }

    public function history(string $subscriber, mixed $day): array
    {
        return $this->db->query('SELECT day,sequence,status,externalTrxId,referenceId,started,retryAt,receipt,settledAt
            FROM attempt WHERE subscriber=? AND (? IS NULL OR day=?) ORDER BY id', [$subscriber, $day, $day])->fetchAll();
    }

    public function markPendingAsUnknown(): void
    {
        $this->db->query('UPDATE attempt SET status=? WHERE status=?', [self::UNKNOWN, self::PENDING]);
    }
}
