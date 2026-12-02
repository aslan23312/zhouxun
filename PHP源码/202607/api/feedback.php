<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Feedback.php';

$fb = new Feedback();

// GET：我的反馈列表
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
    $page   = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit  = isset($_GET['limit']) ? min(50, max(1, (int)$_GET['limit'])) : 20;

    if (!$userId) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $r = $fb->getByUser($userId, $page, $limit);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $r), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：提交反馈
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    $userId  = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    $content = isset($input['content']) ? trim($input['content']) : '';
    $type    = isset($input['type']) ? $input['type'] : 'suggestion';

    if (!$userId) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
    if ($content == '') {
        echo json_encode(array('code' => 400, 'msg' => '反馈内容不能为空', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $id = $fb->create($userId, $content, $type);
    if ($id) {
        echo json_encode(array('code' => 0, 'msg' => '反馈已提交，感谢您的建议', 'data' => array('feedback_id' => $id)), JSON_UNESCAPED_UNICODE);
    } else {
        echo json_encode(array('code' => 500, 'msg' => '提交失败', 'data' => null), JSON_UNESCAPED_UNICODE);
    }
    exit;
}
