<?php
declare(strict_types=1);

namespace DailyPass\Shared;

use DateTimeImmutable;
use DateTimeZone;

final class Input
{
    public static function subscriber(mixed $id, bool $phone = false): string
    {
        Problem::check(is_string($id) && preg_match('/^[^\p{C}]{1,128}$/uD', $id) && trim($id) === $id, 'Invalid subscriberId');
        Problem::check(!$phone || preg_match('/^tel:[0-9]+$/D', $id), 'Expected tel: followed by digits');
        return $id;
    }

    public static function amount(mixed $amount): string
    {
        Problem::check(is_string($amount) && preg_match('/^(0|[1-9][0-9]{0,9})\.[0-9]{2}$/D', $amount)
            && $amount !== '0.00', 'Expected a positive amount with two decimals');
        return $amount;
    }

    public static function now(): string
    {
        return (new DateTimeImmutable('now', new DateTimeZone('UTC')))->format('Y-m-d\TH:i:s.uP');
    }

    public static function eventTime(mixed $value): string
    {
        $timestamp = self::parseEventTime($value);
        $utc = $timestamp->setTimezone(new DateTimeZone('UTC'));
        return $utc->format(str_contains($value, '.') ? 'Y-m-d\TH:i:s.uP' : 'Y-m-d\TH:i:sP');
    }

    private static function parseEventTime(mixed $value): DateTimeImmutable
    {
        Problem::check(is_string($value) && preg_match('/^\d{4}-\d\d-\d\d[T ]\d\d:\d\d:\d\d(?:\.\d{1,6})?(?:Z|[+-]\d\d:\d\d)$/D', $value), 'Invalid timestamp');
        $parsed = date_parse($value);
        Problem::check(!$parsed['error_count'] && !$parsed['warning_count'], 'Invalid timestamp');
        return new DateTimeImmutable($value);
    }

    public static function wait(callable $condition, int $seconds): void
    {
        $deadline = hrtime(true) + $seconds * 1_000_000_000;
        while (!$condition() && hrtime(true) < $deadline) {
            usleep(30_000);
        }
    }
}
