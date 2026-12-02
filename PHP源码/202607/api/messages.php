<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Message.php';

$msg = new Message();

// GET：获取会话列表 或 两人对话记录
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $action = isset($_GET['action']) ? $_GET['action'] : '';

    // 会话列表
    if ($action == 'conversations') {
        $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        if (!$userId) {
            echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $list = $msg->getConversations($userId);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 两人对话记录
    $userA = isset($_GET['user_a']) ? (int)$_GET['user_a'] : 0;
    $userB = isset($_GET['user_b']) ? (int)$_GET['user_b'] : 0;
    $page  = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(50, max(1, (int)$_GET['limit'])) : 30;

    if (!$userA || !$userB) {
        echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $r = $msg->getConversation($userA, $userB, $page, $limit);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $r), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：发送私信
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    $senderId   = isset($input['sender_id']) ? (int)$input['sender_id'] : 0;
    $receiverId = isset($input['receiver_id']) ? (int)$input['receiver_id'] : 0;
    $content    = isset($input['content']) ? trim($input['content']) : '';

    if (!$senderId || !$receiverId) {
        echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
    if ($content == '') {
        echo json_encode(array('code' => 400, 'msg' => '消息不能为空', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $mid = $msg->send($senderId, $receiverId, $content);
    if ($mid) {
        echo json_encode(array('code' => 0, 'msg' => '发送成功', 'data' => array('message_id' => $mid)), JSON_UNESCAPED_UNICODE);
    } else {
        echo json_encode(array('code' => 500, 'msg' => '发送失败', 'data' => null), JSON_UNESCAPED_UNICODE);
    }
    exit;
}
