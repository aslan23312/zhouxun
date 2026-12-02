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

require_once dirname(__DIR__) . '/config/database.php';

$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
$limit  = isset($_GET['limit']) ? min(20, max(1, (int)$_GET['limit'])) : 6;

$conn = getDB();

// 1. 统计用户最常交互的文章类型（收藏 + 点赞 + 评论）
$preferType = '';
if ($userId > 0) {
    $sql = "SELECT a.type, COUNT(*) AS cnt FROM (
                SELECT article_id FROM favorites WHERE user_id = ?
                UNION ALL SELECT article_id FROM likes WHERE user_id = ?
                UNION ALL SELECT article_id FROM comments WHERE user_id = ?
            ) t JOIN articles a ON t.article_id = a.id
            WHERE a.deleted_at IS NULL
            GROUP BY a.type ORDER BY cnt DESC LIMIT 1";
    $st = $conn->prepare($sql);
    $st->bind_param('iii', $userId, $userId, $userId);
    $st->execute();
    $row = $st->get_result()->fetch_assoc();
    if ($row) $preferType = $row['type'];
}

// 2. 推荐：优先同类型热门文章，排除已交互的
if ($preferType != '') {
    $sql2 = "SELECT a.*, u.username AS author_name FROM articles a
             LEFT JOIN users u ON a.author_id = u.id
             WHERE a.deleted_at IS NULL AND a.type = ?
               AND a.id NOT IN (
                   SELECT article_id FROM favorites WHERE user_id = ?
                   UNION SELECT article_id FROM likes WHERE user_id = ?
               )
             ORDER BY a.views DESC LIMIT ?";
    $st2 = $conn->prepare($sql2);
    $st2->bind_param('siii', $preferType, $userId, $userId, $limit);
} else {
    // 无偏好：推荐全站热门
    $sql2 = "SELECT a.*, u.username AS author_name FROM articles a
             LEFT JOIN users u ON a.author_id = u.id
             WHERE a.deleted_at IS NULL
             ORDER BY a.views DESC LIMIT ?";
    $st2 = $conn->prepare($sql2);
    $st2->bind_param('i', $limit);
}
$st2->execute();
$list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

echo json_encode(array(
    'code' => 0,
    'msg' => 'success',
    'data' => array('list' => $list, 'prefer_type' => $preferType)
), JSON_UNESCAPED_UNICODE);
