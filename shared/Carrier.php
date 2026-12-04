<?php
declare(strict_types=1);

namespace DailyPass\Shared;

final class Carrier
{
    public const OK = ['statusCode' => 'S1000', 'statusDetail' => 'Success'];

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

    public static function subscription(string $id, bool $active): void
    {
        $result = self::request('/subscription/send', ['subscriberId' => $id, 'action' => $active ? '1' : '0']);
        Problem::check($result['statusCode'] === 'S1000'
            && ($result['subscriptionStatus'] ?? null) === ($active ? 'REGISTERED' : 'UNREGISTERED'), 'Subscription change unconfirmed', 502);
    }

    public static function sms(string $id, string $message): void
    {
        Problem::check(self::sendSms($id, $message) === 'S1000', 'Operator rejected SMS', 502);
    }

    public static function smsWasRejected(string $code): bool
    {
        return in_array($code, ['E1308', 'E1318', 'E1326'], true);
    }

    public static function sendSms(string $id, string $message): string
    {
        return self::request('/sms/send', [
            'destinationAddresses' => [$id], 'message' => $message, 'sourceAddress' => 'DailyPass', 'encoding' => '0',
        ])['statusCode'];
    }
}
