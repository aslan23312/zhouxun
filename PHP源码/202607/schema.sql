-- ============================================
-- 船舶知识学习平台 数据库建表语句
-- 数据库名：users  字符集：utf8mb4
-- 在 Navicat 中新建查询，粘贴执行即可
-- ============================================

CREATE DATABASE IF NOT EXISTS `users` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `users`;

-- ============================================
-- 先删子表（有外键约束），再删父表
-- ============================================
DROP TABLE IF EXISTS `articles`;
DROP TABLE IF EXISTS `users`;

-- ============================================
-- 1. 用户表
-- ============================================
CREATE TABLE `users` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT '密码（password_hash加密）',
    `gender` ENUM('male', 'female', 'other') DEFAULT 'other' COMMENT '性别',
    `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `address` VARCHAR(255) DEFAULT NULL COMMENT '地址',
    `birthdate` DATE DEFAULT NULL COMMENT '出生日期',
    `points` INT DEFAULT 0 COMMENT '积分',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- ============================================
-- 2. 文章表
-- ============================================
DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '文章ID',
    `title` VARCHAR(200) NOT NULL COMMENT '文章标题',
    `content` TEXT NOT NULL COMMENT '文章内容',
    `cover_image` VARCHAR(255) DEFAULT NULL COMMENT '封面图片URL',
    `type` ENUM('news', 'knowledge', 'info') DEFAULT 'news' COMMENT '文章类型',
    `author_id` INT DEFAULT NULL COMMENT '作者ID',
    `views` INT DEFAULT 0 COMMENT '浏览次数',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    `deleted_at` DATETIME DEFAULT NULL COMMENT '软删除时间',
    FOREIGN KEY (`author_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文章表';

-- ============================================
-- 3. 评论表
-- ============================================
DROP TABLE IF EXISTS `comments`;
CREATE TABLE `comments` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `article_id` INT NOT NULL COMMENT '文章ID',
    `user_id` INT NOT NULL COMMENT '评论者ID',
    `content` TEXT NOT NULL COMMENT '评论内容',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`article_id`) REFERENCES `articles`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论表';

-- ============================================
-- 4. 点赞表
-- ============================================
DROP TABLE IF EXISTS `likes`;
CREATE TABLE `likes` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `article_id` INT NOT NULL,
    `user_id` INT NOT NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_article_user` (`article_id`, `user_id`),
    FOREIGN KEY (`article_id`) REFERENCES `articles`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='点赞表';

-- ============================================
-- 5. 收藏表
-- ============================================
DROP TABLE IF EXISTS `favorites`;
CREATE TABLE `favorites` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `article_id` INT NOT NULL,
    `user_id` INT NOT NULL,
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_article_user` (`article_id`, `user_id`),
    FOREIGN KEY (`article_id`) REFERENCES `articles`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='收藏表';

-- ============================================
-- 6. 示例数据（密码均为 123456）
-- ============================================
INSERT INTO `users` (`username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'male', 'admin@ship.com', '13800000001', '上海市浦东新区', '1990-01-01'),
('张三', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'male', 'zhangsan@ship.com', '13800000002', '北京市朝阳区', '1992-05-15'),
('李四', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'female', 'lisi@ship.com', '13800000003', '广州市天河区', '1993-08-20'),
('王五', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'male', 'wangwu@ship.com', '13800000004', '深圳市南山区', '1991-12-10');

INSERT INTO `articles` (`title`, `content`, `cover_image`, `type`, `author_id`, `views`) VALUES
('我国首艘国产大型邮轮正式交付', '我国首艘国产大型邮轮于近日在上海正式交付使用，标志着我国成为全球第五个具备大型邮轮建造能力的国家。该邮轮总吨位13.55万吨，长323.6米，拥有2125间客房。', 'https://picsum.photos/seed/ship1/800/400', 'news', 1, 1280),
('全球航运业加速绿色转型', '随着IMO碳排放新规实施，全球航运业正加速向绿色低碳方向转型。氨燃料因零碳排放特性，被视为未来船舶动力的重要选择。', 'https://picsum.photos/seed/ship2/800/400', 'news', 1, 956),
('2025年国际造船市场回顾与展望', '2025年全球新造船市场继续保持活跃，中日韩三国造船企业手持订单量均创近年新高。LNG运输船和集装箱船仍是主力船型。', 'https://picsum.photos/seed/ship3/800/400', 'news', 2, 2105),

('船舶稳性基础知识：GM值与船舶安全', '船舶稳性是船舶安全航行的基本保障。初稳性高度（GM值）是衡量船舶稳性的重要指标。本文详细介绍GM值概念、计算方法及对船舶安全的影响。', 'https://picsum.photos/seed/know1/800/400', 'knowledge', 1, 856),
('船舶柴油机维护保养要点', '船舶柴油机是船舶的心脏，正确的维护保养对延长柴油机寿命至关重要。本文整理了日常检查、定期保养和常见故障排除等实用知识。', 'https://picsum.photos/seed/know2/800/400', 'knowledge', 2, 632),
('IMO新规解读：船舶能效指数(EEXI)', 'IMO推行的EEXI新规对所有营运船舶提出了更高能效要求。本文解读EEXI计算方法、合规要求及应对策略。', 'https://picsum.photos/seed/know3/800/400', 'knowledge', 3, 478),
('船舶导航雷达操作指南', '船舶导航雷达是能见度不良时的重要助航设备。了解雷达基本原理、操作方法和常见问题，对船舶安全航行有重要意义。', 'https://picsum.photos/seed/know4/800/400', 'knowledge', 1, 723),

('2025中国国际海事会展即将在上海举办', '被誉为国际海事业发展趋势风向标的中国国际海事会展将于12月在上海举办，预计吸引超过2000家企业参展。', 'https://picsum.photos/seed/info1/800/400', 'info', 2, 345),
('某大型船厂发布新一代智能船舶解决方案', '国内某大型造船企业发布新一代智能船舶解决方案，融合AI、大数据、物联网等前沿技术，实现船舶运营智能化管理。', 'https://picsum.photos/seed/info2/800/400', 'info', 3, 267),
('全球首艘氨燃料集装箱船订单落地', '全球首艘氨燃料动力集装箱船建造合同正式签署，预计2026年交付。此举被视为航运业迈向零碳排放的重要里程碑。', 'https://picsum.photos/seed/info3/800/400', 'info', 1, 189);

-- ============================================
-- 7. 示例互动数据
-- ============================================

-- 点赞（多用户对不同文章的点赞）
INSERT INTO `likes` (`article_id`, `user_id`) VALUES
(1, 2), (1, 3), (1, 4), (2, 1), (2, 3),
(3, 1), (3, 2), (3, 4), (4, 2), (4, 3),
(5, 1), (5, 4), (6, 1), (6, 2), (6, 3),
(7, 3), (7, 4), (8, 1), (8, 2), (9, 1),
(9, 3), (9, 4), (10, 1), (10, 2), (10, 3);

-- 收藏
INSERT INTO `favorites` (`article_id`, `user_id`) VALUES
(1, 2), (1, 3), (3, 1), (3, 4), (4, 2),
(5, 1), (6, 3), (8, 1), (8, 2), (10, 1),
(10, 4);

-- ============================================
-- 7. 私信表
-- ============================================
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `sender_id` INT NOT NULL COMMENT '发送者ID',
    `receiver_id` INT NOT NULL COMMENT '接收者ID',
    `content` TEXT NOT NULL COMMENT '消息内容',
    `is_read` TINYINT(1) DEFAULT 0 COMMENT '是否已读',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`sender_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`receiver_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='私信表';

-- ============================================
-- 7. 私信表
-- ============================================
DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `sender_id` INT NOT NULL COMMENT '发送者ID',
    `receiver_id` INT NOT NULL COMMENT '接收者ID',
    `content` TEXT NOT NULL COMMENT '消息内容',
    `is_read` TINYINT(1) DEFAULT 0 COMMENT '是否已读',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`sender_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`receiver_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='私信表';

-- ============================================
-- 8. 签到表
-- ============================================
DROP TABLE IF EXISTS `sign_ins`;
CREATE TABLE `sign_ins` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL COMMENT '用户ID',
    `sign_date` DATE NOT NULL COMMENT '签到日期',
    `points` INT DEFAULT 0 COMMENT '本次获得积分',
    `is_lucky` TINYINT(1) DEFAULT 0 COMMENT '是否彩蛋',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_user_date` (`user_id`, `sign_date`),
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='签到表';

-- ============================================
-- 9. 意见反馈表
-- ============================================
DROP TABLE IF EXISTS `feedback`;
CREATE TABLE `feedback` (
    `id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL COMMENT '用户ID',
    `content` TEXT NOT NULL COMMENT '反馈内容',
    `type` VARCHAR(20) DEFAULT 'suggestion' COMMENT '类型',
    `status` TINYINT(1) DEFAULT 0 COMMENT '0待处理 1已回复',
    `reply` TEXT DEFAULT NULL COMMENT '客服回复',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='意见反馈表';

-- ============================================
-- 10. 示例互动数据
-- ============================================

-- 评论
INSERT INTO `comments` (`article_id`, `user_id`, `content`) VALUES
(1, 2, '太振奋人心了！我国造船业越来越强大了！'),
(1, 3, '期待能亲自登上这艘邮轮体验一下'),
(1, 4, '详细介绍了技术参数，学习了'),
(2, 1, '绿色航运是未来的大趋势，好文！'),
(2, 3, '氨燃料的安全性还需要进一步验证吧'),
(3, 1, '数据很详实，对今年市场有了更清晰的了解'),
(3, 2, 'LNG船确实是今年的热点'),
(4, 2, 'GM值的讲解很清楚，新手也能看懂'),
(4, 3, '希望能再出一篇关于稳性曲线图的讲解'),
(5, 1, '实用的保养指南，收藏了！'),
(6, 1, 'EEXI合规成本确实是个挑战'),
(6, 2, '我们船厂最近就在做EEXI改造项目'),
(8, 1, '期待会展，每年都会去'),
(10, 3, '零碳排放是航运业的终极目标，加油！');
