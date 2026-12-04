<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Input, Problem, Store};
use PDO;

final class Billing
{
    private string $fee;
    private float $backoff;

    public function __construct(private Store $db, private Subscriptions $subscriptions)
    {
        $this->fee = Input::amount(getenv('DAILY_FEE'));
        $this->backoff = (float) getenv('RETRY_SECONDS');
        Problem::check($this->backoff > 0 && $this->backoff <= 3600, 'Invalid retry interval');
    }

    public function job(string $name): array
    {
        $row = $this->db->query('SELECT * FROM job WHERE id=?', [$name])->fetch();
        Problem::check($row, 'Unknown job', 404);
        return $row;
    }

    public function start(string $name): array
    {
        $added = $this->db->query("INSERT OR IGNORE INTO job VALUES (?,?,'RUNNING')", [$name, gmdate('Y-m-d')]);
        if ($added->rowCount()) {
            exec('php /app/bin/job.php ' . escapeshellarg($name) . ' </dev/null >/proc/1/fd/2 2>&1 &');
        }
        return $this->job($name);
    }

    public function run(string $name): void
    {
        $state = 'FAILED';
        try {
            $day = $this->job($name)['day'];
            $ids = $this->db->query("SELECT id FROM subscriber WHERE state='ACTIVE' ORDER BY id")->fetchAll(PDO::FETCH_COLUMN);
            $pending = array_fill_keys($ids, 0.0);
            while ($pending) {
                asort($pending, SORT_NUMERIC);
                $id = (string) array_key_first($pending);
                usleep((int) (max(0, $pending[$id] - microtime(true)) * 1_000_000));
                unset($pending[$id]);
                $retry = $this->subscriptions->locked($id, fn () => $this->charge($id, $day));
                if ($retry !== null) {
                    $pending[$id] = $retry;
                }
            }
            $state = 'DONE';
        } finally {
            $this->db->query('UPDATE job SET state=? WHERE id=?', [$state, $name]);
        }
    }

    private function charge(string $id, string $day): ?float
    {
        if ($this->subscriptions->current($id)['state'] !== 'ACTIVE' || $day !== gmdate('Y-m-d')) {
            return null;
        }
        $previous = $this->db->query('SELECT sequence,retryAt FROM attempt WHERE subscriber=? AND day=?
            ORDER BY sequence DESC LIMIT 1', [$id, $day])->fetch();
        if ($previous && ($previous['retryAt'] === null || $previous['retryAt'] > microtime(true))) {
            return $previous['retryAt'];
        }
        $number = ($previous['sequence'] ?? 0) + 1;
        $key = hash('sha256', "daily-pass/$day/$id");
        $attempt = $this->db->query("INSERT INTO attempt(subscriber,day,sequence,externalTrxId,status,started)
            VALUES (?,?,?,?,'PENDING',?) RETURNING id", [$id, $day, $number, $key, Input::now()])->fetchColumn();

        try {
            $result = Carrier::request('/caas/direct/debit', [
                'subscriberId' => $id, 'externalTrxId' => $key, 'paymentInstrumentName' => 'Mobile Account',
                'currency' => 'XTS', 'amount' => $this->fee,
            ]);
            $code = $result['statusCode'];
            $reference = $result['referenceId'] ?? null;
            Problem::check($code !== 'S1000' || (($result['externalTrxId'] ?? null) === $key
                && is_string($reference) && $reference !== ''), 'Unconfirmed debit');
        } catch (Problem) {
            $code = 'UNKNOWN';
            $reference = null;
        }
        $retry = in_array($code, ['E1318', 'E1326'], true) && $number < 3
            ? microtime(true) + $this->backoff * 2 ** ($number - 1) : null;
        $this->db->atomic(function () use ($code, $reference, $retry, $attempt, $id) {
            $this->db->query('UPDATE attempt SET status=?,referenceId=?,retryAt=? WHERE id=?', [$code, $reference, $retry, $attempt]);
            if ($code === 'E1308') {
                $this->subscriptions->change($id, 'SUSPENDED', Input::now());
            }
        });
        if ($code === 'S1000') {
            try {
                Carrier::sms($id, "Daily Pass: {$this->fee} XTS. Reference $reference");
                $receipt = 'SENT';
            } catch (Problem) {
                $receipt = 'UNCONFIRMED';
            }
            $this->db->query('UPDATE attempt SET receipt=? WHERE id=?', [$receipt, $attempt]);
        }
        return $retry;
    }
}
