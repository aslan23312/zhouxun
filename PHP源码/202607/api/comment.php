<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Comment.php';

$cmt = new Comment();

// GET：评论列表（按文章或按用户）
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $aid = isset($_GET['article_id']) ? (int)$_GET['article_id'] : 0;
    $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
    $page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
    $limit = isset($_GET['limit']) ? min(50, max(1, (int)$_GET['limit'])) : 20;

    if (!$aid && !$uid) {
        echo json_encode(array('code' => 400, 'msg' => '缺少文章ID或用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    if ($uid) {
        $r = $cmt->getByUser($uid, $page, $limit);
    } else {
        $r = $cmt->getByArticle($aid, $page, $limit);
    }
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $r), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：发表评论 / 删除评论
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    // 删除评论
    $action = isset($input['action']) ? $input['action'] : '';
    if ($action == 'delete') {
        $cid = isset($input['comment_id']) ? (int)$input['comment_id'] : 0;
        $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;

        if (!$cid || !$uid) {
            echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }

        if ($cmt->delete($cid, $uid)) {
            echo json_encode(array('code' => 0, 'msg' => '删除成功', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 404, 'msg' => '评论不存在或无权删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 发表评论
    $aid = isset($input['article_id']) ? (int)$input['article_id'] : 0;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    $txt = isset($input['content']) ? trim($input['content']) : '';

    if (!$aid || !$uid) {
        echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
    if ($txt == '') {
        echo json_encode(array('code' => 400, 'msg' => '评论不能为空', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $cid = $cmt->create($aid, $uid, $txt);
    if ($cid) {
        echo json_encode(array('code' => 0, 'msg' => '评论成功', 'data' => array('comment_id' => $cid)), JSON_UNESCAPED_UNICODE);
    } else {
        echo json_encode(array('code' => 500, 'msg' => '评论失败', 'data' => null), JSON_UNESCAPED_UNICODE);
    }
    exit;
}
