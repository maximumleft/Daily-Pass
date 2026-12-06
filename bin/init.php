<?php
declare(strict_types=1);

use DailyPass\Service\{ChargeAttemptRepository, JobRepository};
use DailyPass\Shared\Store;

require dirname(__DIR__) . '/vendor/autoload.php';

$db = new Store();
$component = getenv('APP_COMPONENT');
$db->script(file_get_contents("/app/$component/schema.sql"));
$db->script(file_get_contents('/app/shared/notifications.sql'));
if ($component === 'platform-mock') {
    $db->atomic(function () use ($db) {
        if ((int) $db->query('PRAGMA user_version')->fetchColumn() === 0) {
            $db->script("ALTER TABLE subscription ADD COLUMN stopped INTEGER NOT NULL DEFAULT 0;
                UPDATE subscription SET stopped=1 WHERE state='UNREGISTERED';
                PRAGMA user_version=1;");
        }
    });
}
if ($component === 'service') {
    $db->atomic(function () use ($db) {
        if ((int) $db->query('PRAGMA user_version')->fetchColumn() === 0) {
            $db->script("ALTER TABLE subscriber ADD COLUMN eventAt TEXT;
                ALTER TABLE subscriber ADD COLUMN goodbye TEXT;
                UPDATE subscriber SET eventAt=changed WHERE EXISTS (
                    SELECT 1 FROM notification WHERE notification.subscriber=subscriber.id AND notification.at=subscriber.changed
                    AND event=CASE state WHEN 'ACTIVE' THEN 'REGISTERED' WHEN 'INACTIVE' THEN 'UNREGISTERED' END
                );
                UPDATE subscriber SET goodbye='PENDING' WHERE state='STOPPING';
                UPDATE subscriber SET goodbye='UNCONFIRMED' WHERE state='INACTIVE';
                PRAGMA user_version=1;");
        }
    });
    (new JobRepository($db))->interruptRunning();
    (new ChargeAttemptRepository($db))->markPendingAsUnknown();
}
