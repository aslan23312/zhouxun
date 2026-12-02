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

require_once __DIR__ . '/../models/User.php';

$id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
if (!$id) {
    echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$user = new User();
$u = $user->findById($id);
if (!$u) {
    echo json_encode(array('code' => 404, 'msg' => '用户不存在', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

// 不返回敏感信息
unset($u['password']);

// 统计
$conn = getDB();
$st1 = $conn->prepare('SELECT COUNT(*) AS c FROM articles WHERE author_id = ? AND deleted_at IS NULL');
$st1->bind_param('i', $id);
$st1->execute();
$articleCount = $st1->get_result()->fetch_assoc()['c'];

$st2 = $conn->prepare('SELECT COUNT(*) AS c FROM comments WHERE user_id = ?');
$st2->bind_param('i', $id);
$st2->execute();
$commentCount = $st2->get_result()->fetch_assoc()['c'];

$u['article_count'] = (int)$articleCount;
$u['comment_count'] = (int)$commentCount;

echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $u), JSON_UNESCAPED_UNICODE);
