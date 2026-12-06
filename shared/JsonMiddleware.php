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
            return $handler->handle($this->parseRequestBody($request));
        } catch (Problem $e) {
            return Json::response(['error' => $e->getMessage()], $e->getCode());
        } catch (PDOException) {
            return Json::response(['error' => 'Storage unavailable'], 503);
        }
    }

    private function parseRequestBody(ServerRequestInterface $request): ServerRequestInterface
    {
        $raw = $request->getMethod() === 'POST' ? $request->getBody()->read(65537) : '';
        if ($raw === '') {
            return $request;
        }

        Problem::check(strlen($raw) <= 65536, 'Invalid body size');
        $mediaType = explode(';', $request->getHeaderLine('Content-Type'))[0];
        Problem::check(strtolower(trim($mediaType)) === 'application/json', 'Expected JSON', 415);
        $data = json_decode($raw, true);
        Problem::check(is_array($data) && str_starts_with(ltrim($raw), '{'), 'Expected JSON object');
        return $request->withParsedBody($data);
    }
}
