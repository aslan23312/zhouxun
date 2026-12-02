<?php
require_once dirname(__DIR__) . '/config/database.php';

class Article {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 文章列表（keyword搜索标题和内容）
    public function getList($type = '', $page = 1, $limit = 10, $authorId = 0, $keyword = '', $extraOffset = 0, $showAll = 0) {
        $offset = ($page - 1) * $limit + $extraOffset;

        $where = 'WHERE a.deleted_at IS NULL';
        if (!$showAll) {
            $where .= " AND a.status = 'approved'";
        }
        $params = array();
        $t = '';

        if ($type != '') {
            $where .= ' AND a.type = ?';
            $params[] = $type;
            $t .= 's';
        }
        if ($authorId > 0) {
            $where .= ' AND a.author_id = ?';
            $params[] = $authorId;
            $t .= 'i';
        }
        if ($keyword != '') {
            $where .= ' AND (a.title LIKE ? OR a.content LIKE ?)';
            $kw = '%' . $keyword . '%';
            $params[] = $kw;
            $params[] = $kw;
            $t .= 'ss';
        }

        // 查总数
        $sql1 = "SELECT COUNT(*) AS c FROM articles a {$where}";
        $st1 = $this->conn->prepare($sql1);
        if (!empty($params)) $st1->bind_param($t, ...$params);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        // 查列表
        $sql2 = "SELECT a.*, u.username AS author_name FROM articles a
                 LEFT JOIN users u ON a.author_id = u.id
                 {$where} ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
        $st2 = $this->conn->prepare($sql2);
        $params[] = $limit;
        $params[] = $offset;
        $t .= 'ii';
        $st2->bind_param($t, ...$params);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }

    // 文章详情
    public function getById($id) {
        $sql = 'SELECT a.*, u.username AS author_name FROM articles a
                LEFT JOIN users u ON a.author_id = u.id
                WHERE a.id = ? AND a.deleted_at IS NULL';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('i', $id);
        $stmt->execute();
        return $stmt->get_result()->fetch_assoc();
    }

    // 新增（发布后待审核）
    public function create($data) {
        $sql = "INSERT INTO articles (title, content, cover_image, type, author_id, status) VALUES (?, ?, ?, ?, ?, 'pending')";
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('ssssi', $data['title'], $data['content'], $data['cover_image'], $data['type'], $data['author_id']);
        if ($stmt->execute()) return $stmt->insert_id;
        return false;
    }

    // 审核（通过/打回）
    public function audit($id, $status, $reason = '') {
        if ($status == 'approved') {
            $sql = "UPDATE articles SET status = 'approved', reject_reason = NULL WHERE id = ?";
        } else {
            $sql = "UPDATE articles SET status = 'rejected', reject_reason = ? WHERE id = ?";
        }
        $stmt = $this->conn->prepare($sql);
        if ($status == 'approved') {
            $stmt->bind_param('i', $id);
        } else {
            $stmt->bind_param('si', $reason, $id);
        }
        return $stmt->execute();
    }

    // 更新
    public function update($id, $data) {
        $sets = array();
        $params = array();
        $t = '';

        $allowed = array('title', 'content', 'cover_image', 'type');
        foreach ($allowed as $f) {
            if (isset($data[$f])) {
                $sets[] = "{$f} = ?";
                $params[] = $data[$f];
                $t .= 's';
            }
        }

        if (empty($sets)) return false;

        $params[] = $id;
        $t .= 'i';

        // 更新后重新进入待审核状态（整改重发）
        $sql = "UPDATE articles SET " . implode(', ', $sets) . ", status = 'pending', reject_reason = NULL WHERE id = ? AND deleted_at IS NULL";
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param($t, ...$params);
        return $stmt->execute();
    }

    // 软删除
    public function softDelete($id) {
        $sql = 'UPDATE articles SET deleted_at = NOW() WHERE id = ? AND deleted_at IS NULL';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('i', $id);
        return $stmt->execute();
    }

    // 浏览数+1
    public function addView($id) {
        $sql = 'UPDATE articles SET views = views + 1 WHERE id = ?';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('i', $id);
        $stmt->execute();
    }
}
