<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') exit;
if ($_SERVER['REQUEST_METHOD'] != 'GET') {
    echo json_encode(array('code' => 405, 'msg' => '仅支持GET', 'data' => null), JSON_UNESCAPED_UNICODE);
    exit;
}

require_once dirname(__DIR__) . '/controllers/ArticleController.php';
require_once dirname(__DIR__) . '/models/Interaction.php';

$type     = isset($_GET['type']) ? $_GET['type'] : '';
$page     = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$limit    = isset($_GET['limit']) ? min(50, max(1, (int)$_GET['limit'])) : 10;
$authorId = isset($_GET['author_id']) ? (int)$_GET['author_id'] : 0;
$keyword  = isset($_GET['keyword']) ? $_GET['keyword'] : '';
$offset   = isset($_GET['offset']) ? (int)$_GET['offset'] : 0;
$showAll  = isset($_GET['show_all']) ? (int)$_GET['show_all'] : 0;

$ctrl = new ArticleController();
$res = $ctrl->getList($type, $page, $limit, $authorId, $keyword, $offset, $showAll);

// 附加互动数据
if ($res['code'] == 0 && !empty($res['data']['list'])) {
    $inter = new Interaction();
    foreach ($res['data']['list'] as &$a) {
        $counts = $inter->getCounts($a['id']);
        $a = array_merge($a, $counts);
    }
    unset($a);
}

echo json_encode($res, JSON_UNESCAPED_UNICODE);
