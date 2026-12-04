<?php
declare(strict_types=1);

namespace DailyPass\Service;

use DailyPass\Shared\{Carrier, Input, Json, Problem, Store};
use Nyholm\Psr7\Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Yiisoft\Router\CurrentRoute;

final class Controller
{
    public function __construct(private Subscriptions $subscriptions, private Billing $billing, private Store $db) {}

    public function subscribe(Request $request): Response
    {
        $this->subscriptions->register(Input::subscriber(Json::body($request)['subscriberId'] ?? null, true));
        return Json::response(['state' => 'ACTIVE']);
    }

    public function notification(Request $request): Response
    {
        $body = Json::body($request);
        Carrier::authenticate($body, false);
        $this->subscriptions->notify($body);
        return Json::response(Carrier::OK);
    }

    public function stop(Request $request): Response
    {
        $body = Json::body($request);
        Carrier::authenticate($body, false);
        Problem::check(($body['message'] ?? null) === 'STOP', 'Unsupported SMS');
        $this->subscriptions->stop(Input::subscriber($body['sourceAddress'] ?? null));
        return Json::response(Carrier::OK);
    }

    private function subscriber(Request $request): array
    {
        $id = Input::subscriber($request->getQueryParams()['subscriberId'] ?? null);
        $row = $this->subscriptions->current($id);
        Problem::check($row, 'Unknown subscriber', 404);
        return $row;
    }

    public function status(Request $request): Response
    {
        $row = $this->subscriber($request);
        return Json::response(['subscriberId' => $row['id'], 'state' => $row['state']]);
    }

    public function audit(Request $request): Response
    {
        $id = $this->subscriber($request)['id'];
        $day = $request->getQueryParams()['day'] ?? null;
        $rows = $this->db->query('SELECT day,sequence,status,externalTrxId,referenceId,started,retryAt,receipt
            FROM attempt WHERE subscriber=? AND (? IS NULL OR day=?) ORDER BY id', [$id, $day, $day]);
        return Json::response(['subscriberId' => $id, 'attempts' => $rows->fetchAll()]);
    }

    public function start(CurrentRoute $route): Response
    {
        return Json::response($this->billing->start($route->getArgument('name')), 202);
    }

    public function job(Request $request, CurrentRoute $route): Response
    {
        $name = $route->getArgument('name');
        if (($request->getQueryParams()['wait'] ?? null) === '1') {
            Input::wait(fn () => $this->billing->job($name)['state'] !== 'RUNNING', 15);
        }
        return Json::response($this->billing->job($name));
    }
}
