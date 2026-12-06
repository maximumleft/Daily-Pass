<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Input, Problem, Store};

final class Billing
{
    private string $fee;
    private float $backoff;

    public function __construct(
        private Store $db,
        private Subscriptions $subscriptions,
        private SubscriberRepository $subscribers,
        private JobRepository $jobs,
        private ChargeAttemptRepository $attempts
    )
    {
        $this->fee = Input::amount(getenv('DAILY_FEE'));
        $this->backoff = (float) getenv('RETRY_SECONDS');
        Problem::check($this->backoff > 0 && $this->backoff <= 3600, 'Invalid retry interval');
    }

    public function job(string $name): array
    {
        $row = $this->jobs->find($name);
        Problem::check($row, 'Unknown job', 404);
        return $row;
    }

    public function start(string $name): array
    {
        if ($this->jobs->startIfNew($name, gmdate('Y-m-d'))) {
            exec('php /app/bin/job.php ' . escapeshellarg($name) . ' </dev/null >/proc/1/fd/2 2>&1 &');
        }
        return $this->job($name);
    }

    public function run(string $name): void
    {
        $state = JobRepository::FAILED;
        try {
            $this->chargeActiveSubscribers($this->job($name)['day']);
            $state = JobRepository::DONE;
        } finally {
            $this->jobs->finish($name, $state);
        }
    }

    private function chargeActiveSubscribers(string $day): void
    {
        $pending = array_fill_keys($this->subscribers->activeIds(), 0.0);
        while ($pending) {
            asort($pending, SORT_NUMERIC);
            $id = (string) array_key_first($pending);
            $delay = max(0, $pending[$id] - microtime(true));
            usleep((int) ($delay * 1_000_000));
            unset($pending[$id]);

            $retryAt = $this->subscriptions->locked($id, fn () => $this->charge($id, $day));
            if ($retryAt !== null) {
                $pending[$id] = $retryAt;
            }
        }
    }

    private function charge(string $subscriber, string $day): ?float
    {
        if (!$this->canChargeToday($subscriber, $day)) {
            return null;
        }
        $previous = $this->attempts->latest($subscriber, $day);
        if ($previous && !$this->retryIsDue($previous)) {
            return $previous['retryAt'];
        }

        $sequence = ($previous['sequence'] ?? 0) + 1;
        $key = hash('sha256', "daily-pass/$day/$subscriber");
        $attempt = $this->attempts->createPending($subscriber, $day, $sequence, $key, Input::now());
        $result = $this->requestDebit($subscriber, $key);
        $retryAt = $this->nextRetryAt($result['statusCode'], $sequence);

        $this->recordDebitResult($subscriber, $attempt, $result, $retryAt);
        if ($result['statusCode'] === Carrier::SUCCESS) {
            $this->sendReceipt($subscriber, $attempt, $result['referenceId']);
        }
        return $retryAt;
    }

    private function canChargeToday(string $subscriber, string $day): bool
    {
        return $day === gmdate('Y-m-d')
            && $this->subscribers->find($subscriber)['state'] === SubscriberRepository::ACTIVE
            && !$this->attempts->chargedOn($subscriber, $day);
    }

    private function retryIsDue(array $previous): bool
    {
        return $previous['retryAt'] !== null && $previous['retryAt'] <= microtime(true);
    }

    private function requestDebit(string $subscriber, string $key): array
    {
        try {
            return Carrier::debit($subscriber, $this->fee, $key);
        } catch (Problem) {
            return ['statusCode' => ChargeAttemptRepository::UNKNOWN];
        }
    }

    private function nextRetryAt(string $code, int $sequence): ?float
    {
        if ($sequence >= 3 || !in_array($code, [Carrier::RATE_LIMIT_EXCEEDED, Carrier::INSUFFICIENT_BALANCE], true)) {
            return null;
        }
        return microtime(true) + $this->backoff * 2 ** ($sequence - 1);
    }

    private function recordDebitResult(string $subscriber, int $attempt, array $result, ?float $retryAt): void
    {
        $this->db->atomic(function () use ($subscriber, $attempt, $result, $retryAt) {
            $code = $result['statusCode'];
            $this->attempts->recordResult($attempt, $code, $result['referenceId'] ?? null, $retryAt, $result['settledAt'] ?? null);
            if ($code === Carrier::PERMANENT_CHARGING_ERROR) {
                $this->subscribers->changeState($subscriber, SubscriberRepository::SUSPENDED, Input::now());
            }
        });
    }

    private function sendReceipt(string $subscriber, int $attempt, string $reference): void
    {
        try {
            Carrier::sms($subscriber, "Daily Pass: {$this->fee} XTS. Reference $reference");
            $status = ChargeAttemptRepository::RECEIPT_SENT;
        } catch (Problem) {
            $status = ChargeAttemptRepository::RECEIPT_UNCONFIRMED;
        }
        $this->attempts->recordReceipt($attempt, $status);
    }
}
