<?php
require_once dirname(__DIR__) . '/config/database.php';

class Comment {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 获取某篇文章的评论（仅已通过审核的）
    public function getByArticle($articleId, $page = 1, $limit = 20) {
        $offset = ($page - 1) * $limit;

        $st1 = $this->conn->prepare("SELECT COUNT(*) AS c FROM comments WHERE article_id = ? AND status = 'approved'");
        $st1->bind_param('i', $articleId);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        $sql = "SELECT c.*, u.username FROM comments c
                LEFT JOIN users u ON c.user_id = u.id
                WHERE c.article_id = ? AND c.status = 'approved' ORDER BY c.created_at DESC LIMIT ? OFFSET ?";
        $st2 = $this->conn->prepare($sql);
        $st2->bind_param('iii', $articleId, $limit, $offset);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }

    // 新增评论（发布后待审核）
    public function create($articleId, $userId, $content) {
        $sql = "INSERT INTO comments (article_id, user_id, content, status) VALUES (?, ?, ?, 'pending')";
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('iis', $articleId, $userId, $content);
        return $stmt->execute() ? $stmt->insert_id : false;
    }

    // 删除评论（仅本人可删）
    public function delete($commentId, $userId) {
        $sql = 'DELETE FROM comments WHERE id = ? AND user_id = ?';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('ii', $commentId, $userId);
        $stmt->execute();
        return $stmt->affected_rows > 0;
    }

    // 获取某用户的所有评论
    public function getByUser($userId, $page = 1, $limit = 20) {
        $offset = ($page - 1) * $limit;

        $st1 = $this->conn->prepare('SELECT COUNT(*) AS c FROM comments WHERE user_id = ?');
        $st1->bind_param('i', $userId);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        $sql = 'SELECT c.*, u.username, a.title AS article_title, a.id AS article_id
                FROM comments c
                LEFT JOIN users u ON c.user_id = u.id
                LEFT JOIN articles a ON c.article_id = a.id
                WHERE c.user_id = ?
                ORDER BY c.created_at DESC LIMIT ? OFFSET ?';
        $st2 = $this->conn->prepare($sql);
        $st2->bind_param('iii', $userId, $limit, $offset);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }
}
