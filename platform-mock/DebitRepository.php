<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\Store;

final class DebitRepository
{
    public const RECEIVED = 'RECEIVED';
    public const REVOKED = 'REVOKED';

    public function __construct(private Store $db) {}

    public function receive(string $subscriber, string $key): int
    {
        return $this->db->query('INSERT INTO request(subscriber,externalTrxId,status) VALUES (?,?,?) RETURNING id',
            [$subscriber, $key, self::RECEIVED])->fetchColumn();
    }

    public function revokePending(string $subscriber): void
    {
        $this->db->query('UPDATE request SET status=? WHERE subscriber=? AND status=?', [self::REVOKED, $subscriber, self::RECEIVED]);
    }

    public function isRevoked(int $request): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM request WHERE id=? AND status=?', [$request, self::REVOKED])->fetchColumn();
    }

    public function hasCharge(string $key): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM debit WHERE externalTrxId=?', [$key])->fetchColumn();
    }

    public function chargedOn(string $subscriber, string $day): bool
    {
        return (bool) $this->db->query('SELECT 1 FROM debit WHERE subscriber=? AND substr(at, 1, 10)=? LIMIT 1',
            [$subscriber, $day])->fetchColumn();
    }

    public function recordCharge(string $key, string $subscriber, string $amount, string $reference, string $time): void
    {
        $this->db->query('INSERT INTO debit(externalTrxId,subscriber,amount,referenceId,at) VALUES (?,?,?,?,?)',
            [$key, $subscriber, $amount, $reference, $time]);
    }

    public function finish(int $request, string $code): void
    {
        $this->db->query('UPDATE request SET status=? WHERE id=?', [$code, $request]);
    }
}
