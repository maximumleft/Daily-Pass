<?php
declare(strict_types=1);

$coverage = [];
foreach (glob('/metrics/*.json') as $path) {
    foreach (json_decode(file_get_contents($path), true, flags: JSON_THROW_ON_ERROR) as $file => $lines) {
        foreach ($lines as $line => $hits) {
            $coverage[$file][$line] = max($coverage[$file][$line] ?? -1, $hits);
        }
    }
}

$total = $covered = 0;
foreach (['bin', 'public', 'shared', 'service', 'platform-mock'] as $directory) {
    foreach (glob("/app/$directory/*.php") as $file) {
        if (!isset($coverage[$file])) {
            fwrite(STDERR, "No Behat coverage for $file\n");
            exit(1);
        }
        $lines = $coverage[$file];
        $missed = array_keys(array_filter($lines, static fn (int $hits): bool => $hits < 1));
        $total += count($lines);
        $covered += count($lines) - count($missed);
        printf("%s  %d/%d%s\n", $file, count($lines) - count($missed), count($lines),
            $missed ? '  missing: ' . implode(', ', $missed) : '');
    }
}
printf("PHP line coverage: %d/%d (%.2f%%)\n", $covered, $total, 100 * $covered / $total);
exit($covered === $total ? 0 : 1);
