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
    // 职位列表
    if ($action == '' || $action == 'list') {
        $shipType = isset($_GET['ship_type']) ? trim($_GET['ship_type']) : '';
        $where = "WHERE status = 'approved'";
        $params = array(); $types = '';
        if ($shipType != '') { $where .= ' AND ship_type = ?'; $params[] = $shipType; $types .= 's'; }
        $sql = "SELECT * FROM jobs {$where} ORDER BY id DESC";
        $st = $conn->prepare($sql);
        if (!empty($params)) $st->bind_param($types, ...$params);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 职位详情
    if ($action == 'detail') {
        $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
        $st = $conn->prepare('SELECT * FROM jobs WHERE id = ?');
        $st->bind_param('i', $id);
        $st->execute();
        $job = $st->get_result()->fetch_assoc();
        if (!$job) { echo json_encode(array('code' => 404, 'msg' => '职位不存在', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $job), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我的简历
    if ($action == 'resume') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $st = $conn->prepare('SELECT * FROM resumes WHERE user_id = ?');
        $st->bind_param('i', $uid);
        $st->execute();
        $resume = $st->get_result()->fetch_assoc();
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $resume), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 投递记录
    if ($action == 'applications') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT a.*, j.title AS job_title, j.company FROM applications a JOIN jobs j ON a.job_id = j.id WHERE a.user_id = ? ORDER BY a.id DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我发布的职位
    if ($action == 'my') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT * FROM jobs WHERE user_id = ? ORDER BY id DESC';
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
    $action = isset($input['action']) ? $input['action'] : $action;
    $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
    if (!$uid) { echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }

    // 保存简历
    if ($action == 'save_resume') {
        $name = isset($input['name']) ? trim($input['name']) : '';
        $phone = isset($input['phone']) ? trim($input['phone']) : '';
        $experience = isset($input['experience']) ? trim($input['experience']) : '';
        $education = isset($input['education']) ? trim($input['education']) : '';
        $skills = isset($input['skills']) ? trim($input['skills']) : '';

        $st0 = $conn->prepare('SELECT id FROM resumes WHERE user_id = ?');
        $st0->bind_param('i', $uid);
        $st0->execute();
        if ($row = $st0->get_result()->fetch_assoc()) {
            $sql = 'UPDATE resumes SET name=?, phone=?, experience=?, education=?, skills=? WHERE id=?';
            $st = $conn->prepare($sql);
            $st->bind_param('sssssi', $name, $phone, $experience, $education, $skills, $row['id']);
        } else {
            $sql = 'INSERT INTO resumes (user_id, name, phone, experience, education, skills) VALUES (?,?,?,?,?,?)';
            $st = $conn->prepare($sql);
            $st->bind_param('isssss', $uid, $name, $phone, $experience, $education, $skills);
        }
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '简历已保存', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 投递
    if ($action == 'apply') {
        $jobId = isset($input['job_id']) ? (int)$input['job_id'] : 0;
        $resumeId = isset($input['resume_id']) ? (int)$input['resume_id'] : 0;
        if (!$jobId || !$resumeId) {
            echo json_encode(array('code' => 400, 'msg' => '请先完善简历', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        // 防重复投递
        $st0 = $conn->prepare('SELECT id FROM applications WHERE user_id = ? AND job_id = ?');
        $st0->bind_param('ii', $uid, $jobId);
        $st0->execute();
        if ($st0->get_result()->fetch_assoc()) {
            echo json_encode(array('code' => 409, 'msg' => '已投递过该职位', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $st = $conn->prepare('INSERT INTO applications (user_id, job_id, resume_id) VALUES (?, ?, ?)');
        $st->bind_param('iii', $uid, $jobId, $resumeId);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '投递成功', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 撤销投递
    if ($action == 'cancel') {
        $appId = isset($input['application_id']) ? (int)$input['application_id'] : 0;
        if (!$uid || !$appId) {
            echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $sql = 'DELETE FROM applications WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $appId, $uid);
        if ($st->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '投递已撤销', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '撤销失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 发布职位（需认证）
    if ($action == 'create') {
        $stc = $conn->prepare('SELECT is_certified FROM users WHERE id = ?');
        $stc->bind_param('i', $uid);
        $stc->execute();
        if ((int)$stc->get_result()->fetch_assoc()['is_certified'] != 1) {
            echo json_encode(array('code' => 403, 'msg' => '发布招聘需先完成官方公司认证', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $title = isset($input['title']) ? trim($input['title']) : '';
        if ($title == '') { echo json_encode(array('code' => 400, 'msg' => '职位名称不能为空', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $company = isset($input['company']) ? $input['company'] : '';
        $salary = isset($input['salary']) ? $input['salary'] : '';
        $location = isset($input['location']) ? $input['location'] : '';
        $shipType = isset($input['ship_type']) ? $input['ship_type'] : '';
        $requirements = isset($input['requirements']) ? $input['requirements'] : '';
        $description = isset($input['description']) ? $input['description'] : '';
        $sql = "INSERT INTO jobs (title, company, salary, location, ship_type, requirements, description, user_id, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending')";
        $st = $conn->prepare($sql);
        $st->bind_param('sssssssi', $title, $company, $salary, $location, $shipType, $requirements, $description, $uid);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '发布成功，待审核', 'data' => array('job_id' => $st->insert_id)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 更改职位（仅自己发布）
    if ($action == 'update') {
        $id = isset($input['job_id']) ? (int)$input['job_id'] : 0;
        $chk = $conn->prepare('SELECT user_id FROM jobs WHERE id = ?');
        $chk->bind_param('i', $id);
        $chk->execute();
        $job = $chk->get_result()->fetch_assoc();
        if (!$job || $job['user_id'] != $uid) { echo json_encode(array('code' => 403, 'msg' => '无权修改', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sets = array(); $params = array(); $t = '';
        $fields = array('title' => 'title', 'company' => 'company', 'salary' => 'salary', 'location' => 'location', 'ship_type' => 'ship_type', 'requirements' => 'requirements', 'description' => 'description');
        foreach ($fields as $k => $col) {
            if (isset($input[$k])) { $sets[] = "$col = ?"; $params[] = $input[$k]; $t .= 's'; }
        }
        if (empty($sets)) { echo json_encode(array('code' => 400, 'msg' => '无更新内容', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $params[] = $id; $t .= 'i';
        $sql = 'UPDATE jobs SET ' . implode(', ', $sets) . ' WHERE id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param($t, ...$params);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 删除职位（仅自己发布）
    if ($action == 'delete') {
        $id = isset($input['job_id']) ? (int)$input['job_id'] : 0;
        $sql = 'DELETE FROM jobs WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $id, $uid);
        if ($st->execute() && $st->affected_rows > 0) {
            echo json_encode(array('code' => 0, 'msg' => '已删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 404, 'msg' => '职位不存在或无权删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
