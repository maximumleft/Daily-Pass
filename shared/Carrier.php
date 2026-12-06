<?php
declare(strict_types=1);

namespace DailyPass\Shared;

final class Carrier
{
    public const SUCCESS = 'S1000';
    public const INSUFFICIENT_BALANCE = 'E1326';
    public const PERMANENT_CHARGING_ERROR = 'E1308';
    public const DUPLICATE_REQUEST = 'E1337';
    public const RATE_LIMIT_EXCEEDED = 'E1318';
    public const REGISTERED = 'REGISTERED';
    public const UNREGISTERED = 'UNREGISTERED';

    public const OK = ['statusCode' => self::SUCCESS, 'statusDetail' => 'Success'];

    private static function secret(string $name): string
    {
        return getenv($name) ?: trim(file_get_contents('/run/carrier/' . $name));
    }

    public static function applicationId(): string
    {
        return self::secret('APPLICATION_ID');
    }

    public static function authenticate(array $body, bool $withPassword): void
    {
        $app = $body['applicationId'] ?? null;
        Problem::check(is_string($app) && hash_equals(self::applicationId(), $app), 'Invalid application', 403);
        if ($withPassword) {
            $password = $body['password'] ?? null;
            Problem::check(is_string($password) && hash_equals(self::secret('CARRIER_PASSWORD'), $password), 'Invalid credentials', 403);
        }
    }

    public static function post(string $url, array $body): array
    {
        $client = curl_init($url);
        curl_setopt_array($client, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => json_encode($body, JSON_THROW_ON_ERROR),
            CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 12,
            CURLOPT_FAILONERROR => true,
        ]);
        $raw = curl_exec($client);
        $result = is_string($raw) ? json_decode($raw, true) : null;
        Problem::check(is_array($result) && is_string($result['statusCode'] ?? null), 'Upstream response unavailable', 502);
        return $result;
    }

    public static function request(string $path, array $fields): array
    {
        return self::post(getenv('PLATFORM_URL') . $path, $fields + [
            'applicationId' => self::applicationId(),
            'password' => self::secret('CARRIER_PASSWORD'),
            'version' => '1.0',
        ]);
    }

    public static function debit(string $subscriber, string $amount, string $key): array
    {
        $result = self::request('/caas/direct/debit', [
            'subscriberId' => $subscriber,
            'externalTrxId' => $key,
            'paymentInstrumentName' => 'Mobile Account',
            'currency' => 'XTS',
            'amount' => $amount,
        ]);
        if ($result['statusCode'] === self::SUCCESS) {
            $reference = $result['referenceId'] ?? null;
            $matchesRequest = ($result['externalTrxId'] ?? null) === $key;
            Problem::check($matchesRequest && is_string($reference) && $reference !== '', 'Unconfirmed debit');
            $result['settledAt'] = Input::eventTime($result['timeStamp'] ?? null);
        }
        return $result;
    }

    public static function subscription(string $id, bool $active): array
    {
        $result = self::request('/subscription/send', ['subscriberId' => $id, 'action' => $active ? '1' : '0']);
        Problem::check($result['statusCode'] === self::SUCCESS
            && is_string($result['requestId'] ?? null) && $result['requestId'] !== ''
            && ($result['subscriptionStatus'] ?? null) === ($active ? self::REGISTERED : self::UNREGISTERED), 'Subscription change unconfirmed', 502);
        return $result;
    }

    public static function sms(string $id, string $message): void
    {
        Problem::check(self::sendSms($id, $message) === self::SUCCESS, 'Operator rejected SMS', 502);
    }

    public static function smsWasRejected(string $code): bool
    {
        return in_array($code, [self::PERMANENT_CHARGING_ERROR, self::RATE_LIMIT_EXCEEDED, self::INSUFFICIENT_BALANCE], true);
    }

    public static function sendSms(string $id, string $message): string
    {
        return self::request('/sms/send', [
            'destinationAddresses' => [$id], 'message' => $message, 'sourceAddress' => 'DailyPass', 'encoding' => '0',
        ])['statusCode'];
    }
}
