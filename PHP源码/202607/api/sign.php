<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Sign.php';

$sign = new Sign();

// GET：查询签到状态
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
    if (!$userId) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
    $r = $sign->getStatus($userId);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $r), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：执行签到
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    $userId = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    if (!$userId) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $r = $sign->sign($userId);
    echo json_encode($r, JSON_UNESCAPED_UNICODE);
    exit;
}
