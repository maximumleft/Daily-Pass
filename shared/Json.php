<?php
declare(strict_types=1);

namespace DailyPass\Shared;

use Nyholm\Psr7\Response;
use Psr\Http\Message\ServerRequestInterface;

final class Json
{
    public static function response(array $data, int $status = 200): Response
    {
        return new Response($status, ['Content-Type' => 'application/json'], json_encode($data, JSON_THROW_ON_ERROR | JSON_UNESCAPED_UNICODE));
    }

    public static function body(ServerRequestInterface $request): array
    {
        return $request->getParsedBody() ?? [];
    }
}
