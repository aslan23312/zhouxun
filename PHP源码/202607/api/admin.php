<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$conn = getDB();

// 简易权限校验：仅 admin 用户（username = 'admin'）
$adminId = isset($_REQUEST['admin_id']) ? (int)$_REQUEST['admin_id'] : 0;
if ($adminId) {
    $st = $conn->prepare('SELECT username FROM users WHERE id = ?');
    $st->bind_param('i', $adminId);
    $st->execute();
    $row = $st->get_result()->fetch_assoc();
    if (!$row || $row['username'] != 'admin') {
        echo json_encode(array('code' => 403, 'msg' => '无管理权限', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
} else {
    echo json_encode(array('code' => 403, 'msg' => '无管理权限', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$action = isset($_REQUEST['action']) ? $_REQUEST['action'] : 'stats';

// 数据统计
if ($action == 'stats') {
    $stats = array();
    $tables = array('users', 'articles', 'comments', 'likes', 'favorites', 'feedback', 'sign_ins');
    foreach ($tables as $t) {
        $r = $conn->query("SELECT COUNT(*) AS c FROM {$t}");
        $stats[$t] = (int)$r->fetch_assoc()['c'];
    }
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $stats), JSON_UNESCAPED_UNICODE);
    exit;
}

// 反馈列表
if ($action == 'feedback') {
    $sql = 'SELECT f.*, u.username FROM feedback f LEFT JOIN users u ON f.user_id = u.id ORDER BY f.created_at DESC';
    $list = $conn->query($sql)->fetch_all(MYSQLI_ASSOC);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
    exit;
}

// 回复反馈
if ($action == 'reply' && $_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $fid = isset($input['feedback_id']) ? (int)$input['feedback_id'] : 0;
    $reply = isset($input['reply']) ? trim($input['reply']) : '';

    if (!$fid || $reply == '') {
        echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    $st = $conn->prepare('UPDATE feedback SET reply = ?, status = 1 WHERE id = ?');
    $st->bind_param('si', $reply, $fid);
    if ($st->execute()) {
        echo json_encode(array('code' => 0, 'msg' => '回复成功', 'data' => null), JSON_UNESCAPED_UNICODE);
    } else {
        echo json_encode(array('code' => 500, 'msg' => '回复失败', 'data' => null), JSON_UNESCAPED_UNICODE);
    }
    exit;
}

// 文章上下架（软删除/恢复）
if ($action == 'toggle_article' && $_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $aid = isset($input['article_id']) ? (int)$input['article_id'] : 0;

    if (!$aid) {
        echo json_encode(array('code' => 400, 'msg' => '缺少文章ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 查当前状态
    $st0 = $conn->prepare('SELECT deleted_at FROM articles WHERE id = ?');
    $st0->bind_param('i', $aid);
    $st0->execute();
    $a = $st0->get_result()->fetch_assoc();
    if (!$a) {
        echo json_encode(array('code' => 404, 'msg' => '文章不存在', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    if ($a['deleted_at'] === null) {
        $sql = 'UPDATE articles SET deleted_at = NOW() WHERE id = ?';
        $msg = '已下架';
    } else {
        $sql = 'UPDATE articles SET deleted_at = NULL WHERE id = ?';
        $msg = '已上架';
    }
    $st = $conn->prepare($sql);
    $st->bind_param('i', $aid);
    $st->execute();

    echo json_encode(array('code' => 0, 'msg' => $msg, 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

// 内容审核列表（支持状态筛选 + 类型筛选 + 搜索）
if ($action == 'pending' && $_SERVER['REQUEST_METHOD'] == 'GET') {
    $filter = isset($_GET['filter']) ? $_GET['filter'] : 'pending';
    $type = isset($_GET['type']) ? $_GET['type'] : '';
    $keyword = isset($_GET['keyword']) ? trim($_GET['keyword']) : '';
    $kw = $conn->real_escape_string($keyword);

    // 状态条件
    $statusCond = '';
    $tradeStatusCond = '';
    if ($filter == 'pending') { $statusCond = "status != 'approved'"; $tradeStatusCond = "status = 'off'"; }
    elseif ($filter == 'approved') { $statusCond = "status = 'approved'"; $tradeStatusCond = "status != 'off'"; }
    else { $statusCond = "1=1"; $tradeStatusCond = "1=1"; }

    // 关键字条件
    $kwCond = ($kw != '') ? "AND title LIKE '%{$kw}%'" : '';

    $articles = $comments = $products = $jobs = $services = $trades = array();
    if ($type == '' || $type == 'article') {
        $articles = $conn->query("SELECT a.id, a.title, a.status, a.reject_reason, 'article' AS type FROM articles a WHERE a.deleted_at IS NULL AND a.{$statusCond} {$kwCond}")->fetch_all(MYSQLI_ASSOC);
    }
    if ($type == '' || $type == 'comment') {
        $comments = $conn->query("SELECT id, content AS title, status, reject_reason, 'comment' AS type FROM comments WHERE {$statusCond} " . (($kw != '') ? "AND content LIKE '%{$kw}%'" : ''))->fetch_all(MYSQLI_ASSOC);
    }
    if ($type == '' || $type == 'product') {
        $products = $conn->query("SELECT id, title, status, reject_reason, 'product' AS type FROM products WHERE {$statusCond} {$kwCond}")->fetch_all(MYSQLI_ASSOC);
    }
    if ($type == '' || $type == 'job') {
        $jobs = $conn->query("SELECT id, title, status, reject_reason, 'job' AS type FROM jobs WHERE {$statusCond} {$kwCond}")->fetch_all(MYSQLI_ASSOC);
    }
    if ($type == '' || $type == 'service') {
        $services = $conn->query("SELECT id, name AS title, status, reject_reason, 'service' AS type FROM services WHERE {$statusCond} {$kwCond}")->fetch_all(MYSQLI_ASSOC);
    }
    if ($type == '' || $type == 'trade') {
        $trades = $conn->query("SELECT id, title, reject_reason, 'trade' AS type FROM trades WHERE {$tradeStatusCond} {$kwCond}")->fetch_all(MYSQLI_ASSOC);
    }

    $list = array_merge($articles, $comments, $products, $jobs, $services, $trades);
    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
    exit;
}

// 审核内容（通过/打回）+ 消息通知
if ($action == 'audit' && $_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $type = isset($input['type']) ? $input['type'] : 'article';
    $id = isset($input['id']) ? (int)$input['id'] : 0;
    $status = isset($input['status']) ? $input['status'] : 'approved';
    $reason = isset($input['reason']) ? trim($input['reason']) : '';

    if (!$id) { echo json_encode(array('code' => 400, 'msg' => '缺少ID', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }

    // 确定表名、通知字段、标题字段
    $table = 'articles';
    $userField = 'author_id';
    $titleField = 'title';
    $typeName = '文章';
    if ($type == 'comment') { $table = 'comments'; $userField = 'user_id'; $titleField = 'content'; $typeName = '评论'; }
    elseif ($type == 'product') { $table = 'products'; $userField = 'user_id'; $typeName = '商品'; }
    elseif ($type == 'job') { $table = 'jobs'; $userField = 'user_id'; $typeName = '职位'; }
    elseif ($type == 'service') { $table = 'services'; $userField = 'user_id'; $typeName = '服务'; }
    elseif ($type == 'trade') { $table = 'trades'; $userField = 'user_id'; $typeName = '交易'; }

    // 查标题和作者（通知用）
    $st0 = $conn->prepare("SELECT {$titleField} AS title, {$userField} AS uid FROM {$table} WHERE id = ?");
    $st0->bind_param('i', $id);
    $st0->execute();
    $item = $st0->get_result()->fetch_assoc();
    if (!$item) { echo json_encode(array('code' => 404, 'msg' => '内容不存在', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }

    // 交易特殊处理：通过=上架，打回=下架
    $approveStatus = ($type == 'trade') ? 'onsale' : 'approved';
    $rejectStatus = ($type == 'trade') ? 'off' : 'rejected';

    if ($status == 'approved') {
        $sql = "UPDATE {$table} SET status = '{$approveStatus}', reject_reason = NULL WHERE id = ?";
        $st = $conn->prepare($sql);
        $st->bind_param('i', $id);
        $st->execute();
        $content = '您发布的' . $typeName . '《' . $item['title'] . '》已通过审核';
        $st2 = $conn->prepare('INSERT INTO messages (sender_id, receiver_id, content) VALUES (?, ?, ?)');
        $st2->bind_param('iis', $adminId, $item['uid'], $content);
        $st2->execute();
        echo json_encode(array('code' => 0, 'msg' => '已通过', 'data' => null), JSON_UNESCAPED_UNICODE);
    } else {
        if ($reason == '') { echo json_encode(array('code' => 400, 'msg' => '请填写打回原因', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sql = "UPDATE {$table} SET status = '{$rejectStatus}', reject_reason = ? WHERE id = ?";
        $st = $conn->prepare($sql);
        $st->bind_param('si', $reason, $id);
        $st->execute();
        $content = '您发布的' . $typeName . '《' . $item['title'] . '》被驳回，原因：' . $reason;
        $st2 = $conn->prepare('INSERT INTO messages (sender_id, receiver_id, content) VALUES (?, ?, ?)');
        $st2->bind_param('iis', $adminId, $item['uid'], $content);
        $st2->execute();
        echo json_encode(array('code' => 0, 'msg' => '已驳回', 'data' => null), JSON_UNESCAPED_UNICODE);
    }
    exit;
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
