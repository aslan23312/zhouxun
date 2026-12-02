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
    // 商品列表
    if ($action == '' || $action == 'list') {
        $category = isset($_GET['category']) ? trim($_GET['category']) : '';
        $where = "WHERE status = 'approved'";
        $params = array(); $types = '';
        if ($category != '') { $where .= ' AND category = ?'; $params[] = $category; $types .= 's'; }
        $sql = "SELECT * FROM products {$where} ORDER BY id DESC";
        $st = $conn->prepare($sql);
        if (!empty($params)) $st->bind_param($types, ...$params);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 商品详情
    if ($action == 'detail') {
        $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
        $st = $conn->prepare('SELECT * FROM products WHERE id = ?');
        $st->bind_param('i', $id);
        $st->execute();
        $p = $st->get_result()->fetch_assoc();
        if (!$p) { echo json_encode(array('code' => 404, 'msg' => '商品不存在', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => $p), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 购物车
    if ($action == 'cart') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT c.id AS cart_id, c.quantity, p.* FROM carts c JOIN products p ON c.product_id = p.id WHERE c.user_id = ? ORDER BY c.id DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我的订单
    if ($action == 'orders') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT o.*, p.title AS product_title, p.cover_image FROM orders o JOIN products p ON o.product_id = p.id WHERE o.user_id = ? ORDER BY o.id DESC';
        $st = $conn->prepare($sql);
        $st->bind_param('i', $uid);
        $st->execute();
        $list = $st->get_result()->fetch_all(MYSQLI_ASSOC);
        echo json_encode(array('code' => 0, 'msg' => 'success', 'data' => array('list' => $list)), JSON_UNESCAPED_UNICODE);
        exit;
    }
    // 我发布的商品
    if ($action == 'my') {
        $uid = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
        $sql = 'SELECT * FROM products WHERE user_id = ? ORDER BY id DESC';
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

    // 加入购物车
    if ($action == 'add_cart') {
        $pid = isset($input['product_id']) ? (int)$input['product_id'] : 0;
        $qty = isset($input['quantity']) ? (int)$input['quantity'] : 1;
        if (!$uid || !$pid) { echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        // 已存在则数量+1
        $st0 = $conn->prepare('SELECT id FROM carts WHERE user_id = ? AND product_id = ?');
        $st0->bind_param('ii', $uid, $pid);
        $st0->execute();
        if ($row = $st0->get_result()->fetch_assoc()) {
            $st1 = $conn->prepare('UPDATE carts SET quantity = quantity + ? WHERE id = ?');
            $st1->bind_param('ii', $qty, $row['id']);
            $st1->execute();
        } else {
            $st2 = $conn->prepare('INSERT INTO carts (user_id, product_id, quantity) VALUES (?, ?, ?)');
            $st2->bind_param('iii', $uid, $pid, $qty);
            $st2->execute();
        }
        echo json_encode(array('code' => 0, 'msg' => '已加入购物车', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 删除购物车项
    if ($action == 'del_cart') {
        $cartId = isset($input['cart_id']) ? (int)$input['cart_id'] : 0;
        $st = $conn->prepare('DELETE FROM carts WHERE id = ? AND user_id = ?');
        $st->bind_param('ii', $cartId, $uid);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '已删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 下单（立即购买）
    if ($action == 'order') {
        $pid = isset($input['product_id']) ? (int)$input['product_id'] : 0;
        $qty = isset($input['quantity']) ? (int)$input['quantity'] : 1;
        $receiver = isset($input['receiver']) ? trim($input['receiver']) : '';
        $phone = isset($input['phone']) ? trim($input['phone']) : '';
        $address = isset($input['address']) ? trim($input['address']) : '';

        if (!$uid || !$pid) { echo json_encode(array('code' => 400, 'msg' => '参数不完整', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        if ($receiver == '' || $phone == '' || $address == '') {
            echo json_encode(array('code' => 400, 'msg' => '请填写收货信息', 'data' => null), JSON_UNESCAPED_UNICODE);
            exit;
        }
        $st = $conn->prepare('SELECT * FROM products WHERE id = ?');
        $st->bind_param('i', $pid);
        $st->execute();
        $p = $st->get_result()->fetch_assoc();
        if (!$p) { echo json_encode(array('code' => 404, 'msg' => '商品不存在', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }

        $total = $p['price'] * $qty;
        $sql = 'INSERT INTO orders (user_id, product_id, quantity, total, receiver, phone, address) VALUES (?, ?, ?, ?, ?, ?, ?)';
        $st2 = $conn->prepare($sql);
        $st2->bind_param('iiidsss', $uid, $pid, $qty, $total, $receiver, $phone, $address);
        if ($st2->execute()) {
            echo json_encode(array('code' => 0, 'msg' => '下单成功（模拟支付）', 'data' => array('order_id' => $st2->insert_id)), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 500, 'msg' => '下单失败', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }

    // 发布商品（用户转让/闲置）
    if ($action == 'create') {
        $title = isset($input['title']) ? trim($input['title']) : '';
        if ($title == '') { echo json_encode(array('code' => 400, 'msg' => '商品名称不能为空', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $intro = isset($input['intro']) ? $input['intro'] : '';
        $cover = isset($input['cover_image']) ? $input['cover_image'] : '';
        $price = isset($input['price']) ? (float)$input['price'] : 0;
        $stock = isset($input['stock']) ? (int)$input['stock'] : 1;
        $category = isset($input['category']) ? $input['category'] : 'other';
        $sql = "INSERT INTO products (title, intro, cover_image, price, stock, category, user_id, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending')";
        $st = $conn->prepare($sql);
        $st->bind_param('sssdssi', $title, $intro, $cover, $price, $stock, $category, $uid);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '发布成功，待审核', 'data' => array('product_id' => $st->insert_id)), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 更改商品（仅自己发布）
    if ($action == 'update') {
        $id = isset($input['product_id']) ? (int)$input['product_id'] : 0;
        $chk = $conn->prepare('SELECT user_id FROM products WHERE id = ?');
        $chk->bind_param('i', $id);
        $chk->execute();
        $p = $chk->get_result()->fetch_assoc();
        if (!$p || $p['user_id'] != $uid) { echo json_encode(array('code' => 403, 'msg' => '无权修改', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $sets = array(); $params = array(); $t = '';
        $fields = array('title' => 'title', 'intro' => 'intro', 'cover_image' => 'cover_image', 'price' => 'price', 'stock' => 'stock', 'category' => 'category');
        foreach ($fields as $k => $col) {
            if (isset($input[$k])) { $sets[] = "$col = ?"; $params[] = $input[$k]; $t .= ($k == 'price' || $k == 'stock') ? 'd' : 's'; }
        }
        if (empty($sets)) { echo json_encode(array('code' => 400, 'msg' => '无更新内容', 'data' => null), JSON_UNESCAPED_UNICODE); exit; }
        $params[] = $id; $t .= 'i';
        $sql = 'UPDATE products SET ' . implode(', ', $sets) . ' WHERE id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param($t, ...$params);
        $st->execute();
        echo json_encode(array('code' => 0, 'msg' => '已更新', 'data' => null), JSON_UNESCAPED_UNICODE);
        exit;
    }

    // 删除商品（仅自己发布）
    if ($action == 'delete') {
        $id = isset($input['product_id']) ? (int)$input['product_id'] : 0;
        $sql = 'DELETE FROM products WHERE id = ? AND user_id = ?';
        $st = $conn->prepare($sql);
        $st->bind_param('ii', $id, $uid);
        if ($st->execute() && $st->affected_rows > 0) {
            echo json_encode(array('code' => 0, 'msg' => '已删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        } else {
            echo json_encode(array('code' => 404, 'msg' => '商品不存在或无权删除', 'data' => null), JSON_UNESCAPED_UNICODE);
        }
        exit;
    }
}

echo json_encode(array('code' => 400, 'msg' => '未知操作', 'data' => null), JSON_UNESCAPED_UNICODE);
