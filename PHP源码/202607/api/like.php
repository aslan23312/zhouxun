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

require_once dirname(__DIR__) . '/models/Interaction.php';

$input = json_decode(file_get_contents('php://input'), true);
if (!$input) $input = $_POST;

$aid = isset($input['article_id']) ? (int)$input['article_id'] : 0;
$uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;

if (!$aid || !$uid) {
    echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$inter = new Interaction();
$r = $inter->toggle('likes', $aid, $uid);

echo json_encode(array(
    'code' => 0,
    'msg' => $r['action'] == 'added' ? '点赞成功' : '已取消点赞',
    'data' => $r
), JSON_UNESCAPED_UNICODE);
