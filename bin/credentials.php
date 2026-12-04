<?php
declare(strict_types=1);

umask(0077);
foreach (['APPLICATION_ID', 'CARRIER_PASSWORD'] as $name) {
    $path = '/run/carrier/' . $name;
    if (!is_file($path)) {
        file_put_contents($path . '.tmp', bin2hex(random_bytes(24)), LOCK_EX);
        rename($path . '.tmp', $path);
    }
}
