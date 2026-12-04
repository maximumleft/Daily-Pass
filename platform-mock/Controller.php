<?php
declare(strict_types=1);

namespace DailyPass\Operator;

use DailyPass\Shared\{Carrier, Input, Json};
use Nyholm\Psr7\Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class Controller
{
    public function __construct(private Operator $operator) {}

    private function authenticated(Request $request): array
    {
        $body = Json::body($request);
        Carrier::authenticate($body, true);
        return $body;
    }

    public function debit(Request $request): Response
    {
        return Json::response($this->operator->debit($this->authenticated($request)));
    }

    public function subscription(Request $request): Response
    {
        return Json::response($this->operator->subscribe($this->authenticated($request)));
    }

    public function sms(Request $request): Response
    {
        return Json::response($this->operator->sms($this->authenticated($request)));
    }

    public function configure(Request $request): Response
    {
        $body = Json::body($request);
        $this->operator->configure(Input::subscriber($body['subscriberId'] ?? null), $body);
        return Json::response(['configured' => true]);
    }

    public function ledger(Request $request): Response
    {
        $query = $request->getQueryParams();
        $id = Input::subscriber($query['subscriberId'] ?? null);
        if (($query['waitForDebit'] ?? null) === '1') {
            Input::wait(fn () => (bool) array_diff($this->operator->ledger($id)['codes'], ['RECEIVED', 'REVOKED']), 5);
        }
        return Json::response($this->operator->ledger($id));
    }

    public function notify(Request $request): Response
    {
        $body = Json::body($request);
        return $this->callback('subscription', ['subscriberId' => Input::subscriber($body['subscriberId'] ?? null),
            'status' => $body['status'] ?? null, 'timeStamp' => $body['timeStamp'] ?? Input::now(), 'frequency' => 'DAILY']);
    }

    public function inbound(Request $request): Response
    {
        $body = Json::body($request);
        return $this->callback('sms', ['sourceAddress' => Input::subscriber($body['subscriberId'] ?? null),
            'message' => $body['message'] ?? null, 'encoding' => '0']);
    }

    private function callback(string $action, array $fields): Response
    {
        return Json::response(Carrier::post(getenv('SERVICE_URL') . '/callbacks/' . $action,
            $fields + ['applicationId' => Carrier::applicationId(), 'version' => '1.0']));
    }
}
