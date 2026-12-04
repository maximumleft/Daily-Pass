<?php
declare(strict_types=1);

use DailyPass\Service\Controller;
use Yiisoft\Router\Route;

$job = '/jobs/{name:[A-Za-z0-9_-]{1,64}}';
return [
    Route::post('/subscriptions')->action([Controller::class, 'subscribe']),
    Route::post('/callbacks/subscription')->action([Controller::class, 'notification']),
    Route::post('/callbacks/sms')->action([Controller::class, 'stop']),
    Route::get('/status')->action([Controller::class, 'status']),
    Route::get('/audit')->action([Controller::class, 'audit']),
    Route::post($job)->action([Controller::class, 'start']),
    Route::get($job)->action([Controller::class, 'job']),
];
