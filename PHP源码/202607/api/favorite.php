<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Interaction.php';
$inter = new Interaction();

// GET：用户收藏列表
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(20, max(1, (int)$_GET['limit'])) : 10;

    if (!$uid) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $r = $inter->getUserFavorites($uid, $page, $limit);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $r), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：切换收藏
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    $aid = isset($input['article_id']) ? (int)$input['article_id'] : 0;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;

    if (!$aid || !$uid) {
        echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $r = $inter->toggle('favorites', $aid, $uid);

    echo json_encode(array(
        'code' => 0,
        'msg' => $r['action'] == 'added' ? '收藏成功' : '已取消收藏',
        'data' => $r
    ), JSON_UNESCAPED_UNICODE);
    exit;
}
