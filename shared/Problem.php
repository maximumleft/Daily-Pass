<?php
declare(strict_types=1);

namespace DailyPass\Shared;

use RuntimeException;

final class Problem extends RuntimeException
{
    public static function check(mixed $condition, string $message, int $status = 400): void
    {
        if (!$condition) {
            throw new self($message, $status);
        }
    }
}
