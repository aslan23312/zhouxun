<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/models/Course.php';

$course = new Course();
$action = isset($_REQUEST['action']) ? $_REQUEST['action'] : '';

// GET 请求
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    // 课程列表
    if ($action == '' || $action == 'list') {
        $list = $course->getList();
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 课程详情
    if ($action == 'detail') {
        $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
        if (!$id) {
            echo json_encode(array('code' => 400, 'msg' => '缺少课程ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $detail = $course->getDetail($id);
        if (!$detail) {
            echo json_encode(array('code' => 404, 'msg' => '课程不存在', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $detail), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我的课程
    if ($action == 'my') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        if (!$uid) {
            echo json_encode(array('code' => 400, 'msg' => '缺少用户ID', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $list = $course->getMyCourses($uid);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
}

// POST 请求
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    // 报名
    if ($action == 'enroll') {
        $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
        $cid = isset($input['course_id']) ? (int)$input['course_id'] : 0;
        if (!$uid || !$cid) {
            echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        if ($course->enroll($uid, $cid)) {
            echo json_encode(array('code' => 0, 'msg' => '报名成功', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '报名失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 更新进度
    if ($action == 'progress') {
        $uid = isset($input['user_id']) ? (int)$input['user_id'] : 0;
        $cid = isset($input['course_id']) ? (int)$input['course_id'] : 0;
        $progress = isset($input['progress']) ? (int)$input['progress'] : 0;
        if (!$uid || !$cid) {
            echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        if ($course->updateProgress($uid, $cid, $progress)) {
            echo json_encode(array('code' => 0, 'msg' => '进度已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '更新失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
