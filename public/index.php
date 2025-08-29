<?php

declare(strict_types=1);

function env($key, $default = null)
{
    return $_ENV[$key] ?? $_SERVER[$key] ?? $default;
}


?>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <title>App In Docker</title>
</head>
<body>
    <h2>Env</h2>
    <ul>
        <li>Окружение (APP_ENV): <?= env('APP_ENV') ?></li>
        <li>PHP_TARGET: <?= env('PHP_TARGET') ?></li>
        <li>Приложение (APP_NAME): <?= env('APP_NAME') ?></li>
        <li>Домен (APP_DOMAIN): <?= env('APP_DOMAIN') ?></li>
        <li>Админка (ADMIN_DOMAIN): <?= env('ADMIN_DOMAIN') ?></li>
        <li>БД (DB_NAME): <?= env('DB_NAME') ?></li>
        <li>БД (user) (DB_USER): <?= env('DB_USER') ?></li>
        <li>БД (password) (DB_PASSWORD): <?= env('DB_PASSWORD') ?></li>
        <li>XDEBUG_MODE: <?= env('XDEBUG_MODE') ?></li>
    </ul>

    <h2>PHP ext.</h2>
    <ul>
        <?php foreach(get_loaded_extensions() as $ext): ?>
            <li><?= " - $ext" ?></li>
        <?php endforeach; ?>
    </ul>
</body>
</html>