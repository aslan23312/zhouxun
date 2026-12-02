<?php
require_once dirname(__DIR__) . '/config/database.php';

class Feedback {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 提交反馈
    public function create($userId, $content, $type = 'suggestion') {
        $sql = 'INSERT INTO feedback (user_id, content, type) VALUES (?, ?, ?)';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('iss', $userId, $content, $type);
        return $stmt->execute() ? $stmt->insert_id : false;
    }

    // 我的反馈列表（含回复）
    public function getByUser($userId, $page = 1, $limit = 20) {
        $offset = ($page - 1) * $limit;

        $st1 = $this->conn->prepare('SELECT COUNT(*) AS c FROM feedback WHERE user_id = ?');
        $st1->bind_param('i', $userId);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        $sql = 'SELECT * FROM feedback WHERE user_id = ? ORDER BY created_at DESC LIMIT ? OFFSET ?';
        $st2 = $this->conn->prepare($sql);
        $st2->bind_param('iii', $userId, $limit, $offset);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }
}
