<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;
if ($_SERVER['REQUEST_METHOD'] != 'POST') {
    echo json_encode(array('code' => 405, 'msg' => '仅支持POST', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

require_once dirname(__DIR__) . '/controllers/UserController.php';

$input = json_decode(file_get_contents('php://input'), true);
if (!$input) $input = $_POST;

$ctrl = new UserController();
$res = $ctrl->register($input);

echo json_encode($res, JSON_UNESCAPED_UNICODE);
