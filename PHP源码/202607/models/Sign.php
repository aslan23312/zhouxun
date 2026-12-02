<?php
require_once dirname(__DIR__) . '/config/database.php';

class Sign {

    private $conn;

    public function __construct() {
        $this->conn = getDB();
    }

    // 获取用户签到信息（今日状态、连续天数、总积分、本月签到记录）
    public function getStatus($userId) {
        $today = date('Y-m-d');

        // 今日是否已签到
        $st1 = $this->conn->prepare('SELECT * FROM sign_ins WHERE user_id = ? AND sign_date = ?');
        $st1->bind_param('is', $userId, $today);
        $st1->execute();
        $todaySign = $st1->get_result()->fetch_assoc();

        // 连续签到天数
        $continuous = $this->calcContinuous($userId);

        // 总积分
        $st2 = $this->conn->prepare('SELECT COALESCE(points, 0) AS p FROM users WHERE id = ?');
        $st2->bind_param('i', $userId);
        $st2->execute();
        $points = $st2->get_result()->fetch_assoc()['p'];

        // 本月签到日期列表（用于前端日历展示）
        $monthStart = date('Y-m-01');
        $st3 = $this->conn->prepare('SELECT sign_date, points, is_lucky FROM sign_ins WHERE user_id = ? AND sign_date >= ? ORDER BY sign_date ASC');
        $st3->bind_param('is', $userId, $monthStart);
        $st3->execute();
        $monthList = $st3->get_result()->fetch_all(MYSQLI_ASSOC);

        return array(
            'signed_today'  => (bool)$todaySign,
            'continuous'    => $continuous,
            'points'        => (int)$points,
            'month_list'    => $monthList
        );
    }

    // 执行签到
    public function sign($userId) {
        $today = date('Y-m-d');

        // 防止重复签到
        $st0 = $this->conn->prepare('SELECT id FROM sign_ins WHERE user_id = ? AND sign_date = ?');
        $st0->bind_param('is', $userId, $today);
        $st0->execute();
        if ($st0->get_result()->fetch_assoc()) {
            return array('code' => 409, 'msg' => '今天已签到', 'data' => null);
        }

        $continuous = $this->calcContinuous($userId); // 昨日连续天数
        $newContinuous = $continuous + 1;

        // 积分计算：基础10分 + 连续阶梯奖励
        $points = 10;
        $isLucky = false;
        if ($newContinuous > 0 && $newContinuous % 7 == 0) {
            $points += 20; // 连续7天奖励
        }
        if ($newContinuous > 0 && $newContinuous % 30 == 0) {
            $points += 50; // 连续30天奖励
        }

        // 随机彩蛋：20% 概率额外 +5~15 分
        if (mt_rand(1, 100) <= 20) {
            $points += mt_rand(5, 15);
            $isLucky = true;
        }

        // 写入签到记录
        $st1 = $this->conn->prepare('INSERT INTO sign_ins (user_id, sign_date, points, is_lucky) VALUES (?, ?, ?, ?)');
        $luckyInt = $isLucky ? 1 : 0;
        $st1->bind_param('isii', $userId, $today, $points, $luckyInt);
        if (!$st1->execute()) {
            return array('code' => 500, 'msg' => '签到失败', 'data' => null);
        }

        // 更新用户总积分
        $st2 = $this->conn->prepare('UPDATE users SET points = COALESCE(points, 0) + ? WHERE id = ?');
        $st2->bind_param('ii', $points, $userId);
        $st2->execute();

        return array(
            'code' => 0,
            'msg' => '签到成功',
            'data' => array(
                'points'        => $points,
                'continuous'    => $newContinuous,
                'is_lucky'      => $isLucky
            )
        );
    }

    // 计算连续签到天数（截至昨天）
    private function calcContinuous($userId) {
        $continuous = 0;
        $day = new DateTime();
        $day->modify('-1 day'); // 从昨天开始往前推

        while (true) {
            $d = $day->format('Y-m-d');
            $st = $this->conn->prepare('SELECT id FROM sign_ins WHERE user_id = ? AND sign_date = ?');
            $st->bind_param('is', $userId, $d);
            $st->execute();
            if (!$st->get_result()->fetch_assoc()) break;
            $continuous++;
            $day->modify('-1 day');
            if ($continuous > 365) break; // 安全上限
        }
        return $continuous;
    }
}
