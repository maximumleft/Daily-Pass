<?php
declare(strict_types=1);

use DailyPass\Service\Billing;
use Yiisoft\Di\Container;

require dirname(__DIR__) . '/vendor/autoload.php';

(new Container())->get(Billing::class)->run($argv[1]);
