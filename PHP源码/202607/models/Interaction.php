<?php
require_once dirname(__DIR__) . '/config/database.php';

class Interaction {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 点赞/收藏切换
    public function toggle($table, $articleId, $userId) {
        // 查是否已存在
        $sql1 = "SELECT id FROM {$table} WHERE article_id = ? AND user_id = ?";
        $st1 = $this->conn->prepare($sql1);
        $st1->bind_param('ii', $articleId, $userId);
        $st1->execute();
        $row = $st1->get_result()->fetch_assoc();

        if ($row) {
            $sql2 = "DELETE FROM {$table} WHERE article_id = ? AND user_id = ?";
            $st2 = $this->conn->prepare($sql2);
            $st2->bind_param('ii', $articleId, $userId);
            $st2->execute();
            $act = 'removed';
        } else {
            $sql2 = "INSERT INTO {$table} (article_id, user_id) VALUES (?, ?)";
            $st2 = $this->conn->prepare($sql2);
            $st2->bind_param('ii', $articleId, $userId);
            $st2->execute();
            $act = 'added';
        }

        // 查最新计数
        $sql3 = "SELECT COUNT(*) AS c FROM {$table} WHERE article_id = ?";
        $st3 = $this->conn->prepare($sql3);
        $st3->bind_param('i', $articleId);
        $st3->execute();
        $cnt = (int)$st3->get_result()->fetch_assoc()['c'];

        return array('action' => $act, 'count' => $cnt);
    }

    // 统计文章互动数
    public function getCounts($articleId) {
        $data = array('like_count' => 0, 'favorite_count' => 0, 'comment_count' => 0);

        $tables = array('likes', 'favorites', 'comments');
        $keys = array('like_count', 'favorite_count', 'comment_count');

        foreach ($tables as $i => $tbl) {
            $sql = "SELECT COUNT(*) AS c FROM {$tbl} WHERE article_id = ?";
            $st = $this->conn->prepare($sql);
            $st->bind_param('i', $articleId);
            $st->execute();
            $data[$keys[$i]] = (int)$st->get_result()->fetch_assoc()['c'];
        }

        return $data;
    }

    // 获取用户对某篇文章的互动状态
    public function getUserStatus($articleId, $userId) {
        $result = array('is_liked' => false, 'is_favorited' => false);

        $pairs = array('likes' => 'is_liked', 'favorites' => 'is_favorited');
        foreach ($pairs as $tbl => $key) {
            $sql = "SELECT COUNT(*) AS c FROM {$tbl} WHERE article_id = ? AND user_id = ?";
            $st = $this->conn->prepare($sql);
            $st->bind_param('ii', $articleId, $userId);
            $st->execute();
            $result[$key] = $st->get_result()->fetch_assoc()['c'] > 0;
        }

        return $result;
    }

    // 用户收藏列表
    public function getUserFavorites($userId, $page = 1, $limit = 10) {
        $offset = ($page - 1) * $limit;

        $st1 = $this->conn->prepare('SELECT COUNT(*) AS c FROM favorites WHERE user_id = ?');
        $st1->bind_param('i', $userId);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        $sql = 'SELECT a.*, u.username AS author_name, f.created_at AS fav_time
                FROM favorites f
                JOIN articles a ON f.article_id = a.id
                LEFT JOIN users u ON a.author_id = u.id
                WHERE f.user_id = ? AND a.deleted_at IS NULL
                ORDER BY f.created_at DESC LIMIT ? OFFSET ?';
        $st2 = $this->conn->prepare($sql);
        $st2->bind_param('iii', $userId, $limit, $offset);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }
}
