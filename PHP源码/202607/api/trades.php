<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$conn = getDB();
$action = isset($_REQUEST['action']) ? $_REQUEST['action'] : '';

// GET 请求
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    // 交易列表
    if ($action == '' || $action == 'list') {
        $category = isset($_GET['category']) ? trim($_GET['category']) : '';
        $keyword  = isset($_GET['keyword']) ? trim($_GET['keyword']) : '';

        $where = "WHERE t.status = 'onsale'";
        $params = array();
        $types = '';
        if ($category != '') {
            $where .= ' AND t.category = ?';
            $params[] = $category;
            $types .= 's';
        }
        if ($keyword != '') {
            $where .= ' AND (t.title LIKE ? OR t.description LIKE ?)';
            $kw = '%' . $keyword . '%';
            $params[] = $kw; $params[] = $kw;
            $types .= 'ss';
        }

        $sql = "SELECT t.*, u.username AS seller_name FROM trades t
                LEFT JOIN users u ON t.user_id = u.id
                {$where} ORDER BY t.created_at DESC";
        $st = $conn->prepare($sql);
        if (!empty($params)) $st->bind_param($types, ...$params);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 交易详情
    if ($action == 'detail') {
        $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
        if (!$id) {
            echo json_encode(array('code' => 400, 'msg' => '缺少交易ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $sql = "SELECT t.*, u.username AS seller_name FROM trades t
                LEFT JOIN users u ON t.user_id = u.id WHERE t.id = ?";
        $st = $conn->prepare($sql);
        $st->bind_param('i', $id);
        $st->execute();
        $trade = $st->get_result()->fetch_assoc();
        if (!$trade) {
            echo json_encode(array('code' => 404, 'msg' => '信息不存在', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $trade), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 我的发布
    if ($action == 'my') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        if (!$uid) {
            echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $sql = 'SELECT * FROM trades WHERE user_id = ? ORDER BY created_at DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

// POST 请求
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    // 发布交易信息
    if ($action == 'create') {
        $uid  = isset($input['user_id']) ? (int)$input['user_id'] : 0;
        $title = isset($input['title']) ? trim($input['title']) : '';
        $desc = isset($input['description']) ? trim($input['description']) : '';
        $price = isset($input['price']) ? (float)$input['price'] : 0;
        $category = isset($input['category']) ? $input['category'] : 'ship';
        $image = isset($input['image']) ? $input['image'] : '';

        if (!$uid || $title == '' || $desc == '') {
            echo json_encode(array('code' => 400, 'msg' => '标题和描述不能为空', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }

        $sql = "INSERT INTO trades (user_id, title, description, price, category, image, status) VALUES (?, ?, ?, ?, ?, ?, 'off')";
        $st = $conn->prepare($sql);
        $st->bind_param('issdss', $uid, $title, $desc, $price, $category, $image);
        if ($st->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '发布成功，待审核', 'data' => array('trade_id' => $st->insert_id)), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '发布失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 更新状态（在售/已售/下架）
    if ($action == 'status') {
        $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
        $tid = isset($input['trade_id']) ? (int)$input['trade_id'] : 0;
        $status = isset($input['status']) ? $input['status'] : 'onsale';
        if (!in_array($status, array('onsale', 'sold', 'off'))) $status = 'onsale';

        if (!$uid || !$tid) {
            echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }

        $sql = 'UPDATE trades SET status = ? WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('sii', $status, $tid, $uid);
        if ($st->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '状态已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '更新失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 更改交易信息（仅自己发布）
    if ($action == 'update') {
        $tid = isset($input['trade_id']) ? (int)$input['trade_id'] : 0;
        $chk = $conn->prepare('SELECT user_id FROM trades WHERE id = ?');
        $chk->bind_param('i', $tid);
        $chk->execute();
        $tr = $chk->get_result()->fetch_assoc();
        if (!$tr || $tr['user_id'] != $uid) { echo json_encode(array('code' => 403, 'msg' => '无权修改', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sets = array(); $params = array(); $t = '';
        $fields = array('title' => 'title', 'description' => 'description', 'price' => 'price', 'category' => 'category', 'image' => 'image');
        foreach ($fields as $k => $col) {
            if (isset($input[$k])) { $sets[] = "$col = ?"; $params[] = $input[$k]; $t .= ($k == 'price') ? 'd' : 's'; }
        }
        if (empty($sets)) { echo json_encode(array('code' => 400, 'msg' => '无更新内容', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $params[] = $tid; $t .= 'i';
        $sql = 'UPDATE trades SET ' . implode(', ', $sets) . ' WHERE id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param($t, ...$params);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 删除交易信息（仅自己发布）
    if ($action == 'delete') {
        $tid = isset($input['trade_id']) ? (int)$input['trade_id'] : 0;
        $sql = 'DELETE FROM trades WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $tid, $uid);
        if ($st->execute() && $st->affected_rows > 0) {
            echo json_encode(array('code' => 0, 'msg' => '已删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 404, 'msg' => '信息不存在或无权删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
