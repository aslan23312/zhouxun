<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;
if ($_SERVER['REQUEST_METHOD'] != 'POST') {
    echo json_encode(array('code' => 405, 'msg' => '仅支持POST', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

require_once dirname(__DIR__) . '/config/database.php';

$input = json_decode(file_get_contents('php://input'), true);
if (!$input) $input = $_POST;

$userId = isset($input['user_id']) ? (int)$input['user_id'] : 0;
if (!$userId) {
    echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$conn = getDB();

// 允许修改的字段
$allowed = array('username', 'email', 'phone', 'address', 'gender', 'birthdate');
$sets = array();
$params = array();
$t = '';

foreach ($allowed as $f) {
    if (isset($input[$f]) && $input[$f] !== '') {
        $sets[] = "{$f} = ?";
        $params[] = $input[$f];
        $t .= 's';
    }
}

if (empty($sets)) {
    echo json_encode(array('code' => 400, 'msg' => '没有要更新的字段', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

// 如果改用户名，先查重
if (isset($input['username'])) {
    $check = $conn->prepare('SELECT id FROM users WHERE username = ? AND id != ?');
    $check->bind_param('si', $input['username'], $userId);
    $check->execute();
    if ($check->get_result()->fetch_assoc()) {
        echo json_encode(array('code' => 409, 'msg' => '用户名已被占用', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

$params[] = $userId;
$t .= 'i';

$sql = 'UPDATE users SET ' . implode(', ', $sets) . ' WHERE id = ?';
$stmt = $conn->prepare($sql);
$stmt->bind_param($t, ...$params);

if ($stmt->execute()) {
    // 返回更新后的用户信息
    $r = $conn->prepare('SELECT id, username, gender, email, phone, address, birthdate, created_at FROM users WHERE id = ?');
    $r->bind_param('i', $userId);
    $r->execute();
    $user = $r->get_result()->fetch_assoc();

    echo json_encode(array('code' => 0, 'msg' => '更新成功', 'data' => $user), JSON_UNESCAPED_UNICODE);
} else {
    echo json_encode(array('code' => 500, 'msg' => '更新失败', 'data' => null), JSON_UNESCAPED_UNICODE);
}
