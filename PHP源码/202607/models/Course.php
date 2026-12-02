<?php
require_once dirname(__DIR__) . '/config/database.php';

class Course {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 课程列表
    public function getList() {
        $sql = 'SELECT c.*, (SELECT COUNT(*) FROM chapters ch WHERE ch.course_id = c.id) AS chapter_count,
                       (SELECT COUNT(*) FROM enrollments e WHERE e.course_id = c.id) AS student_count
                FROM courses c ORDER BY c.id DESC';
        return $this->conn->query($sql)->fetch_all(MYSQLI_ASSOC);
    }

    // 课程详情（含章节）
    public function getDetail($id) {
        $st = $this->conn->prepare('SELECT * FROM courses WHERE id = ?');
        $st->bind_param('i', $id);
        $st->execute();
        $course = $st->get_result()->fetch_assoc();
        if (!$course) return null;

        $st2 = $this->conn->prepare('SELECT * FROM chapters WHERE course_id = ? ORDER BY order_no ASC');
        $st2->bind_param('i', $id);
        $st2->execute();
        $course['chapters'] = $st2->get_result()->fetch_all(MYSQLI_ASSOC);

        return $course;
    }

    // 报名（幂等）
    public function enroll($userId, $courseId) {
        // 已报名则返回
        $st0 = $this->conn->prepare('SELECT id FROM enrollments WHERE user_id = ? AND course_id = ?');
        $st0->bind_param('ii', $userId, $courseId);
        $st0->execute();
        if ($st0->get_result()->fetch_assoc()) return true;

        $sql = 'INSERT INTO enrollments (user_id, course_id) VALUES (?, ?)';
        $st = $this->conn->prepare($sql);
        $st->bind_param('ii', $userId, $courseId);
        return $st->execute();
    }

    // 我的课程
    public function getMyCourses($userId) {
        $sql = 'SELECT c.*, e.progress, e.completed, e.created_at AS enrolled_at,
                       (SELECT COUNT(*) FROM chapters ch WHERE ch.course_id = c.id) AS chapter_count
                FROM enrollments e
                JOIN courses c ON e.course_id = c.id
                WHERE e.user_id = ? ORDER BY e.created_at DESC';
        $st = $this->conn->prepare($sql);
        $st->bind_param('i', $userId);
        $st->execute();
        return $st->get_result()->fetch_all(MYSQLI_ASSOC);
    }

    // 更新学习进度
    public function updateProgress($userId, $courseId, $progress) {
        // 完成判定
        $st = $this->conn->prepare('SELECT COUNT(*) AS c FROM chapters WHERE course_id = ?');
        $st->bind_param('i', $courseId);
        $st->execute();
        $total = $st->get_result()->fetch_assoc()['c'];

        $completed = ($total > 0 && $progress >= $total) ? 1 : 0;

        $sql = 'UPDATE enrollments SET progress = ?, completed = ? WHERE user_id = ? AND course_id = ?';
        $st2 = $this->conn->prepare($sql);
        $st2->bind_param('iiii', $progress, $completed, $userId, $courseId);
        return $st2->execute();
    }
}
