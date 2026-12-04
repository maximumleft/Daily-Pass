<?php
declare(strict_types=1);

use DailyPass\Shared\{Json, JsonMiddleware};
use Laminas\HttpHandlerRunner\Emitter\SapiEmitter;
use Nyholm\Psr7\Factory\Psr17Factory;
use Nyholm\Psr7Server\ServerRequestCreator;
use Yiisoft\Di\{Container, ContainerConfig};
use Psr\Http\Message\ResponseFactoryInterface;
use Yiisoft\Router\UrlMatcherInterface;
use Yiisoft\Middleware\Dispatcher\{MiddlewareDispatcher, MiddlewareFactory};
use Yiisoft\Router\{Route, RouteCollection, RouteCollector};
use Yiisoft\Router\FastRoute\UrlMatcher;
use Yiisoft\Router\Middleware\Router;
use Yiisoft\Yii\Http\Application;

require dirname(__DIR__) . '/vendor/autoload.php';

$factory = new Psr17Factory();
$routes = new RouteCollector();
$routes->addRoute(Route::get('/health')->action(static fn () => Json::response(['ready' => true])));
$routes->addRoute(...require dirname(__DIR__) . '/' . getenv('APP_COMPONENT') . '/routes.php');
$container = new Container(ContainerConfig::create()->withDefinitions([
    UrlMatcherInterface::class => new UrlMatcher(new RouteCollection($routes)),
    ResponseFactoryInterface::class => $factory,
]));
$middleware = new MiddlewareFactory($container);
$dispatcher = (new MiddlewareDispatcher($middleware))->withMiddlewares([
    JsonMiddleware::class,
    Router::class,
    static fn () => Json::response(['error' => 'Unknown endpoint'], 404),
]);

$app = new Application($dispatcher);
$app->start();
$request = (new ServerRequestCreator($factory, $factory, $factory, $factory))->fromGlobals();
$response = $app->handle($request);
(new SapiEmitter())->emit($response);
$app->afterEmit($response);
$app->shutdown();
