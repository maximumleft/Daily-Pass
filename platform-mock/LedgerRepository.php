<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\Store;
use PDO;

final class LedgerRepository
{
    public function __construct(private Store $db) {}

    public function forSubscriber(string $id): array
    {
        $charges = $this->chargesFor($id);
        $requests = $this->requestsFor($id);
        $messages = $this->messagesFor($id);

        return [
            'subscription' => $this->subscriptionState($id),
            'chargeCount' => count($charges),
            'charges' => $charges,
            'requestCount' => count($requests),
            'requestKeys' => count(array_unique(array_column($requests, 'externalTrxId'))),
            'codes' => array_column($requests, 'status'),
            'sms' => $messages,
            'smsCount' => count($messages),
        ];
    }

    private function chargesFor(string $id): array
    {
        return $this->db->query('SELECT externalTrxId,referenceId,amount,at FROM debit WHERE subscriber=? ORDER BY rowid', [$id])->fetchAll();
    }

    private function requestsFor(string $id): array
    {
        return $this->db->query('SELECT externalTrxId,status FROM request WHERE subscriber=? ORDER BY id', [$id])->fetchAll();
    }

    private function messagesFor(string $id): array
    {
        return $this->db->query('SELECT message FROM sms WHERE subscriber=? ORDER BY id', [$id])->fetchAll(PDO::FETCH_COLUMN);
    }

    private function subscriptionState(string $id): ?string
    {
        return $this->db->query('SELECT state FROM subscription WHERE subscriber=?', [$id])->fetchColumn() ?: null;
    }
}
