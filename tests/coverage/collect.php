<?php
declare(strict_types=1);

\pcov\start();
register_shutdown_function(static function (): void {
    \pcov\stop();
    $hits = \pcov\collect();
    if ($hits) {
        file_put_contents('/metrics/' . bin2hex(random_bytes(12)) . '.json', json_encode($hits, JSON_THROW_ON_ERROR));
    }
});
