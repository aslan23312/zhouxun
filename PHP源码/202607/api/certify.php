<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/config/database.php';

$conn = getDB();

// GET：查询认证状态
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
    if (!$userId) {
        echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }
    $st = $conn->prepare('SELECT * FROM certifications WHERE user_id = ?');
    $st->bind_param('i', $userId);
    $st->execute();
    $cert = $st->get_result()->fetch_assoc();

    $st2 = $conn->prepare('SELECT is_certified FROM users WHERE id = ?');
    $st2->bind_param('i', $userId);
    $st2->execute();
    $isCert = (int)$st2->get_result()->fetch_assoc()['is_certified'];

    echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array(
        'cert' => $cert,
        'is_certified' => $isCert
    )), JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：提交认证
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    $userId      = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    $companyName = isset($input['company_name']) ? trim($input['company_name']) : '';
    $licenseNo   = isset($input['license_no']) ? trim($input['license_no']) : '';
    $contact     = isset($input['contact']) ? trim($input['contact']) : '';

    if (!$userId || $companyName == '') {
        echo json_encode(array('code' => 400, 'msg' => '请填写公司名称', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 已提交过则更新（重新提交审核）
    $st0 = $conn->prepare('SELECT id FROM certifications WHERE user_id = ?');
    $st0->bind_param('i', $userId);
    $st0->execute();
    if ($row = $st0->get_result()->fetch_assoc()) {
        $sql = 'UPDATE certifications SET company_name = ?, license_no = ?, contact = ?, status = 0 WHERE id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('sssi', $companyName, $licenseNo, $contact, $row['id']);
    } else {
        $sql = 'INSERT INTO certifications (user_id, company_name, license_no, contact) VALUES (?, ?, ?, ?)';
        $st = $conn->prepare($sql);
        $st->bind_param('isss', $userId, $companyName, $licenseNo, $contact);
    }
    $st->execute();

    echo json_encode(array('code' => 0, 'msg' => '认证已提交，等待审核', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
