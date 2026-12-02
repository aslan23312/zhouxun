<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$input = json_decode(file_get_contents('php://input'), true);
if (!$input) $input = $_POST;

$userId = isset($input['user_id']) ? (int)$input['user_id'] : 0;
$tool   = isset($input['tool']) ? trim($input['tool']) : '';

if (!$userId || $tool == '') {
    echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

$conn = getDB();
$today = date('Y-m-d');

// 每日每工具最多奖励 3 次
$st1 = $conn->prepare('SELECT COUNT(*) AS c FROM tool_usage WHERE user_id = ? AND tool = ? AND use_date = ?');
$st1->bind_param('iss', $userId, $tool, $today);
$st1->execute();
$count = $st1->get_result()->fetch_assoc()['c'];

if ($count >= 3) {
    echo json_encode(array('code' => 0, 'msg' => '今日该工具积分已达上限', 'data' => array('rewarded' => false)), JSON_UNESCAPED_UNICODE);
    exit;
}

// 记录使用 + 奖励 2 积分
$points = 2;
$st2 = $conn->prepare('INSERT INTO tool_usage (user_id, tool, use_date, points) VALUES (?, ?, ?, ?)');
$st2->bind_param('issi', $userId, $tool, $today, $points);
$st2->execute();

$st3 = $conn->prepare('UPDATE users SET points = COALESCE(points, 0) + ? WHERE id = ?');
$st3->bind_param('ii', $points, $userId);
$st3->execute();

echo json_encode(array('code' => 0, 'msg' => '奖励成功', 'data' => array('rewarded' => true, 'points' => $points)), JSON_UNESCAPED_UNICODE);
