<?php

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

require_once __DIR__ . '/mail_queue.php';

try {
    $directory = cityTaxisStorageDirectory();
    $processed = cityTaxisProcessQueue($directory, 50);
    fwrite(STDOUT, 'Processed ' . $processed . " queued email job(s).\n");
} catch (Throwable $error) {
    error_log('Reservation queue worker failed: ' . $error->getMessage());
    fwrite(STDERR, "Reservation queue worker failed.\n");
    exit(1);
}
