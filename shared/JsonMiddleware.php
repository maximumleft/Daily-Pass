<?php
declare(strict_types=1);

namespace DailyPass\Shared;

use PDOException;
use Psr\Http\Message\{ResponseInterface, ServerRequestInterface};
use Psr\Http\Server\{MiddlewareInterface, RequestHandlerInterface};

final class JsonMiddleware implements MiddlewareInterface
{
    public function process(ServerRequestInterface $request, RequestHandlerInterface $handler): ResponseInterface
    {
        try {
            $raw = $request->getMethod() === 'POST' ? $request->getBody()->read(65537) : '';
            if ($raw !== '') {
                Problem::check(strlen($raw) <= 65536, 'Invalid body size');
                $type = explode(';', $request->getHeaderLine('Content-Type'))[0];
                Problem::check(strtolower(trim($type)) === 'application/json', 'Expected JSON', 415);
                $data = json_decode($raw, true);
                Problem::check(is_array($data) && str_starts_with(ltrim($raw), '{'), 'Expected JSON object');
                $request = $request->withParsedBody($data);
            }
            return $handler->handle($request);
        } catch (Problem $e) {
            return Json::response(['error' => $e->getMessage()], $e->getCode());
        } catch (PDOException) {
            return Json::response(['error' => 'Storage unavailable'], 503);
        }
    }
}
