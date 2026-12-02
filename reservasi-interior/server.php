<?php

$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));
$ext = strtolower(pathinfo($uri, PATHINFO_EXTENSION));

$mimes = [
    'png'  => 'image/png',
    'jpg'  => 'image/jpeg',
    'jpeg' => 'image/jpeg',
    'gif'  => 'image/gif',
    'webp' => 'image/webp',
    'svg'  => 'image/svg+xml',
    'css'  => 'text/css',
    'js'   => 'application/javascript',
    'ico'  => 'image/x-icon',
];

// Kalau file static benar-benar ada di disk, serve langsung + tambah CORS
if ($uri !== '/' && file_exists(__DIR__ . '/public' . $uri)) {
    if (isset($mimes[$ext])) {
        header('Content-Type: ' . $mimes[$ext]);
    }
    // CORS hanya untuk static files yang tidak melewati Laravel
    header('Access-Control-Allow-Origin: *');
    return false;
}

// Semua request lain (termasuk /api/*) diteruskan ke Laravel
// Laravel middleware yang handle CORS-nya
require_once __DIR__ . '/public/index.php';