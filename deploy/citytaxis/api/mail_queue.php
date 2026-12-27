<?php

function cityTaxisStorageDirectory() {
    $configured = getenv('CITYTAXIS_STORAGE_DIR');
    $directory = $configured !== false && $configured !== ''
        ? $configured
        : __DIR__ . '/private';

    if (!is_dir($directory) && !mkdir($directory, 0700, true) && !is_dir($directory)) {
        throw new RuntimeException('Unable to create private booking storage');
    }

    $realDirectory = realpath($directory);
    if ($realDirectory === false || !is_writable($realDirectory)) {
        throw new RuntimeException('Private booking storage is not writable');
    }

    $documentRoot = isset($_SERVER['DOCUMENT_ROOT']) ? realpath($_SERVER['DOCUMENT_ROOT']) : false;
    $defaultPrivateDirectory = realpath(__DIR__ . '/private');
    if ($configured !== false && $configured !== '' && $documentRoot !== false) {
        $insideDocumentRoot = strpos($realDirectory . DIRECTORY_SEPARATOR, $documentRoot . DIRECTORY_SEPARATOR) === 0;
        if ($insideDocumentRoot && $realDirectory !== $defaultPrivateDirectory) {
            throw new RuntimeException('CITYTAXIS_STORAGE_DIR must be outside the document root');
        }
        if (!$insideDocumentRoot && !chmod($realDirectory, 0700)) {
            throw new RuntimeException('Unable to secure private booking storage');
        }
    }

    return $realDirectory;
}

function cityTaxisWriteJsonAtomically($path, array $value) {
    $temporaryPath = tempnam(dirname($path), '.booking-');
    if ($temporaryPath === false) {
        throw new RuntimeException('Unable to create temporary booking file');
    }

    $json = json_encode($value, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    if ($json === false || file_put_contents($temporaryPath, $json, LOCK_EX) === false
        || !chmod($temporaryPath, 0600) || !rename($temporaryPath, $path)) {
        if (file_exists($temporaryPath)) {
            unlink($temporaryPath);
        }
        throw new RuntimeException('Unable to save booking data');
    }
}

function cityTaxisAppendDeliveryLog($directory, array $entry) {
    $entry['timestamp'] = gmdate('c');
    $path = $directory . '/delivery.log';
    if (file_put_contents($path, json_encode($entry, JSON_UNESCAPED_SLASHES) . "\n", FILE_APPEND | LOCK_EX) === false) {
        error_log('Unable to append reservation delivery status');
        return;
    }
    chmod($path, 0600);
}

function cityTaxisMailConfiguration() {
    $privateConfig = __DIR__ . '/private/mail-config.php';
    $fileConfig = is_file($privateConfig) ? require $privateConfig : [];
    if (!is_array($fileConfig)) {
        throw new RuntimeException('Private mail configuration is invalid');
    }

    return [
        'user' => getenv('GMAIL_SMTP_USER') ?: ($fileConfig['user'] ?? ''),
        'pass' => getenv('GMAIL_SMTP_PASS') ?: ($fileConfig['pass'] ?? ''),
        'to' => getenv('RESERVATION_TO_EMAIL') ?: ($fileConfig['to'] ?? 'swisstaxibooking@gmail.com'),
        'host' => getenv('GMAIL_SMTP_HOST') ?: ($fileConfig['host'] ?? 'smtp.gmail.com'),
        'port' => (int)(getenv('GMAIL_SMTP_PORT') ?: ($fileConfig['port'] ?? 465))
    ];
}

function cityTaxisNormalizeData($input) {
    if (!is_array($input) || !$input || array_values($input) === $input) {
        throw new InvalidArgumentException('Données de réservation invalides.');
    }

    $id = $input['_idempotencyKey'] ?? '';
    if (!is_string($id) || !preg_match('/^[A-Za-z0-9_-]{16,80}$/', $id)) {
        throw new InvalidArgumentException('Identifiant de réservation invalide.');
    }

    $data = [];
    foreach ($input as $key => $value) {
        if (!is_string($key) || $key === '' || strlen($key) > 120 || $key[0] === '_') {
            continue;
        }
        if (is_array($value)) {
            $parts = [];
            foreach ($value as $item) {
                if (!is_scalar($item)) {
                    throw new InvalidArgumentException('Champ de réservation invalide.');
                }
                $parts[] = trim((string)$item);
            }
            $value = implode(', ', $parts);
        } elseif (is_scalar($value)) {
            $value = trim((string)$value);
        } else {
            throw new InvalidArgumentException('Champ de réservation invalide.');
        }

        $value = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/u', '', $value);
        if ($value === null || strlen($value) > 5000) {
            throw new InvalidArgumentException('Un champ de réservation est trop long.');
        }
        $data[$key] = $value;
    }

    $name = trim((string)($data['Nom'] ?? ''));
    $email = trim((string)($data['Email'] ?? $data['email'] ?? ''));
    $phone = trim((string)($data['Telephone'] ?? $data['Téléphone'] ?? ''));
    $emailInvalid = $email === ''
        ? ($data['Type de demande'] ?? '') !== 'Devis'
        : !filter_var($email, FILTER_VALIDATE_EMAIL);
    if (strlen($name) < 2 || strlen($name) > 120
        || $emailInvalid
        || strlen(preg_replace('/[^0-9]/', '', $phone)) < 6) {
        throw new InvalidArgumentException('Nom, adresse e-mail ou téléphone invalide.');
    }

    $data['Nom'] = $name;
    $data['Email'] = $email;
    return [$id, $data];
}

function cityTaxisReserveBooking($directory, $id, array $data, $brandName) {
    $path = $directory . '/' . $id . '.json';
    $lock = fopen($directory . '/' . $id . '.lock', 'c');
    if ($lock === false || !flock($lock, LOCK_EX)) {
        throw new RuntimeException('Unable to lock booking record');
    }

    try {
        if (is_file($path)) {
            $existing = json_decode(file_get_contents($path), true);
            if (!is_array($existing) || empty($existing['id'])) {
                throw new RuntimeException('Existing booking record is unreadable');
            }
            if (!hash_equals($existing['payload_hash'] ?? '', hash('sha256', json_encode($data)))) {
                throw new InvalidArgumentException('Cette clé a déjà été utilisée pour une autre demande.');
            }
            return $existing;
        }

        $record = [
            'id' => $id,
            'payload_hash' => hash('sha256', json_encode($data)),
            'timestamp' => date('Y-m-d H:i:s'),
            'ip' => $_SERVER['REMOTE_ADDR'] ?? 'unknown',
            'brand' => $brandName,
            'data' => $data,
            'email_status' => 'queued',
            'email_attempts' => 0,
            'next_attempt_at' => time()
        ];
        cityTaxisWriteJsonAtomically($path, $record);
        return $record;
    } finally {
        flock($lock, LOCK_UN);
        fclose($lock);
    }
}

function cityTaxisBuildEmail(array $record) {
    $data = $record['data'];
    $brandName = $record['brand'] ?? 'City Taxis';
    $isTaxiDrive = $brandName === 'Taxi Drive';
    $badge = $isTaxiDrive ? 'TD' : 'CT';
    $themeColor = $isTaxiDrive ? '#d4af37' : '#e8c88a';
    $type = ($data['Type de demande'] ?? '') === 'Devis' ? 'Devis' : 'Réservation';
    $name = $data['Nom'];
    $subject = ($type === 'Devis' ? 'Demande de devis' : 'Nouvelle réservation')
        . ' - ' . $name . ' (' . date('d/m H:i') . ') - ' . $brandName;
    $phone = $data['Telephone'] ?? $data['Téléphone'] ?? '';
    $cleanPhone = preg_replace('/[^0-9+]/', '', $phone);
    $waPhone = preg_replace('/[^0-9]/', '', $phone);
    $escape = static function ($value) {
        return htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    };

    $rows = '';
    $order = [
        'Type de demande', 'Nom', 'Telephone', 'Téléphone', 'Email',
        'Adresse départ', 'Ville', 'Destination ville', 'Date', 'Heure',
        'Passagers', 'Vehicule', 'Véhicule', 'Trajet', 'Type de course',
        'Type de trajet', 'Vol', 'Message', 'Notes'
    ];
    $seen = [];
    foreach ($order as $key) {
        if (!isset($data[$key]) || isset($seen[$key])) {
            continue;
        }
        $seen[$key] = true;
        if ($data[$key] === '') {
            continue;
        }
        $highlight = in_array($key, ['Adresse départ', 'Ville', 'Destination ville', 'Date', 'Heure', 'Telephone', 'Téléphone'], true);
        $color = $highlight ? '#0f172a' : '#1e293b';
        $background = $highlight ? '#f8fafc' : '#ffffff';
        $rows .= '<tr style="background:' . $background . '"><td style="padding:4px 6px;border-bottom:1px solid #eef2f6;color:#64748b;font-weight:bold;width:33%;font-size:11px">'
            . $escape($key) . '</td><td style="padding:4px 6px;border-bottom:1px solid #eef2f6;color:' . $color
            . ';font-weight:' . ($highlight ? '700' : '500') . ';font-size:11px">'
            . nl2br($escape($data[$key])) . '</td></tr>';
    }
    foreach ($data as $key => $value) {
        if (isset($seen[$key]) || $value === '' || $key[0] === '_') {
            continue;
        }
        $rows .= '<tr style="background:#ffffff"><td style="padding:4px 6px;border-bottom:1px solid #eef2f6;color:#64748b;font-weight:bold;width:33%;font-size:11px">'
            . $escape($key) . '</td><td style="padding:4px 6px;border-bottom:1px solid #eef2f6;color:#0f172a;font-weight:500;font-size:11px">'
            . nl2br($escape($value)) . '</td></tr>';
    }

    $actions = '';
    if ($cleanPhone !== '') {
        $actions = '<tr><td style="background:#f8fafc;padding:5px 8px;border-bottom:1px solid #e2e8f0"><table width="100%" cellpadding="0" cellspacing="0"><tr>';
        $actions .= '<td style="font-size:11px;color:#334155;font-weight:bold">' . $escape($name) . '</td>';
        $actions .= '<td align="right"><a href="tel:' . $escape($cleanPhone) . '" style="display:inline-block;background:#2563eb;color:#fff;font-size:10px;font-weight:bold;text-decoration:none;padding:3px 7px;border-radius:4px;margin-right:4px">📞 Appeler</a>';
        $actions .= '<a href="https://wa.me/' . $escape($waPhone) . '" style="display:inline-block;background:#16a34a;color:#fff;font-size:10px;font-weight:bold;text-decoration:none;padding:3px 7px;border-radius:4px">💬 WhatsApp</a></td></tr></table></td></tr>';
    }

    $html = '<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1.0"><title>'
        . $escape($brandName) . '</title></head><body style="margin:0;padding:4px;background:#eef1f5;font-family:-apple-system,BlinkMacSystemFont,\'Segoe UI\',Roboto,Arial,sans-serif;-webkit-text-size-adjust:none">';
    $html .= '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:420px;margin:0 auto;background:#fff;border:1px solid #cbd5e1;border-radius:6px;overflow:hidden">';
    $html .= '<tr><td style="background:#08080a;padding:6px 10px;border-bottom:2px solid ' . $themeColor . '"><table width="100%" cellpadding="0" cellspacing="0"><tr>';
    $html .= '<td><span style="display:inline-block;background:' . $themeColor . ';color:#000;font-size:9px;font-weight:900;padding:2px 4px;border-radius:3px;margin-right:4px;vertical-align:middle">'
        . $badge . '</span><strong style="color:#fff;font-size:12px;vertical-align:middle;letter-spacing:.5px">'
        . strtoupper($escape($brandName)) . '</strong></td>';
    $html .= '<td align="right"><span style="display:inline-block;background:rgba(212,175,55,.2);color:' . $themeColor
        . ';font-size:10px;font-weight:bold;padding:2px 5px;border-radius:3px">' . $escape($type) . '</span></td>';
    $html .= '</tr></table></td></tr>' . $actions;
    $html .= '<tr><td style="padding:2px 6px"><table width="100%" cellpadding="0" cellspacing="0" style="line-height:1.3">'
        . $rows . '</table></td></tr>';
    $html .= '<tr><td style="background:#f8fafc;padding:3px 8px;border-top:1px solid #e2e8f0;font-size:9px;color:#94a3b8;text-align:center">'
        . $escape($brandName) . ' • ' . date('d/m/Y H:i') . '</td></tr></table></body></html>';

    return [$subject, $html, $brandName];
}

function cityTaxisSendEmail(array $record) {
    $startedAt = microtime(true);
    $timings = [];
    $mark = static function ($stage) use ($startedAt, &$timings) {
        $timings[$stage] = round((microtime(true) - $startedAt) * 1000, 2);
    };
    $socket = null;

    try {
        $mailConfig = cityTaxisMailConfiguration();
        $smtpUser = $mailConfig['user'];
        $smtpPass = $mailConfig['pass'];
        $toEmail = $mailConfig['to'];
        $smtpHost = $mailConfig['host'];
        $smtpPort = $mailConfig['port'];
        if ($smtpUser === '' || $smtpPass === '' || !filter_var($smtpUser, FILTER_VALIDATE_EMAIL)
            || !filter_var($toEmail, FILTER_VALIDATE_EMAIL) || $smtpPort < 1 || $smtpPort > 65535) {
            throw new RuntimeException('SMTP configuration is missing or invalid');
        }

        list($subject, $html, $brandName) = cityTaxisBuildEmail($record);
        $sslOptions = [
            'verify_peer' => true,
            'verify_peer_name' => true
        ];
        $caFile = getenv('GMAIL_SMTP_CA_FILE');
        if ($caFile !== false && $caFile !== '') {
            $sslOptions['cafile'] = $caFile;
        }
        $context = stream_context_create(['ssl' => $sslOptions]);
        $socket = @stream_socket_client(
            'ssl://' . $smtpHost . ':' . $smtpPort,
            $errno,
            $error,
            5,
            STREAM_CLIENT_CONNECT,
            $context
        );
        if ($socket === false) {
            throw new RuntimeException('SMTP connection failed: ' . $error . ' (' . $errno . ')');
        }
        if (!stream_set_timeout($socket, 8)) {
            throw new RuntimeException('Unable to set SMTP read timeout');
        }
        $mark('connect_ms');

        $read = static function () use ($socket) {
            $response = '';
            do {
                $line = fgets($socket, 515);
                $meta = stream_get_meta_data($socket);
                if (!empty($meta['timed_out'])) {
                    throw new RuntimeException('SMTP response timed out');
                }
                if ($line === false) {
                    throw new RuntimeException('SMTP connection closed before a response');
                }
                $response .= $line;
            } while (strlen($line) < 4 || $line[3] !== ' ');
            return $response;
        };
        $expect = static function ($response, array $codes) {
            $code = (int)substr(trim($response), 0, 3);
            if (!in_array($code, $codes, true)) {
                throw new RuntimeException('Unexpected SMTP response: ' . trim($response));
            }
        };
        $writeBytes = static function ($bytes) use ($socket) {
            while ($bytes !== '') {
                $written = fwrite($socket, $bytes);
                if ($written === false || $written === 0) {
                    throw new RuntimeException('Unable to write SMTP data');
                }
                $bytes = substr($bytes, $written);
            }
        };
        $write = static function ($command) use ($writeBytes) {
            $writeBytes($command . "\r\n");
        };

        $expect($read(), [220]);
        $write('EHLO ' . (gethostname() ?: 'localhost'));
        $expect($read(), [250]);
        $write('AUTH LOGIN');
        $expect($read(), [334]);
        $write(base64_encode($smtpUser));
        $expect($read(), [334]);
        $write(base64_encode(str_replace(' ', '', $smtpPass)));
        $expect($read(), [235]);
        $mark('auth_ms');

        $write('MAIL FROM: <' . $smtpUser . '>');
        $expect($read(), [250]);
        $write('RCPT TO: <' . $toEmail . '>');
        $expect($read(), [250]);
        $write('DATA');
        $expect($read(), [354]);

        $replyTo = $record['data']['Email'];
        $headers = "MIME-Version: 1.0\r\n";
        $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
        $headers .= "From: =?UTF-8?B?" . base64_encode($brandName) . "?= <" . $smtpUser . ">\r\n";
        $headers .= "To: <" . $toEmail . ">\r\n";
        if ($replyTo !== '') {
            $headers .= "Reply-To: <" . $replyTo . ">\r\n";
        }
        $headers .= "Subject: =?UTF-8?B?" . base64_encode($subject) . "?=\r\n";
        $headers .= "Date: " . date('r') . "\r\n";
        $headers .= "Message-ID: <" . $record['id'] . "@taxiscity.ch>\r\n";
        $body = preg_replace('/(?m)^\./', '..', str_replace(["\r\n", "\r"], "\n", $html));
        $writeBytes($headers . "\r\n" . $body . "\r\n.\r\n");
        $expect($read(), [250]);
        $mark('data_accepted_ms');
        fwrite($socket, "QUIT\r\n");
        fclose($socket);
        $socket = null;

        return [
            'success' => true,
            'duration_ms' => round((microtime(true) - $startedAt) * 1000, 2),
            'timings_ms' => $timings
        ];
    } catch (Throwable $error) {
        if (is_resource($socket)) {
            fclose($socket);
        }
        return [
            'success' => false,
            'error' => substr($error->getMessage(), 0, 500),
            'duration_ms' => round((microtime(true) - $startedAt) * 1000, 2),
            'timings_ms' => $timings
        ];
    }
}

function cityTaxisProcessQueue($directory, $maxJobs = 20, $onlyId = null) {
    $files = $onlyId !== null
        ? [$directory . '/' . $onlyId . '.json']
        : glob($directory . '/*.json');
    $processed = 0;
    foreach ($files as $path) {
        if ($processed >= $maxJobs || !preg_match('/\/([A-Za-z0-9_-]{16,80})\.json$/', $path, $matches)) {
            continue;
        }
        $id = $matches[1];
        $lock = fopen($directory . '/' . $id . '.lock', 'c');
        if ($lock === false || !flock($lock, LOCK_EX | LOCK_NB)) {
            if (is_resource($lock)) {
                fclose($lock);
            }
            continue;
        }

        try {
            $record = json_decode(file_get_contents($path), true);
            if (!is_array($record) || empty($record['id'])) {
                error_log('Unreadable reservation queue record: ' . $id);
                continue;
            }
            $status = $record['email_status'] ?? 'queued';
            $staleSending = $status === 'sending'
                && (int)($record['processing_started_at'] ?? 0) < time() - 900;
            if ($status === 'sent' || $status === 'failed'
                || ($status === 'sending' && !$staleSending)
                || (int)($record['next_attempt_at'] ?? 0) > time()) {
                continue;
            }

            $attempt = (int)($record['email_attempts'] ?? 0) + 1;
            if ($attempt > 3) {
                $record['email_status'] = 'failed';
                cityTaxisWriteJsonAtomically($path, $record);
                continue;
            }
            $record['email_attempts'] = $attempt;
            $record['email_status'] = 'sending';
            $record['processing_started_at'] = time();
            cityTaxisWriteJsonAtomically($path, $record);

            $result = cityTaxisSendEmail($record);
            $record['email_status'] = $result['success']
                ? 'sent'
                : ($attempt >= 3 ? 'failed' : 'retry');
            $record['email_duration_ms'] = $result['duration_ms'];
            $record['email_timings_ms'] = $result['timings_ms'];
            $record['email_error'] = $result['success'] ? null : $result['error'];
            $record['sent_at'] = $result['success'] ? date('c') : null;
            $record['next_attempt_at'] = $result['success'] || $attempt >= 3
                ? 0
                : time() + 60 * $attempt;
            unset($record['processing_started_at']);
            cityTaxisWriteJsonAtomically($path, $record);
            cityTaxisAppendDeliveryLog($directory, [
                'booking_id' => $id,
                'status' => $record['email_status'],
                'attempt' => $attempt,
                'duration_ms' => $result['duration_ms'],
                'timings_ms' => $result['timings_ms'],
                'error' => $result['success'] ? null : $result['error']
            ]);
            if (!$result['success']) {
                error_log('Reservation email ' . $record['email_status'] . ' for booking ' . $id . ': ' . $result['error']);
            }
            $processed++;
        } finally {
            flock($lock, LOCK_UN);
            fclose($lock);
        }
    }
    return $processed;
}
