<?php
require_once dirname(__DIR__) . '/config/database.php';

class Message {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 发送私信
    public function send($senderId, $receiverId, $content) {
        $sql = 'INSERT INTO messages (sender_id, receiver_id, content) VALUES (?, ?, ?)';
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('iis', $senderId, $receiverId, $content);
        return $stmt->execute() ? $stmt->insert_id : false;
    }

    // 会话列表（当前用户的所有对话伙伴及最新消息）
    public function getConversations($userId) {
        $sql = "SELECT
                    CASE WHEN m2.sender_id = ? THEN m2.receiver_id ELSE m2.sender_id END AS partner_id,
                    u.username AS partner_name,
                    m2.content AS last_msg,
                    m2.created_at AS last_time,
                    m2.sender_id AS last_sender_id,
                    m2.is_read AS last_is_read,
                    SUM(CASE WHEN m3.sender_id != ? AND m3.receiver_id = ? AND m3.is_read = 0 THEN 1 ELSE 0 END) AS unread
                FROM messages m2
                LEFT JOIN users u ON u.id = CASE WHEN m2.sender_id = ? THEN m2.receiver_id ELSE m2.sender_id END
                LEFT JOIN messages m3 ON
                    ((m3.sender_id = ? AND m3.receiver_id = CASE WHEN m2.sender_id = ? THEN m2.receiver_id ELSE m2.sender_id END)
                     OR (m3.receiver_id = ? AND m3.sender_id = CASE WHEN m2.sender_id = ? THEN m2.receiver_id ELSE m2.sender_id END))
                WHERE (m2.sender_id = ? OR m2.receiver_id = ?)
                  AND m2.id = (
                      SELECT MAX(m.id) FROM messages m
                      WHERE (m.sender_id = m2.sender_id AND m.receiver_id = m2.receiver_id)
                         OR (m.sender_id = m2.receiver_id AND m.receiver_id = m2.sender_id)
                  )
                GROUP BY partner_id, u.username, m2.content, m2.created_at, m2.sender_id, m2.is_read
                ORDER BY m2.created_at DESC";
        $stmt = $this->conn->prepare($sql);
        $stmt->bind_param('iiiiiiiiii', $userId,
            $userId, $userId, $userId,
            $userId, $userId, $userId, $userId,
            $userId, $userId);
        $stmt->execute();
        return $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
    }

    // 对话列表（两人之间的消息）
    public function getConversation($userA, $userB, $page = 1, $limit = 30) {
        $offset = ($page - 1) * $limit;

        $sql1 = 'SELECT COUNT(*) AS c FROM messages
                 WHERE (sender_id = ? AND receiver_id = ?)
                    OR (sender_id = ? AND receiver_id = ?)';
        $st1 = $this->conn->prepare($sql1);
        $st1->bind_param('iiii', $userA, $userB, $userB, $userA);
        $st1->execute();
        $total = $st1->get_result()->fetch_assoc()['c'];

        $sql2 = 'SELECT m.*, u.username AS sender_name FROM messages m
                 LEFT JOIN users u ON m.sender_id = u.id
                 WHERE (m.sender_id = ? AND m.receiver_id = ?)
                    OR (m.sender_id = ? AND m.receiver_id = ?)
                 ORDER BY m.created_at ASC LIMIT ? OFFSET ?';
        $st2 = $this->conn->prepare($sql2);
        $st2->bind_param('iiiiii', $userA, $userB, $userB, $userA, $limit, $offset);
        $st2->execute();
        $list = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        // 标记对方发来的消息为已读
        $sql3 = 'UPDATE messages SET is_read = 1 WHERE sender_id = ? AND receiver_id = ? AND is_read = 0';
        $st3 = $this->conn->prepare($sql3);
        $st3->bind_param('ii', $userB, $userA);
        $st3->execute();

        return array('list' => $list, 'total' => (int)$total, 'page' => (int)$page, 'limit' => (int)$limit);
    }
}
