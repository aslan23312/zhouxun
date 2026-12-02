<?php
session_start();
header("Content-Type: application/json; charset=utf-8");


    $username = isset($_POST['username']) ? $_POST['username'] : '';
    $password = isset($_POST['password']) ? $_POST['password'] : '';

    require_once __DIR__ . '/conn.php';

    // escape after $conn is available
    $username = $conn->real_escape_string($username);
    $password = $conn->real_escape_string($password);

    $sql = "SELECT * FROM users WHERE username = '$username' AND password = '$password'";
    $result = $conn->query($sql);

    $response = [];
    if($result->num_rows > 0) {
        $_SESSION['username'] = $username;
        $response['status'] = 'success';
        $response['message'] = '登录成功';
    } else {
        $response['status'] = 'error';
        $response['message'] = '用户名或密码错误';
    }
    echo json_encode($response);
?>