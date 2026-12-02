<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;

require_once dirname(__DIR__) . '/controllers/ArticleController.php';
require_once dirname(__DIR__) . '/models/Interaction.php';

$ctrl = new ArticleController();

// GET：文章详情
if ($_SERVER['REQUEST_METHOD'] == 'GET') {
    $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
    $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

    $res = $ctrl->getDetail($id);

    if ($res['code'] == 0 && $res['data']) {
        $inter = new Interaction();
        $counts = $inter->getCounts($id);
        $res['data'] = array_merge($res['data'], $counts);

        if ($uid > 0) {
            $status = $inter->getUserStatus($id, $uid);
            $res['data'] = array_merge($res['data'], $status);
        }
    }

    echo json_encode($res, JSON_UNESCAPED_UNICODE);
    exit;
}

// POST：增删改
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $action = isset($_GET['action']) ? $_GET['action'] : 'create';
    $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;

    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) $input = $_POST;

    if ($action == 'update') {
        $res = $ctrl->update($id, $input);
    } elseif ($action == 'delete') {
        $res = $ctrl->delete($id);
    } else {
        $authorId = isset($input['author_id']) ? (int)$input['author_id'] : 0;
        $res = $ctrl->create($input, $authorId);
    }

    echo json_encode($res, JSON_UNESCAPED_UNICODE);
    exit;
}
