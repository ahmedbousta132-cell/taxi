<?php
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

require_once __DIR__ . '/smtp-client.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(['success' => false, 'stage' => 'REQUEST', 'error' => 'GET required.']);
    exit;
}

$token = isset($_GET['token']) && is_string($_GET['token']) ? $_GET['token'] : '';
if ($token === '' || !is_file(__DIR__ . '/config.php')) {
    http_response_code(403);
    echo json_encode(['success' => false, 'stage' => 'AUTHORIZATION', 'error' => 'Invalid diagnostic token.']);
    exit;
}

$loaded = loadSmtpConfig($token);
if (!$loaded['success']) {
    $status = $loaded['stage'] === 'AUTHORIZATION' ? 403 : 503;
    http_response_code($status);
    echo json_encode(['success' => false, 'stage' => $loaded['stage'], 'error' => $loaded['error']]);
    exit;
}

$result = smtpTestConnection($loaded['config']);
if (!$result['success']) {
    http_response_code(502);
    echo json_encode(['success' => false, 'stage' => $result['stage'], 'error' => $result['error']]);
    exit;
}

echo json_encode(['success' => true, 'stage' => $result['stage']]);
