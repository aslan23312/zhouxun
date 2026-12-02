<?php
// 数据库连接配置
$db_host = '127.0.0.1';
$db_port = '3306';
$db_user = 'root';
$db_pass = '';
$db_name = 'users';
$db_charset = 'utf8mb4';

function getDB() {
    global $db_host, $db_user, $db_pass, $db_name, $db_port;
    $conn = @mysqli_connect($db_host, $db_user, $db_pass, $db_name, (int)$db_port);
    if (!$conn) {
        throw new Exception('数据库连接失败: ' . mysqli_connect_error());
    }
    mysqli_set_charset($conn, 'utf8mb4');
    return $conn;
}
