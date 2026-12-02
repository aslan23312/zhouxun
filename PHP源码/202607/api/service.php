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
    // 服务列表
    if ($action == '' || $action == 'list') {
        $category = isset($_GET['category']) ? trim($_GET['category']) : '';
        $where = "WHERE status = 'approved'";
        $params = array(); $types = '';
        if ($category != '') { $where .= ' AND category = ?'; $params[] = $category; $types .= 's'; }
        $sql = "SELECT * FROM services {$where} ORDER BY id DESC";
        $st = $conn->prepare($sql);
        if (!empty($params)) $st->bind_param($types, ...$params);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 服务详情
    if ($action == 'detail') {
        $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
        $st = $conn->prepare('SELECT * FROM services WHERE id = ?');
        $st->bind_param('i', $id);
        $st->execute();
        $s = $st->get_result()->fetch_assoc();
        if (!$s) { echo json_encode(array('code' => 404, 'msg' => '服务不存在', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $s), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我的预约
    if ($action == 'orders') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT o.*, s.name AS service_name, s.provider FROM service_orders o JOIN services s ON o.service_id = s.id WHERE o.user_id = ? ORDER BY o.id DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我发布的服务
    if ($action == 'my') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT * FROM services WHERE user_id = ? ORDER BY id DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

// POST：预约下单 / 取消预约
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $action = isset($input['action']) ? $input['action'] : $action;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;

    // 取消预约
    if ($action == 'cancel') {
        $oid = isset($input['order_id']) ? (int)$input['order_id'] : 0;
        if (!$uid || !$oid) { echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sql = 'DELETE FROM service_orders WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $oid, $uid);
        if ($st->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '预约已取消', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '取消失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 预约下单（action 为空时）
    if ($action == '') {
        $sid = isset($input['service_id']) ? (int)$input['service_id'] : 0;
        $time = isset($input['time']) ? trim($input['time']) : '';
        $contact = isset($input['contact']) ? trim($input['contact']) : '';
        $shipInfo = isset($input['ship_info']) ? trim($input['ship_info']) : '';

        if (!$uid || !$sid) { echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        if ($time == '' || $contact == '') {
            echo json_encode(array('code' => 400, 'msg' => '请填写预约时间和联系方式', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }

        $sql = 'INSERT INTO service_orders (user_id, service_id, reserve_time, contact, ship_info) VALUES (?, ?, ?, ?, ?)';
        $st = $conn->prepare($sql);
        $st->bind_param('iisss', $uid, $sid, $time, $contact, $shipInfo);
        if ($st->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '预约成功，等待服务商确认', 'data' => array('order_id' => $st->insert_id)), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '预约失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

// POST：发布/更改/删除服务（需认证）
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $action = isset($input['action']) ? $input['action'] : $action;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    if (!$uid) { echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }

    // 发布服务（需认证）
    if ($action == 'create') {
        $stc = $conn->prepare('SELECT is_certified FROM users WHERE id = ?');
        $stc->bind_param('i', $uid);
        $stc->execute();
        if ((int)$stc->get_result()->fetch_assoc()['is_certified'] != 1) {
            echo json_encode(array('code' => 403, 'msg' => '发布服务需先完成官方公司认证', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $name = isset($input['name']) ? trim($input['name']) : '';
        if ($name == '') { echo json_encode(array('code' => 400, 'msg' => '服务名称不能为空', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $provider = isset($input['provider']) ? $input['provider'] : '';
        $category = isset($input['category']) ? $input['category'] : 'repair';
        $price = isset($input['price']) ? $input['price'] : '';
        $scope = isset($input['scope']) ? $input['scope'] : '';
        $description = isset($input['description']) ? $input['description'] : '';
        $sql = "INSERT INTO services (name, provider, category, price, scope, description, user_id, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending')";
        $st = $conn->prepare($sql);
        $st->bind_param('ssssssi', $name, $provider, $category, $price, $scope, $description, $uid);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '发布成功，待审核', 'data' => array('service_id' => $st->insert_id)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 更改服务（仅自己发布）
    if ($action == 'update') {
        $id = isset($input['service_id']) ? (int)$input['service_id'] : 0;
        $chk = $conn->prepare('SELECT user_id FROM services WHERE id = ?');
        $chk->bind_param('i', $id);
        $chk->execute();
        $svc = $chk->get_result()->fetch_assoc();
        if (!$svc || $svc['user_id'] != $uid) { echo json_encode(array('code' => 403, 'msg' => '无权修改', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sets = array(); $params = array(); $t = '';
        $fields = array('name' => 'name', 'provider' => 'provider', 'category' => 'category', 'price' => 'price', 'scope' => 'scope', 'description' => 'description');
        foreach ($fields as $k => $col) {
            if (isset($input[$k])) { $sets[] = "$col = ?"; $params[] = $input[$k]; $t .= 's'; }
        }
        if (empty($sets)) { echo json_encode(array('code' => 400, 'msg' => '无更新内容', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $params[] = $id; $t .= 'i';
        $sql = 'UPDATE services SET ' . implode(', ', $sets) . ' WHERE id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param($t, ...$params);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 删除服务（仅自己发布）
    if ($action == 'delete') {
        $id = isset($input['service_id']) ? (int)$input['service_id'] : 0;
        $sql = 'DELETE FROM services WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $id, $uid);
        if ($st->execute() && $st->affected_rows > 0) {
            echo json_encode(array('code' => 0, 'msg' => '已删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 404, 'msg' => '服务不存在或无权删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
