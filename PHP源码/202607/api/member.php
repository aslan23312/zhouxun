<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$conn = getDB();
$action = isset($_REQUEST['action']) ? $_REQUEST['action'] : '';

// GET：套餐列表 / 会员状态
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    if ($action == 'plans') {
        $list = $conn->query('SELECT * FROM member_plans ORDER BY days ASC')->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    if ($action == 'status') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        if (!$uid) {
            echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $st = $conn->prepare('SELECT COALESCE(member_expire, NULL) AS expire, COALESCE(points, 0) AS points FROM users WHERE id = ?');
        $st->bind_param('i', $uid);
        $st->execute();
        $r = $st->get_result()->fetch_assoc();
        $isMember = $r['expire'] !== null && strtotime($r['expire']) > time();
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array(
            'is_member' => $isMember,
            'expire' => $r['expire'],
            'points' => (int)$r['points']
        )), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

// POST：购买 / 积分兑换
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;

    if (!$uid) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 购买会员（模拟支付）
    if ($action == 'buy') {
        $planId = isset($input['plan_id']) ? (int)$input['plan_id'] : 0;
        $st = $conn->prepare('SELECT * FROM member_plans WHERE id = ?');
        $st->bind_param('i', $planId);
        $st->execute();
        $plan = $st->get_result()->fetch_assoc();
        if (!$plan) {
            echo json_encode(array('code' => 404, 'msg' => '套餐不存在', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }

        // 计算新到期时间
        $st2 = $conn->prepare('SELECT member_expire FROM users WHERE id = ?');
        $st2->bind_param('i', $uid);
        $st2->execute();
        $cur = $st2->get_result()->fetch_assoc()['member_expire'];
        $base = ($cur && strtotime($cur) > time()) ? strtotime($cur) : time();
        $newExpire = date('Y-m-d H:i:s', $base + $plan['days'] * 86400);

        $conn->query('BEGIN');
        $st3 = $conn->prepare('UPDATE users SET member_expire = ? WHERE id = ?');
        $st3->bind_param('si', $newExpire, $uid);
        $st3->execute();
        $st4 = $conn->prepare('INSERT INTO member_orders (user_id, plan_id, price) VALUES (?, ?, ?)');
        $st4->bind_param('iid', $uid, $planId, $plan['price']);
        $st4->execute();
        $conn->query('COMMIT');

        echo json_encode(array('code' => 0, 'msg' => '购买成功，会员有效期至 ' . $newExpire, 'data' => array('expire' => $newExpire)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 积分兑换会员天数（100积分 = 1天）
    if ($action == 'redeem') {
        $days = isset($input['days']) ? (int)$input['days'] : 0;
        if ($days <= 0) {
            echo json_encode(array('code' => 400, 'msg' => '兑换天数无效', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $cost = $days * 100;

        $st = $conn->prepare('SELECT COALESCE(points,0) AS p, member_expire FROM users WHERE id = ?');
        $st->bind_param('i', $uid);
        $st->execute();
        $r = $st->get_result()->fetch_assoc();
        if ($r['p'] < $cost) {
            echo json_encode(array('code' => 400, 'msg' => '积分不足', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $base = ($r['member_expire'] && strtotime($r['member_expire']) > time()) ? strtotime($r['member_expire']) : time();
        $newExpire = date('Y-m-d H:i:s', $base + $days * 86400);

        $st2 = $conn->prepare('UPDATE users SET points = points - ?, member_expire = ? WHERE id = ?');
        $st2->bind_param('isi', $cost, $newExpire, $uid);
        $st2->execute();

        echo json_encode(array('code' => 0, 'msg' => '兑换成功，+'.$days.'天会员', 'data' => array('expire' => $newExpire)), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
