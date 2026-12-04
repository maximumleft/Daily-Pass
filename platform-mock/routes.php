<?php
declare(strict_types=1);

use DailyPass\Operator\Controller;
use Yiisoft\Router\Route;

return [
    Route::post('/subscription/send')->action([Controller::class, 'subscription']),
    Route::post('/sms/send')->action([Controller::class, 'sms']),
    Route::post('/caas/direct/debit')->action([Controller::class, 'debit']),
    Route::get('/demo/ledger')->action([Controller::class, 'ledger']),
    Route::post('/demo/behavior')->action([Controller::class, 'configure']),
    Route::post('/demo/notify')->action([Controller::class, 'notify']),
    Route::post('/demo/mo')->action([Controller::class, 'inbound']),
];
