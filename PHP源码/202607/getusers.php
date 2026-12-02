<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;
if ($_SERVER['REQUEST_METHOD'] != 'GET') {
    echo json_encode(array('code' => 405, 'msg' => '仅支持GET', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

require_once __DIR__ . '/controllers/UserController.php';

$page    = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit   = isset($_GET['limit']) ? min(50, max(1, (int)$_GET['limit'])) : 20;
$keyword = isset($_GET['keyword']) ? trim($_GET['keyword']) : '';

$ctrl = new UserController();
$res = $ctrl->getAll($page, $limit, $keyword);

echo json_encode($res, JSON_UNESCAPED_UNICODE);
