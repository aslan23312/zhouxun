<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
if (!$userId) {
    echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$conn = getDB();

// 我发的文章收到的评论
$csql = "SELECT c.id, c.content, c.created_at, c.article_id, a.title AS article_title,
         u.username AS from_user, 'comment' AS ntype
         FROM comments c
         JOIN articles a ON c.article_id = a.id
         JOIN users u ON c.user_id = u.id
         WHERE a.author_id = ? AND c.user_id != ?
         ORDER BY c.created_at DESC LIMIT 15";
$cst = $conn->prepare($csql);
$cst->bind_param('ii', $userId, $userId);
$cst->execute();
$comments = $cst->get_result()->fetch_all(MYSQLI_ASSOC);

// 我发的文章收到的赞
$lsql = "SELECT l.id, l.created_at, l.article_id, a.title AS article_title,
         u.username AS from_user, 'like' AS ntype
         FROM likes l
         JOIN articles a ON l.article_id = a.id
         JOIN users u ON l.user_id = u.id
         WHERE a.author_id = ? AND l.user_id != ?
         ORDER BY l.created_at DESC LIMIT 15";
$lst = $conn->prepare($lsql);
$lst->bind_param('ii', $userId, $userId);
$lst->execute();
$likes = $lst->get_result()->fetch_all(MYSQLI_ASSOC);

// 合并并按时间排序
$list = array_merge($comments, $likes);
usort($list, function($a, $b) {
    return strcmp($b['created_at'], $a['created_at']);
});
$list = array_slice($list, 0, 20);

// 未读数量（简化处理：总数）
$total = count($list);

echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array(
    'list' => $list,
    'total' => $total
)), JSON_UNESCAPED_UNICODE);
