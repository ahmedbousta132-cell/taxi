<?php

function smtpLog($stage, $message, $code = null)
{
    $message = preg_replace('/[\r\n]+/', ' | ', trim((string) $message));
    error_log('[SMTP] stage=' . $stage
        . ($code !== null ? ' code=' . $code : '')
        . ' message=' . $message);
}

function loadSmtpConfig($diagnosticToken = null)
{
    $configPath = __DIR__ . '/config.php';
    if (!is_file($configPath)) {
        $message = 'Configuration file api/config.php is missing.';
        smtpLog('CONFIG', $message);
        return ['success' => false, 'stage' => 'CONFIG', 'error' => $message];
    }

    $config = require $configPath;
    if (!is_array($config)) {
        $stage = $diagnosticToken === null ? 'CONFIG' : 'AUTHORIZATION';
        $message = $diagnosticToken === null
            ? 'Configuration file must return an array.'
            : 'Invalid diagnostic token.';
        if ($stage === 'CONFIG') {
            smtpLog($stage, $message);
        }
        return ['success' => false, 'stage' => $stage, 'error' => $message];
    }

    if ($diagnosticToken !== null
        && (!isset($config['diagnostic_token'])
            || !is_string($config['diagnostic_token'])
            || !hash_equals($config['diagnostic_token'], $diagnosticToken))
    ) {
        return ['success' => false, 'stage' => 'AUTHORIZATION', 'error' => 'Invalid diagnostic token.'];
    }

    $required = ['host', 'port', 'encryption', 'username', 'password', 'recipient', 'diagnostic_token'];
    foreach ($required as $key) {
        if (!isset($config[$key]) || !is_scalar($config[$key]) || trim((string) $config[$key]) === '') {
            $message = 'Missing or empty configuration value: ' . $key;
            smtpLog('CONFIG', $message);
            return ['success' => false, 'stage' => 'CONFIG', 'error' => $message];
        }
    }

    $config['host'] = trim((string) $config['host']);
    $config['port'] = filter_var($config['port'], FILTER_VALIDATE_INT);
    $config['encryption'] = strtolower(trim((string) $config['encryption']));
    $config['username'] = trim((string) $config['username']);
    $config['password'] = (string) $config['password'];
    $config['recipient'] = trim((string) $config['recipient']);
    $config['diagnostic_token'] = (string) $config['diagnostic_token'];
    $config['timeout'] = isset($config['timeout']) && filter_var($config['timeout'], FILTER_VALIDATE_INT)
        ? (int) $config['timeout']
        : 12;

    if (!$config['port'] || $config['port'] < 1 || $config['port'] > 65535
        || !in_array($config['encryption'], ['ssl', 'starttls'], true)
        || !filter_var($config['username'], FILTER_VALIDATE_EMAIL)
        || !filter_var($config['recipient'], FILTER_VALIDATE_EMAIL)
        || $config['timeout'] < 1
    ) {
        $message = 'Invalid SMTP host, port, encryption, email address, or timeout configuration.';
        smtpLog('CONFIG', $message);
        return ['success' => false, 'stage' => 'CONFIG', 'error' => $message];
    }

    return ['success' => true, 'config' => $config];
}

function smtpReadResponse($socket, $timeout)
{
    $response = '';
    $code = null;

    while (($line = fgets($socket, 515)) !== false) {
        $response .= $line;
        if (preg_match('/^(\d{3})([- ])/i', $line, $matches)) {
            $code = (int) $matches[1];
            if ($matches[2] === ' ') {
                return ['success' => true, 'code' => $code, 'response' => trim($response)];
            }
        } else {
            return ['success' => false, 'code' => $code, 'response' => 'Malformed SMTP response: ' . trim($line)];
        }
    }

    $meta = stream_get_meta_data($socket);
    $error = !empty($meta['timed_out'])
        ? 'Timed out waiting for SMTP server response after ' . $timeout . ' seconds.'
        : 'Connection closed before the SMTP response was complete.';
    return ['success' => false, 'code' => $code, 'response' => $error . ($response !== '' ? ' ' . trim($response) : '')];
}

function smtpExchange($socket, $command, $stage, $timeout)
{
    $length = strlen($command . "\r\n");
    $written = 0;
    while ($written < $length) {
        $result = fwrite($socket, substr($command . "\r\n", $written));
        if ($result === false || $result === 0) {
            $message = 'Failed to write SMTP command to server.';
            smtpLog($stage, $message);
            return ['success' => false, 'stage' => $stage, 'error' => $message];
        }
        $written += $result;
    }

    $result = smtpReadResponse($socket, $timeout);
    smtpLog($stage, $result['response'], $result['code']);
    $result['stage'] = $stage;
    $result['error'] = $result['success'] ? '' : $result['response'];
    return $result;
}

function smtpExpect($result, $expectedCodes)
{
    return $result['success'] && in_array($result['code'], $expectedCodes, true);
}

function smtpEnableTls($socket, $timeout)
{
    $warning = '';
    set_error_handler(function ($severity, $message) use (&$warning) {
        $warning = $message;
        return true;
    });
    try {
        $enabled = stream_socket_enable_crypto($socket, true, STREAM_CRYPTO_METHOD_TLS_CLIENT);
    } finally {
        restore_error_handler();
    }

    if ($enabled !== true) {
        $message = $warning !== '' ? $warning : 'Failed to enable TLS encryption.';
        smtpLog('STARTTLS', $message);
        return ['success' => false, 'stage' => 'STARTTLS', 'error' => $message];
    }

    stream_set_timeout($socket, $timeout);
    smtpLog('STARTTLS', 'TLS encryption enabled.');
    return ['success' => true, 'stage' => 'STARTTLS', 'error' => ''];
}

function smtpConnectAndAuthenticate($config)
{
    if (!extension_loaded('openssl')) {
        $stage = $config['encryption'] === 'ssl' ? 'SSL' : 'STARTTLS';
        $message = 'PHP OpenSSL extension is not loaded; SSL/STARTTLS cannot be used.';
        smtpLog($stage, $message);
        return ['success' => false, 'stage' => $stage, 'error' => $message];
    }

    $scheme = $config['encryption'] === 'ssl' ? 'ssl://' : 'tcp://';
    $context = stream_context_create([
        'ssl' => [
            'verify_peer' => true,
            'verify_peer_name' => true,
            'peer_name' => $config['host'],
            'SNI_enabled' => true,
        ],
    ]);

    $socket = stream_socket_client(
        $scheme . $config['host'] . ':' . $config['port'],
        $errno,
        $errstr,
        $config['timeout'],
        STREAM_CLIENT_CONNECT,
        $context
    );
    if (!$socket) {
        $stage = $config['encryption'] === 'ssl' ? 'SSL' : 'CONNECT';
        $message = 'Connection failed: ' . $errstr . ' (errno ' . $errno . ').';
        smtpLog($stage, $message);
        return ['success' => false, 'stage' => $stage, 'error' => $message];
    }
    stream_set_timeout($socket, $config['timeout']);

    $greeting = smtpReadResponse($socket, $config['timeout']);
    smtpLog('CONNECT', $greeting['response'], $greeting['code']);
    if (!smtpExpect($greeting, [220])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'CONNECT', 'error' => $greeting['response']];
    }

    $ehlo = smtpExchange($socket, 'EHLO ' . (gethostname() ?: 'localhost'), 'EHLO', $config['timeout']);
    if (!smtpExpect($ehlo, [250])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'EHLO', 'error' => $ehlo['error']];
    }

    if ($config['encryption'] === 'starttls') {
        $tls = smtpExchange($socket, 'STARTTLS', 'STARTTLS', $config['timeout']);
        if (!smtpExpect($tls, [220])) {
            fclose($socket);
            return ['success' => false, 'stage' => 'STARTTLS', 'error' => $tls['error']];
        }

        $tlsResult = smtpEnableTls($socket, $config['timeout']);
        if (!$tlsResult['success']) {
            fclose($socket);
            return $tlsResult;
        }

        $ehlo = smtpExchange($socket, 'EHLO ' . (gethostname() ?: 'localhost'), 'EHLO', $config['timeout']);
        if (!smtpExpect($ehlo, [250])) {
            fclose($socket);
            return ['success' => false, 'stage' => 'EHLO', 'error' => $ehlo['error']];
        }
    }

    $auth = smtpExchange($socket, 'AUTH LOGIN', 'AUTH', $config['timeout']);
    if (!smtpExpect($auth, [334])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'AUTH', 'error' => $auth['error']];
    }

    $username = smtpExchange($socket, base64_encode($config['username']), 'AUTH', $config['timeout']);
    if (!smtpExpect($username, [334])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'AUTH', 'error' => $username['error']];
    }

    $password = smtpExchange($socket, base64_encode(str_replace(' ', '', $config['password'])), 'AUTH', $config['timeout']);
    if (!smtpExpect($password, [235])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'AUTH', 'error' => $password['error']];
    }

    return ['success' => true, 'socket' => $socket];
}

function smtpTestConnection($config)
{
    $connection = smtpConnectAndAuthenticate($config);
    if (!$connection['success']) {
        return $connection;
    }

    fclose($connection['socket']);
    return ['success' => true, 'stage' => 'AUTHENTICATED'];
}

function smtpSendMessage($config, $subject, $htmlBody, $fromName, $replyTo)
{
    $connection = smtpConnectAndAuthenticate($config);
    if (!$connection['success']) {
        return $connection;
    }
    $socket = $connection['socket'];
    $timeout = $config['timeout'];

    $result = smtpExchange($socket, 'MAIL FROM: <' . $config['username'] . '>', 'MAIL FROM', $timeout);
    if (!smtpExpect($result, [250])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'MAIL FROM', 'error' => $result['error']];
    }

    $result = smtpExchange($socket, 'RCPT TO: <' . $config['recipient'] . '>', 'RCPT TO', $timeout);
    if (!smtpExpect($result, [250, 251, 252])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'RCPT TO', 'error' => $result['error']];
    }

    $result = smtpExchange($socket, 'DATA', 'DATA', $timeout);
    if (!smtpExpect($result, [354])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'DATA', 'error' => $result['error']];
    }

    $headers = "MIME-Version: 1.0\r\n";
    $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
    $headers .= "From: =?UTF-8?B?" . base64_encode($fromName) . "?= <" . $config['username'] . ">\r\n";
    $headers .= "To: <" . $config['recipient'] . ">\r\n";
    if ($replyTo !== '') {
        $headers .= "Reply-To: <" . $replyTo . ">\r\n";
    }
    $headers .= "Subject: =?UTF-8?B?" . base64_encode($subject) . "?=\r\n";
    $headers .= "Date: " . date('r') . "\r\n";
    $body = preg_replace('/(?m)^\./', '..', $htmlBody);
    $message = $headers . "\r\n" . $body . "\r\n.\r\n";

    $length = strlen($message);
    $written = 0;
    while ($written < $length) {
        $result = fwrite($socket, substr($message, $written));
        if ($result === false || $result === 0) {
            $error = 'Failed to write email data to SMTP server.';
            smtpLog('DATA', $error);
            fclose($socket);
            return ['success' => false, 'stage' => 'DATA', 'error' => $error];
        }
        $written += $result;
    }

    $result = smtpReadResponse($socket, $timeout);
    smtpLog('DATA', $result['response'], $result['code']);
    if (!smtpExpect($result, [250])) {
        fclose($socket);
        return ['success' => false, 'stage' => 'DATA', 'error' => $result['response']];
    }

    smtpExchange($socket, 'QUIT', 'QUIT', $timeout);
    fclose($socket);
    return ['success' => true, 'stage' => 'SENT'];
}
