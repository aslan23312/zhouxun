<?php
require_once dirname(__DIR__) . '/config/database.php';

class User {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 用户名查用户
    public function findByUsername($username) {
        $sql = 'SELECT * FROM users WHERE username = ?';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('s', $username);
        $stmt->execute();
        return $stmt->get_result()->fetch_assoc();
    }

    // ID查用户
    public function findById($id) {
        $sql = 'SELECT * FROM users WHERE id = ?';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('i', $id);
        $stmt->execute();
        return $stmt->get_result()->fetch_assoc();
    }

    // 注册
    public function create($data) {
        $hash = password_hash($data['password'], PASSWORD_DEFAULT);

        $sql = 'INSERT INTO users (username, password, gender, email, phone, address, birthdate) VALUES (?, ?, ?, ?, ?, ?, ?)';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('sssssss',
            $data['username'], $hash, $data['gender'],
            $data['email'], $data['phone'], $data['address'], $data['birthdate']
        );

        if ($stmt->execute()) {
            return $stmt->insert_id;
        }
        return false;
    }

    // 所有用户列表（支持关键词搜索）
    public function getAll($page = 1, $limit = 20, $keyword = '') {
        $offset = ($page - 1) * $limit;

        $where = '';
        $params = array();
        $t = '';

        if ($keyword != '') {
            $where = 'WHERE username LIKE ? OR email LIKE ? OR phone LIKE ? OR address LIKE ?';
            $kw = '%' . $keyword . '%';
            $params[] = $kw;
            $params[] = $kw;
            $params[] = $kw;
            $params[] = $kw;
            $t .= 'ssss';
        }

        // 查总数
        $sql1 = "SELECT COUNT(*) AS c FROM users {$where}";
        $st1 = $this->conn->prepare($sql1);
        if (!empty($params)) $st1->bind_param($t, ...$params);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        // 查列表
        $sql2 = "SELECT id, username, gender, email, phone, address, birthdate, created_at FROM users {$where} ORDER BY id DESC LIMIT ? OFFSET ?";
        $st2 = $this->conn->prepare($sql2);
        $params[] = $limit;
        $params[] = $offset;
        $t .= 'ii';
        $st2->bind_param($t, ...$params);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }

    // 登录验证
    public function login($username, $password) {
        $user = $this->findByUsername($username);
        if (!$user) return null;

        if (password_verify($password, $user['password'])) {
            unset($user['password']);
            return $user;
        }
        return null;
    }
}
