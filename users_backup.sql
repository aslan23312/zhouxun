-- ============================================
-- 船舶知识学习平台 数据库备份
-- 数据库：users
-- 导出时间：2026-08-24 23:42:23
-- ============================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `applications`;
CREATE TABLE `applications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `job_id` int(11) NOT NULL,
  `resume_id` int(11) NOT NULL,
  `status` varchar(20) DEFAULT 'pending' COMMENT 'pending/viewed/interview',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `job_id` (`job_id`),
  CONSTRAINT `applications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `applications_ibfk_2` FOREIGN KEY (`job_id`) REFERENCES `jobs` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='投递表';

DROP TABLE IF EXISTS `articles`;
CREATE TABLE `articles` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '文章ID',
  `title` varchar(200) NOT NULL COMMENT '文章标题',
  `content` text NOT NULL COMMENT '文章内容',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面图片URL',
  `type` enum('news','knowledge','info') DEFAULT 'news' COMMENT '文章类型',
  `author_id` int(11) DEFAULT NULL COMMENT '作者ID',
  `views` int(11) DEFAULT 0 COMMENT '浏览次数',
  `created_at` datetime DEFAULT current_timestamp() COMMENT '创建时间',
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp() COMMENT '更新时间',
  `deleted_at` datetime DEFAULT NULL COMMENT '软删除时间',
  `status` varchar(20) DEFAULT 'approved' COMMENT '审核状态',
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`),
  KEY `author_id` (`author_id`),
  CONSTRAINT `articles_ibfk_1` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=38 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文章表';

INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('1', '我国首艘国产大型邮轮正式交付', '我国首艘国产大型邮轮于近日在上海正式交付使用，标志着我国成为全球第五个具备大型邮轮建造能力的国家。该邮轮总吨位13.55万吨，长323.6米，拥有2125间客房。', 'https://picsum.photos/seed/ship1/800/400', 'news', '1', '1298', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('2', '全球航运业加速绿色转型', '随着IMO碳排放新规实施，全球航运业正加速向绿色低碳方向转型。氨燃料因零碳排放特性，被视为未来船舶动力的重要选择。', 'https://picsum.photos/seed/ship2/800/400', 'news', '1', '965', '2026-07-26 16:20:54', '2026-08-25 05:21:47', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('3', '2025年国际造船市场回顾与展望', '2025年全球新造船市场继续保持活跃，中日韩三国造船企业手持订单量均创近年新高。LNG运输船和集装箱船仍是主力船型。', 'https://picsum.photos/seed/ship3/800/400', 'news', '2', '2107', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('4', '船舶稳性基础知识：GM值与船舶安全', '船舶稳性是船舶安全航行的基本保障。初稳性高度（GM值）是衡量船舶稳性的重要指标。本文详细介绍GM值概念、计算方法及对船舶安全的影响。', 'https://picsum.photos/seed/ship4/800/400', 'knowledge', '1', '857', '2026-07-26 16:20:54', '2026-08-25 04:27:50', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('5', '船舶柴油机维护保养要点', '船舶柴油机是船舶的心脏，正确的维护保养对延长柴油机寿命至关重要。本文整理了日常检查、定期保养和常见故障排除等实用知识。', 'https://picsum.photos/seed/ship5/800/400', 'knowledge', '2', '633', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('6', 'IMO新规解读：船舶能效指数(EEXI)', 'IMO推行的EEXI新规对所有营运船舶提出了更高能效要求。本文解读EEXI计算方法、合规要求及应对策略。', 'https://picsum.photos/seed/ship6/800/400', 'knowledge', '3', '481', '2026-07-26 16:20:54', '2026-08-25 05:32:54', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('7', '船舶导航雷达操作指南', '船舶导航雷达是能见度不良时的重要助航设备。了解雷达基本原理、操作方法和常见问题，对船舶安全航行有重要意义。', 'https://picsum.photos/seed/ship7/800/400', 'knowledge', '1', '724', '2026-07-26 16:20:54', '2026-08-25 05:32:49', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('8', '2025中国国际海事会展即将在上海举办', '被誉为国际海事业发展趋势风向标的中国国际海事会展将于12月在上海举办，预计吸引超过2000家企业参展。', 'https://picsum.photos/seed/ship8/800/400', 'info', '2', '345', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('9', '某大型船厂发布新一代智能船舶解决方案', '国内某大型造船企业发布新一代智能船舶解决方案，融合AI、大数据、物联网等前沿技术，实现船舶运营智能化管理。', 'https://picsum.photos/seed/ship9/800/400', 'info', '3', '267', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('10', '全球首艘氨燃料集装箱船订单落地', '全球首艘氨燃料动力集装箱船建造合同正式签署，预计2026年交付。此举被视为航运业迈向零碳排放的重要里程碑。', 'https://picsum.photos/seed/ship10/800/400', 'info', '1', '189', '2026-07-26 16:20:54', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('11', '全球最大24000TEU集装箱船交付', '全球最大24000标准箱超大型集装箱船近日在沪东中华造船厂交付，标志着我国在集装箱船建造领域达到世界领先水平。该船总长399.9米，型宽61.3米，采用多项节能环保技术。', 'https://picsum.photos/seed/ship11/800/400', 'info', '1', '856', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('12', '新一代豪华邮轮\"绿洲号\"首航', '新一代豪华邮轮\"绿洲号\"完成首航，船上配备水上乐园、攀岩墙、剧院等设施，可搭载6800名乘客。绿色动力系统使碳排放降低40%。', 'https://picsum.photos/seed/ship12/800/400', 'info', '2', '623', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('13', '超大型油轮(VLCC)市场分析', '超大型油轮VLCC运价持续走高，全球油轮运力供需偏紧。中国船企承接的VLCC订单量创近十年新高。', 'https://picsum.photos/seed/ship13/800/400', 'info', '1', '445', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('14', 'LNG运输船：造船皇冠上的明珠', 'LNG船被誉为造船业皇冠上的明珠，其货舱需在零下163度环境下储存液化天然气。中国已具备自主设计建造大型LNG船的能力。', 'https://picsum.photos/seed/ship14/800/400', 'info', '3', '712', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('15', '好望角型散货船运力分析', '好望角型散货船是铁矿石和煤炭运输的主力船型，载重吨位通常在15万吨以上。近期市场需求强劲推动新船订单增长。', 'https://picsum.photos/seed/ship15/800/400', 'info', '2', '335', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('16', '中国海军新型驱逐舰下水', '中国海军新型万吨级驱逐舰顺利下水，配备相控阵雷达和垂直发射系统，具有强大的防空、反舰和反潜作战能力。', 'https://picsum.photos/seed/ship16/800/400', 'info', '1', '1890', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('17', '海上风电安装船发展前景', '随着全球海上风电产业快速发展，海上风电安装船及运维船需求激增。这类高技术工程船正在成为船厂新的增长点。', 'https://picsum.photos/seed/ship17/800/400', 'info', '3', '381', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('18', '远洋渔船现代化改造趋势', '我国远洋渔船正加速现代化改造，新型渔船配备先进渔探设备、冷藏加工设施，作业效率和安全性能大幅提升。', 'https://picsum.photos/seed/ship18/800/400', 'info', '2', '257', '2026-07-28 00:05:29', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('19', '现代军舰动力系统发展趋势', '随着海军装备现代化进程加快，军舰动力系统正朝着燃气轮机联合动力、全电推进方向发展。本文介绍现代军舰动力的主流技术路线及发展趋势。', 'https://picsum.photos/seed/ship19/800/400', 'info', '1', '0', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('20', '军舰隐身设计与建造技术', '军舰隐身性能是衡量现代战舰先进性的重要指标。本文解析雷达隐身、红外隐身、声隐身等关键技术及其在军舰设计建造中的应用。', 'https://picsum.photos/seed/ship20/800/400', 'info', '1', '0', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('21', '海洋工程船舶种类与用途', '海洋工程船舶包括起重船、铺管船、风电安装船、挖泥船等多种类型，是海洋资源开发的重要装备。本文梳理各类工程船的特点与应用场景。', 'https://picsum.photos/seed/ship21/800/400', 'info', '2', '0', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('22', '大型工程船市场需求分析', '随着海上风电、海洋油气开发加速，大型工程船市场需求持续增长。本文分析全球工程船市场供需格局及未来趋势。', 'https://picsum.photos/seed/ship22/800/400', 'info', '2', '1', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('23', '油轮安全运营管理要点', '油轮运输危险货物，安全管理至关重要。本文介绍油轮装卸作业、防火防爆、防污染等安全运营管理要点。', 'https://picsum.photos/seed/ship23/800/400', 'knowledge', '1', '5', '2026-08-16 22:47:57', '2026-08-25 05:32:45', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('24', '散货船配载与稳性计算', '散货船配载直接影响船舶稳性与安全。本文讲解散货船配载基本原则、稳性计算方法及常见问题。', 'https://picsum.photos/seed/ship24/800/400', 'knowledge', '2', '1', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('25', '渔船捕捞设备与作业方式', '现代渔船配备拖网、围网、延绳钓等多种捕捞设备。本文介绍主要渔船作业方式及配套装备。', 'https://picsum.photos/seed/ship25/800/400', 'knowledge', '3', '0', '2026-08-16 22:47:57', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('26', '全球首艘氨燃料动力散货船下水', '全球首艘以氨为燃料的散货船近日顺利下水，标志着零碳航运迈出关键一步。该船采用氨燃料发动机，实现近乎零碳排放。', 'https://picsum.photos/seed/ship26/800/400', 'news', '2', '4', '2026-08-16 23:28:19', '2026-08-25 05:28:04', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('27', '我国造船业三大指标保持全球领先', '最新数据显示，我国造船完工量、新接订单量、手持订单量三大指标继续稳居全球首位，绿色动力船舶占比不断提升。', 'https://picsum.photos/seed/ship27/800/400', 'news', '4', '1', '2026-08-16 23:28:19', '2026-08-25 04:09:53', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('28', '国际航运市场运价持续走高', '受全球贸易需求回暖影响，国际航运市场运价持续上涨，集装箱、散货运输需求旺盛，航运企业盈利改善。', 'https://picsum.photos/seed/ship28/800/400', 'news', '3', '3', '2026-08-16 23:28:19', '2026-08-25 05:21:25', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('29', '智能船舶技术取得新突破', '国内某科研团队在智能船舶自主航行技术领域取得重大突破，实现复杂海况下的自主避碰与航线规划。', 'https://picsum.photos/seed/ship29/800/400', 'news', '3', '0', '2026-08-16 23:28:19', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('30', '绿色航运减排新政策正式实施', '国际海事组织新减排政策正式实施，要求航运企业逐步降低碳排放强度，绿色燃料船舶需求大增。', 'https://picsum.photos/seed/ship30/800/400', 'news', '1', '7', '2026-08-16 23:28:19', '2026-08-25 05:21:34', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('31', '邮轮旅游市场强劲复苏', '随着旅游市场回暖，邮轮旅游需求强劲复苏，各大邮轮公司纷纷恢复并加密航线，预订量创历史新高。', 'https://picsum.photos/seed/ship31/800/400', 'news', '3', '1', '2026-08-16 23:28:19', '2026-08-25 05:28:11', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('32', '深海科考船完成极地科考任务', '我国新一代深海科考船圆满完成极地科考任务，获取大量珍贵海洋科考数据，为深海研究提供重要支撑。', 'https://picsum.photos/seed/ship32/800/400', 'news', '1', '0', '2026-08-16 23:28:19', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('33', '全球港口加速自动化升级改造', '为提升作业效率，全球主要港口纷纷推进自动化码头建设，无人集卡、智能装卸设备大规模应用。', 'https://picsum.photos/seed/ship33/800/400', 'news', '1', '1', '2026-08-16 23:28:19', '2026-08-25 04:14:47', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('34', '航运业船员短缺问题引发关注', '全球航运业面临船员短缺挑战，高素质船员供不应求，行业呼吁加强船员培养与福利保障。', 'https://picsum.photos/seed/ship34/800/400', 'news', '2', '0', '2026-08-16 23:28:19', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('35', '北极航道通航期逐年延长', '受气候变化影响，北极航道可通航期逐年延长，为亚欧海运提供更短航线，商业价值日益凸显。', 'https://picsum.photos/seed/ship35/800/400', 'news', '1', '1', '2026-08-16 23:28:19', '2026-08-25 05:21:40', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('36', '新型环保涂料助力船舶减排', '新一代船舶防污涂料投入使用，可有效降低船体摩擦阻力，减少燃油消耗与碳排放。', 'https://picsum.photos/seed/ship36/800/400', 'news', '3', '0', '2026-08-16 23:28:19', '2026-08-17 18:31:15', NULL, 'approved', NULL);
INSERT INTO `articles` (`id`, `title`, `content`, `cover_image`, `type`, `author_id`, `views`, `created_at`, `updated_at`, `deleted_at`, `status`, `reject_reason`) VALUES ('37', '海上风电运维船需求快速增长', '随着海上风电装机规模扩大，专业运维船需求快速增长，成为造船市场新的增长点。', 'https://picsum.photos/seed/ship37/800/400', 'news', '3', '0', '2026-08-16 23:28:19', '2026-08-17 18:31:15', NULL, 'approved', NULL);

DROP TABLE IF EXISTS `carts`;
CREATE TABLE `carts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_product` (`user_id`,`product_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `carts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `carts_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='购物车表';

DROP TABLE IF EXISTS `certifications`;
CREATE TABLE `certifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `company_name` varchar(100) NOT NULL COMMENT '公司名称',
  `license_no` varchar(100) DEFAULT NULL COMMENT '营业执照号',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系人/电话',
  `status` tinyint(1) DEFAULT 0 COMMENT '0待审核 1已通过 2驳回',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user` (`user_id`),
  CONSTRAINT `certifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='官方公司认证表';

INSERT INTO `certifications` (`id`, `user_id`, `company_name`, `license_no`, `contact`, `status`, `created_at`) VALUES ('1', '1', 'admin船舶服务公司', '91110000TEST', '13800000000', '1', '2026-08-25 04:01:55');
INSERT INTO `certifications` (`id`, `user_id`, `company_name`, `license_no`, `contact`, `status`, `created_at`) VALUES ('2', '3', '李四船舶服务公司', NULL, NULL, '1', '2026-08-25 04:36:52');
INSERT INTO `certifications` (`id`, `user_id`, `company_name`, `license_no`, `contact`, `status`, `created_at`) VALUES ('4', '2', '张三船舶服务公司', NULL, NULL, '1', '2026-08-25 04:36:52');

DROP TABLE IF EXISTS `chapters`;
CREATE TABLE `chapters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `course_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL COMMENT '章节标题',
  `content` text DEFAULT NULL COMMENT '章节内容',
  `order_no` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `course_id` (`course_id`),
  CONSTRAINT `chapters_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='章节表';

INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('1', '1', '船型分类总览', '本节介绍集装箱船、散货船、油轮、LNG船等主要船型的特点与用途...', '1');
INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('2', '1', '船舶结构基础', '船舶由船体、动力系统、导航系统等组成，本节详细讲解各部位功能...', '2');
INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('3', '1', '航海术语入门', '常用航海术语：左舷(Port)、右舷(Starboard)、船首(Bow)、船尾(Stern)...', '3');
INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('4', '2', '稳性基本概念', '初稳性高度GM值是衡量船舶稳性的核心指标...', '1');
INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('5', '2', 'GM值计算方法', 'GM = KM - KG，本节通过实例讲解计算方法...', '2');
INSERT INTO `chapters` (`id`, `course_id`, `title`, `content`, `order_no`) VALUES ('6', '2', '船舶安全管理', 'ISM规则、SOLAS公约等船舶安全管理体系...', '3');

DROP TABLE IF EXISTS `comments`;
CREATE TABLE `comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `article_id` int(11) NOT NULL COMMENT '文章ID',
  `user_id` int(11) NOT NULL COMMENT '评论者ID',
  `content` text NOT NULL COMMENT '评论内容',
  `created_at` datetime DEFAULT current_timestamp(),
  `status` varchar(20) DEFAULT 'approved' COMMENT '审核状态',
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`),
  KEY `article_id` (`article_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `comments_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=193 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论表';

INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('1', '1', '2', '太振奋人心了！我国造船业越来越强大了！', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('2', '1', '3', '期待能亲自登上这艘邮轮体验一下', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('3', '1', '4', '详细介绍了技术参数，学习了', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('4', '2', '1', '绿色航运是未来的大趋势，好文！', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('5', '2', '3', '氨燃料的安全性还需要进一步验证吧', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('6', '3', '1', '数据很详实，对今年市场有了更清晰的了解', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('7', '3', '2', 'LNG船确实是今年的热点', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('8', '4', '2', 'GM值的讲解很清楚，新手也能看懂', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('9', '4', '3', '希望能再出一篇关于稳性曲线图的讲解', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('10', '5', '1', '实用的保养指南，收藏了！', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('11', '6', '1', 'EEXI合规成本确实是个挑战', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('12', '6', '2', '我们船厂最近就在做EEXI改造项目', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('13', '8', '1', '期待会展，每年都会去', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('14', '10', '3', '零碳排放是航运业的终极目标，加油！', '2026-07-26 16:30:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('17', '1', '2', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('18', '1', '2', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('19', '1', '1', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('20', '1', '4', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('21', '2', '4', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('22', '2', '3', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('23', '2', '3', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('24', '2', '5', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('25', '2', '3', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('26', '2', '1', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('27', '2', '2', '专业！收藏备用了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('28', '3', '4', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('29', '3', '1', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('30', '4', '5', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('31', '4', '2', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('32', '4', '5', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('33', '4', '1', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('34', '4', '4', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('35', '4', '1', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('36', '4', '4', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('37', '4', '1', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('38', '5', '5', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('39', '5', '4', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('40', '5', '2', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('41', '5', '3', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('42', '5', '2', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('43', '6', '1', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('44', '6', '3', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('45', '6', '4', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('46', '7', '2', '专业！收藏备用了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('47', '7', '3', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('48', '7', '5', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('49', '7', '1', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('50', '8', '5', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('51', '8', '3', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('52', '8', '4', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('53', '8', '5', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('54', '8', '4', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('55', '8', '2', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('56', '8', '5', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('57', '8', '5', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('58', '9', '5', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('59', '9', '4', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('60', '9', '3', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('61', '9', '5', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('62', '9', '3', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('63', '9', '4', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('64', '9', '2', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('65', '10', '1', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('66', '10', '2', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('67', '10', '1', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('68', '10', '3', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('69', '11', '3', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('70', '11', '3', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('71', '11', '2', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('72', '11', '4', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('73', '11', '5', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('74', '11', '3', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('75', '11', '1', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('76', '12', '1', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('77', '12', '1', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('78', '12', '1', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('79', '13', '3', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('80', '13', '1', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('81', '13', '2', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('82', '13', '5', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('83', '13', '2', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('84', '13', '2', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('85', '13', '4', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('86', '14', '1', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('87', '14', '3', '专业！收藏备用了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('88', '15', '5', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('89', '15', '3', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('90', '15', '1', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('91', '15', '3', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('92', '16', '4', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('93', '16', '2', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('94', '16', '5', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('95', '16', '5', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('96', '16', '3', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('97', '16', '1', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('98', '17', '3', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('99', '17', '2', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('100', '17', '1', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('101', '17', '2', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('102', '17', '2', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('103', '17', '5', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('104', '17', '1', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('105', '17', '2', '涨知识了，谢谢作者分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('106', '18', '4', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('107', '18', '1', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('108', '18', '4', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('109', '18', '1', '专业！收藏备用了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('110', '19', '1', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('111', '19', '2', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('112', '20', '2', '感谢分享，非常实用的内容', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('113', '20', '3', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('114', '20', '1', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('115', '20', '5', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('116', '21', '5', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('117', '21', '2', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('118', '21', '4', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('119', '21', '2', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('120', '21', '5', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('121', '22', '2', '实用干货，已经转给同事了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('122', '22', '4', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('123', '22', '1', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('124', '22', '1', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('125', '22', '3', '期待更多这样的干货分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('126', '22', '3', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('127', '23', '4', '讲得很清楚，新手也能看懂', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('128', '23', '5', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('129', '23', '4', '讲得很详细，对工作很有帮助', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('130', '23', '4', '这篇文章解决了我很多疑惑', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('131', '23', '5', '写得太好了，学到了很多！', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('132', '23', '1', '不错，期待后续更新', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('133', '24', '2', '分析很到位，受益匪浅', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('134', '24', '1', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('135', '25', '3', '专业！收藏备用了', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('136', '25', '4', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('137', '25', '3', '学到了，感谢整理分享', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('138', '25', '5', '一直关注这类内容，点赞支持', '2026-08-16 23:10:14', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('139', '25', '5', '学到了，感谢整理分享', '2026-08-16 23:10:15', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('140', '25', '1', '期待更多这样的干货分享', '2026-08-16 23:10:15', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('141', '25', '4', '内容很专业，收藏了慢慢看', '2026-08-16 23:10:15', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('142', '25', '3', '感谢分享，非常实用的内容', '2026-08-16 23:10:15', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('143', '26', '1', '感谢分享，非常实用', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('144', '26', '1', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('145', '26', '2', '很详细，对工作很有帮助', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('146', '27', '1', '很详细，对工作很有帮助', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('147', '27', '2', '讲得很清楚，新手也能看懂', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('148', '27', '3', '内容很专业，收藏了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('149', '27', '2', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('150', '28', '2', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('151', '28', '4', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('152', '28', '3', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('153', '28', '2', '写得太好了，学到了很多！', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('154', '28', '1', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('155', '29', '2', '很详细，对工作很有帮助', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('156', '29', '5', '感谢分享，非常实用', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('157', '29', '4', '实用干货，转给同事了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('158', '29', '5', '实用干货，转给同事了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('159', '30', '4', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('160', '30', '4', '涨知识了，谢谢作者', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('161', '30', '5', '实用干货，转给同事了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('162', '30', '1', '讲得很清楚，新手也能看懂', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('163', '30', '5', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('164', '30', '1', '很详细，对工作很有帮助', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('165', '31', '3', '涨知识了，谢谢作者', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('166', '31', '1', '讲得很清楚，新手也能看懂', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('167', '31', '3', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('168', '31', '3', '感谢分享，非常实用', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('169', '32', '2', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('170', '32', '4', '内容很专业，收藏了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('171', '33', '2', '实用干货，转给同事了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('172', '33', '1', '写得太好了，学到了很多！', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('173', '33', '3', '实用干货，转给同事了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('174', '33', '1', '写得太好了，学到了很多！', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('175', '33', '4', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('176', '34', '2', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('177', '34', '4', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('178', '35', '4', '分析到位，受益匪浅', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('179', '35', '5', '讲得很清楚，新手也能看懂', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('180', '35', '4', '感谢分享，非常实用', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('181', '35', '5', '写得太好了，学到了很多！', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('182', '35', '1', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('183', '36', '1', '写得太好了，学到了很多！', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('184', '36', '3', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('185', '36', '1', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('186', '36', '2', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('187', '36', '4', '点赞支持，持续关注', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('188', '37', '2', '内容很专业，收藏了', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('189', '37', '3', '期待更多干货分享', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('190', '37', '5', '感谢分享，非常实用', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('191', '37', '5', '涨知识了，谢谢作者', '2026-08-16 23:28:19', 'approved', NULL);
INSERT INTO `comments` (`id`, `article_id`, `user_id`, `content`, `created_at`, `status`, `reject_reason`) VALUES ('192', '37', '1', '涨知识了，谢谢作者', '2026-08-16 23:28:19', 'approved', NULL);

DROP TABLE IF EXISTS `courses`;
CREATE TABLE `courses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL COMMENT '课程标题',
  `intro` text DEFAULT NULL COMMENT '课程简介',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面',
  `price` decimal(10,2) DEFAULT 0.00 COMMENT '价格(0免费)',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='课程表';

INSERT INTO `courses` (`id`, `title`, `intro`, `cover_image`, `price`, `created_at`) VALUES ('1', '船舶基础知识入门', '面向新手的船舶基础知识课程，涵盖船型分类、船舶结构、航海术语等核心内容。', 'https://picsum.photos/seed/course1/800/400', '0.00', '2026-08-16 22:27:06');
INSERT INTO `courses` (`id`, `title`, `intro`, `cover_image`, `price`, `created_at`) VALUES ('2', '船舶稳性与安全', '深入学习船舶稳性原理、GM值计算及船舶安全管理规范。', 'https://picsum.photos/seed/course2/800/400', '0.00', '2026-08-16 22:27:06');
INSERT INTO `courses` (`id`, `title`, `intro`, `cover_image`, `price`, `created_at`) VALUES ('3', '航海英语实用教程', '航海常用英语词汇、对话与专业术语，助力船员考证与涉外交流。', 'https://picsum.photos/seed/course3/800/400', '0.00', '2026-08-16 22:27:06');

DROP TABLE IF EXISTS `enrollments`;
CREATE TABLE `enrollments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `progress` int(11) DEFAULT 0 COMMENT '已学章节数',
  `completed` tinyint(1) DEFAULT 0 COMMENT '是否完成',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_course` (`user_id`,`course_id`),
  KEY `course_id` (`course_id`),
  CONSTRAINT `enrollments_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `enrollments_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='报名表';

DROP TABLE IF EXISTS `favorites`;
CREATE TABLE `favorites` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `article_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_article_user` (`article_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='收藏表';

INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('1', '1', '2', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('2', '1', '3', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('3', '3', '1', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('4', '3', '4', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('5', '4', '2', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('6', '5', '1', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('7', '6', '3', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('8', '8', '1', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('9', '8', '2', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('10', '10', '1', '2026-07-26 16:30:14');
INSERT INTO `favorites` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('11', '10', '4', '2026-07-26 16:30:14');

DROP TABLE IF EXISTS `feedback`;
CREATE TABLE `feedback` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `content` text NOT NULL COMMENT '反馈内容',
  `type` varchar(20) DEFAULT 'suggestion' COMMENT '类型',
  `status` tinyint(1) DEFAULT 0 COMMENT '0待处理 1已回复',
  `reply` text DEFAULT NULL COMMENT '客服回复',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `feedback_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='意见反馈表';

DROP TABLE IF EXISTS `jobs`;
CREATE TABLE `jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(100) NOT NULL COMMENT '职位名称',
  `company` varchar(100) DEFAULT NULL COMMENT '公司',
  `salary` varchar(50) DEFAULT NULL COMMENT '薪资',
  `location` varchar(100) DEFAULT NULL COMMENT '工作地点',
  `ship_type` varchar(30) DEFAULT NULL COMMENT '船型',
  `requirements` text DEFAULT NULL COMMENT '任职要求',
  `description` text DEFAULT NULL COMMENT '职位描述',
  `created_at` datetime DEFAULT current_timestamp(),
  `user_id` int(11) DEFAULT 0 COMMENT '发布者ID(0官方)',
  `status` varchar(20) DEFAULT 'approved' COMMENT '审核状态',
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='职位表';

INSERT INTO `jobs` (`id`, `title`, `company`, `salary`, `location`, `ship_type`, `requirements`, `description`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('1', '远洋集装箱船 二副', '中国远洋海运集团', '18000-25000元/月', '上海', 'container', '持有甲类二副适任证书，3年以上远洋经验', '负责航行值班、货物配载、船舶稳性计算等工作', '2026-08-16 22:37:10', '0', 'approved', NULL);
INSERT INTO `jobs` (`id`, `title`, `company`, `salary`, `location`, `ship_type`, `requirements`, `description`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('2', 'LNG船 大管轮', '中海油服', '25000-35000元/月', '青岛', 'lng', '持有LNG船大管轮证书，熟悉燃气轮机维护', '负责机舱设备管理、燃气动力系统维护保养', '2026-08-16 22:37:10', '0', 'approved', NULL);
INSERT INTO `jobs` (`id`, `title`, `company`, `salary`, `location`, `ship_type`, `requirements`, `description`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('3', '岸基船舶监造工程师', '某大型船厂', '15000-22000元/月', '广州', 'shipyard', '船舶工程相关专业本科，5年以上监造经验', '负责船舶建造过程质量监督、进度管理', '2026-08-16 22:37:10', '0', 'approved', NULL);
INSERT INTO `jobs` (`id`, `title`, `company`, `salary`, `location`, `ship_type`, `requirements`, `description`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('4', '航海英语培训讲师', '海事职业学院', '12000-18000元/月', '大连', 'training', '英语专业或航海专业，持有教师资格证优先', '负责航海英语课程教学与船员考证培训', '2026-08-16 22:37:10', '0', 'approved', NULL);

DROP TABLE IF EXISTS `likes`;
CREATE TABLE `likes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `article_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_article_user` (`article_id`,`user_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `likes_ibfk_1` FOREIGN KEY (`article_id`) REFERENCES `articles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `likes_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=188 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='点赞表';

INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('1', '1', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('2', '1', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('3', '1', '4', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('4', '2', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('5', '2', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('6', '3', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('7', '3', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('8', '3', '4', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('9', '4', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('10', '4', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('11', '5', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('12', '5', '4', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('13', '6', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('14', '6', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('15', '6', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('16', '7', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('17', '7', '4', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('18', '8', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('19', '8', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('20', '9', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('21', '9', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('22', '9', '4', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('23', '10', '1', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('24', '10', '2', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('25', '10', '3', '2026-07-26 16:30:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('27', '1', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('28', '1', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('29', '2', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('30', '2', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('31', '2', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('32', '3', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('33', '3', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('34', '4', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('35', '4', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('36', '4', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('37', '5', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('38', '5', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('39', '5', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('40', '6', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('42', '7', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('43', '7', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('44', '7', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('45', '8', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('46', '8', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('47', '8', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('48', '9', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('49', '9', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('50', '10', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('51', '10', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('52', '11', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('53', '11', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('54', '11', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('55', '11', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('56', '11', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('57', '12', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('58', '12', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('59', '12', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('60', '12', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('61', '12', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('62', '13', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('63', '13', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('64', '13', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('65', '13', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('66', '13', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('67', '14', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('68', '14', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('69', '14', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('70', '14', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('71', '14', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('72', '15', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('73', '15', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('74', '15', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('75', '15', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('76', '15', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('77', '16', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('78', '16', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('79', '16', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('80', '16', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('81', '16', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('82', '17', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('83', '17', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('84', '17', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('85', '17', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('86', '17', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('87', '18', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('88', '18', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('89', '18', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('90', '18', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('91', '18', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('92', '19', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('93', '19', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('94', '19', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('95', '19', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('96', '19', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('97', '20', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('98', '20', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('99', '20', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('100', '20', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('101', '20', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('102', '21', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('103', '21', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('104', '21', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('105', '21', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('106', '21', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('107', '22', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('108', '22', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('109', '22', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('110', '22', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('111', '22', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('112', '23', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('113', '23', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('114', '23', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('115', '23', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('116', '23', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('117', '24', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('118', '24', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('119', '24', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('120', '24', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('121', '24', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('122', '25', '3', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('123', '25', '4', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('124', '25', '5', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('125', '25', '2', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('126', '25', '1', '2026-08-16 23:10:14');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('127', '6', '5', '2026-08-16 23:12:12');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('128', '26', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('129', '26', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('130', '26', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('131', '26', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('132', '26', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('133', '27', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('134', '27', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('135', '27', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('136', '27', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('137', '27', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('138', '28', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('139', '28', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('140', '28', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('141', '28', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('142', '28', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('143', '29', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('144', '29', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('145', '29', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('146', '29', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('147', '29', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('148', '30', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('149', '30', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('150', '30', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('151', '30', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('152', '30', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('153', '31', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('154', '31', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('155', '31', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('156', '31', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('157', '31', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('158', '32', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('159', '32', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('160', '32', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('161', '32', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('162', '32', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('163', '33', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('164', '33', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('165', '33', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('166', '33', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('167', '33', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('168', '34', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('169', '34', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('170', '34', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('171', '34', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('172', '34', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('173', '35', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('174', '35', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('175', '35', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('176', '35', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('177', '35', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('178', '36', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('179', '36', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('180', '36', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('181', '36', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('182', '36', '3', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('183', '37', '1', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('184', '37', '4', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('185', '37', '2', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('186', '37', '5', '2026-08-16 23:28:19');
INSERT INTO `likes` (`id`, `article_id`, `user_id`, `created_at`) VALUES ('187', '37', '3', '2026-08-16 23:28:19');

DROP TABLE IF EXISTS `member_orders`;
CREATE TABLE `member_orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `plan_id` int(11) NOT NULL,
  `price` decimal(10,2) DEFAULT 0.00,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `member_orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员购买记录表';

DROP TABLE IF EXISTS `member_plans`;
CREATE TABLE `member_plans` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL COMMENT '套餐名',
  `price` decimal(10,2) NOT NULL COMMENT '价格',
  `days` int(11) NOT NULL COMMENT '天数',
  `benefits` varchar(255) DEFAULT NULL COMMENT '权益描述',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员套餐表';

INSERT INTO `member_plans` (`id`, `name`, `price`, `days`, `benefits`, `created_at`) VALUES ('1', '月度会员', '19.90', '30', '课程免费学 + 工具会员解锁', '2026-08-16 22:32:42');
INSERT INTO `member_plans` (`id`, `name`, `price`, `days`, `benefits`, `created_at`) VALUES ('2', '季度会员', '49.90', '90', '月度权益 + 优先客服', '2026-08-16 22:32:42');
INSERT INTO `member_plans` (`id`, `name`, `price`, `days`, `benefits`, `created_at`) VALUES ('3', '年度会员', '168.00', '365', '全部权益 + 专属标识', '2026-08-16 22:32:42');

DROP TABLE IF EXISTS `messages`;
CREATE TABLE `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `sender_id` int(11) NOT NULL COMMENT '发送者ID',
  `receiver_id` int(11) NOT NULL COMMENT '接收者ID',
  `content` text NOT NULL COMMENT '消息内容',
  `is_read` tinyint(1) DEFAULT 0 COMMENT '是否已读',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `sender_id` (`sender_id`),
  KEY `receiver_id` (`receiver_id`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='私信表';

INSERT INTO `messages` (`id`, `sender_id`, `receiver_id`, `content`, `is_read`, `created_at`) VALUES ('1', '5', '2', '111', '0', '2026-07-28 09:49:09');
INSERT INTO `messages` (`id`, `sender_id`, `receiver_id`, `content`, `is_read`, `created_at`) VALUES ('2', '5', '2', 'hi', '0', '2026-08-17 00:04:28');
INSERT INTO `messages` (`id`, `sender_id`, `receiver_id`, `content`, `is_read`, `created_at`) VALUES ('3', '5', '2', '你好', '0', '2026-08-17 18:43:45');

DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `total` decimal(10,2) DEFAULT 0.00,
  `receiver` varchar(50) DEFAULT NULL COMMENT '收货人',
  `phone` varchar(20) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'pending' COMMENT 'pending/shipped/done',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='订单表';

DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL COMMENT '商品名',
  `intro` text DEFAULT NULL COMMENT '商品介绍',
  `cover_image` varchar(255) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL COMMENT '价格',
  `stock` int(11) DEFAULT 0 COMMENT '库存',
  `category` varchar(30) DEFAULT 'material' COMMENT '分类',
  `created_at` datetime DEFAULT current_timestamp(),
  `user_id` int(11) DEFAULT 0 COMMENT '发布者ID(0官方)',
  `status` varchar(20) DEFAULT 'approved' COMMENT '审核状态',
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='商品表';

INSERT INTO `products` (`id`, `title`, `intro`, `cover_image`, `price`, `stock`, `category`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('1', '船舶模型摆件 1:100 集装箱船', '精致金属材质船舶模型，适合收藏与展示，含底座与证书。', 'https://picsum.photos/seed/p1/400/300', '299.00', '50', 'model', '2026-08-16 22:34:53', '0', 'approved', NULL);
INSERT INTO `products` (`id`, `title`, `intro`, `cover_image`, `price`, `stock`, `category`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('2', '航海资料包（电子版）', '含航海英语词汇、稳性计算手册、航海规范汇编等电子资料合集。', 'https://picsum.photos/seed/p2/400/300', '39.90', '999', 'material', '2026-08-16 22:34:53', '0', 'approved', NULL);
INSERT INTO `products` (`id`, `title`, `intro`, `cover_image`, `price`, `stock`, `category`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('3', '船用望远镜 7x50 防水', '专业航海望远镜，7倍变焦50mm物镜，充氮防水防雾。', 'https://picsum.photos/seed/p3/400/300', '459.00', '30', 'equip', '2026-08-16 22:34:53', '0', 'approved', NULL);
INSERT INTO `products` (`id`, `title`, `intro`, `cover_image`, `price`, `stock`, `category`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('4', '船员防晒服 长袖速干', '专业航海防晒服，UPF50+，透气速干面料。', 'https://picsum.photos/seed/p4/400/300', '129.00', '100', 'equip', '2026-08-16 22:34:53', '0', 'approved', NULL);
INSERT INTO `products` (`id`, `title`, `intro`, `cover_image`, `price`, `stock`, `category`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('5', '????', '', '', '99.90', '1', 'other', '2026-08-25 04:06:54', '1', 'approved', NULL);

DROP TABLE IF EXISTS `resumes`;
CREATE TABLE `resumes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `experience` text DEFAULT NULL COMMENT '工作经历',
  `education` varchar(100) DEFAULT NULL,
  `skills` text DEFAULT NULL COMMENT '技能',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user` (`user_id`),
  CONSTRAINT `resumes_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='简历表';

DROP TABLE IF EXISTS `service_orders`;
CREATE TABLE `service_orders` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `reserve_time` varchar(100) DEFAULT NULL COMMENT '预约时间',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `ship_info` text DEFAULT NULL COMMENT '船舶信息',
  `status` varchar(20) DEFAULT 'pending' COMMENT 'pending/confirmed/done',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `service_id` (`service_id`),
  CONSTRAINT `service_orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `service_orders_ibfk_2` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='服务预约表';

DROP TABLE IF EXISTS `services`;
CREATE TABLE `services` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL COMMENT '服务名称',
  `provider` varchar(100) DEFAULT NULL COMMENT '服务商',
  `category` varchar(30) DEFAULT 'repair' COMMENT 'repair/inspect/rent',
  `price` varchar(50) DEFAULT NULL COMMENT '价格',
  `scope` varchar(255) DEFAULT NULL COMMENT '服务范围',
  `description` text DEFAULT NULL COMMENT '服务详情',
  `rating` decimal(2,1) DEFAULT 5.0 COMMENT '评分',
  `created_at` datetime DEFAULT current_timestamp(),
  `user_id` int(11) DEFAULT 0 COMMENT '服务商ID(0官方)',
  `status` varchar(20) DEFAULT 'approved' COMMENT '审核状态',
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='服务表';

INSERT INTO `services` (`id`, `name`, `provider`, `category`, `price`, `scope`, `description`, `rating`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('1', '船舶维修保养', '海联船舶服务公司', 'repair', '面议', '轮机维修、船体除锈、油漆翻新', '专业团队提供船舶全面维修保养服务，覆盖主要港口。', '4.8', '2026-08-16 22:38:58', '0', 'approved', NULL);
INSERT INTO `services` (`id`, `name`, `provider`, `category`, `price`, `scope`, `description`, `rating`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('2', '船舶检验检测', '中船检测认证中心', 'inspect', '2000元起', '船体测厚、焊缝检测、安全检验', '权威第三方检测机构，出具合规检验报告。', '4.9', '2026-08-16 22:38:58', '0', 'approved', NULL);
INSERT INTO `services` (`id`, `name`, `provider`, `category`, `price`, `scope`, `description`, `rating`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('3', '船舶租赁', '蓝海租赁平台', 'rent', '5000元/天起', '游艇租赁、工程船租赁', '提供各类船舶短期租赁服务，含专业船员。', '4.7', '2026-08-16 22:38:58', '0', 'approved', NULL);
INSERT INTO `services` (`id`, `name`, `provider`, `category`, `price`, `scope`, `description`, `rating`, `created_at`, `user_id`, `status`, `reject_reason`) VALUES ('4', '船舶配件供应', '远洋配件商城', 'repair', '面议', '主机配件、导航设备、救生器材', '原厂正品船舶配件供应，全国配送。', '4.6', '2026-08-16 22:38:58', '0', 'approved', NULL);

DROP TABLE IF EXISTS `sign_ins`;
CREATE TABLE `sign_ins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `sign_date` date NOT NULL COMMENT '签到日期',
  `points` int(11) DEFAULT 0 COMMENT '本次获得积分',
  `is_lucky` tinyint(1) DEFAULT 0 COMMENT '是否彩蛋',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_date` (`user_id`,`sign_date`),
  CONSTRAINT `sign_ins_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='签到表';

INSERT INTO `sign_ins` (`id`, `user_id`, `sign_date`, `points`, `is_lucky`, `created_at`) VALUES ('1', '1', '2026-08-17', '18', '1', '2026-08-17 18:53:32');
INSERT INTO `sign_ins` (`id`, `user_id`, `sign_date`, `points`, `is_lucky`, `created_at`) VALUES ('2', '5', '2026-08-17', '10', '0', '2026-08-17 18:54:00');

DROP TABLE IF EXISTS `tool_usage`;
CREATE TABLE `tool_usage` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '用户ID',
  `tool` varchar(30) NOT NULL COMMENT '工具名',
  `use_date` date NOT NULL COMMENT '使用日期',
  `points` int(11) DEFAULT 0 COMMENT '获得积分',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `tool_usage_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='工具使用记录';

INSERT INTO `tool_usage` (`id`, `user_id`, `tool`, `use_date`, `points`, `created_at`) VALUES ('1', '1', 'voyage', '2026-08-16', '2', '2026-08-16 22:25:23');

DROP TABLE IF EXISTS `trades`;
CREATE TABLE `trades` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT '发布者ID',
  `title` varchar(200) NOT NULL COMMENT '标题',
  `description` text DEFAULT NULL COMMENT '描述',
  `price` decimal(12,2) DEFAULT 0.00 COMMENT '价格',
  `category` varchar(30) DEFAULT 'ship' COMMENT '分类',
  `image` varchar(255) DEFAULT NULL COMMENT '图片',
  `status` varchar(20) DEFAULT 'onsale' COMMENT 'onsale/sold/off',
  `created_at` datetime DEFAULT current_timestamp(),
  `reject_reason` varchar(255) DEFAULT NULL COMMENT '打回原因',
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `trades_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='二手交易表';

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password` varchar(255) NOT NULL COMMENT '密码（password_hash加密）',
  `gender` enum('male','female','other') DEFAULT 'other' COMMENT '性别',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `address` varchar(255) DEFAULT NULL COMMENT '地址',
  `birthdate` date DEFAULT NULL COMMENT '出生日期',
  `created_at` datetime DEFAULT current_timestamp() COMMENT '注册时间',
  `points` int(11) DEFAULT 0 COMMENT '积分',
  `member_expire` datetime DEFAULT NULL COMMENT '会员到期时间',
  `is_certified` tinyint(1) DEFAULT 0 COMMENT '是否官方认证',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

INSERT INTO `users` (`id`, `username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`, `created_at`, `points`, `member_expire`, `is_certified`) VALUES ('1', 'admin', '$2y$10$h2ymQu/7H5d.1AgWGcm57OcZLLA1neiQJ5hTNRIfABD.4/6QYlXFO', 'male', 'admin@ship.com', '13800000001', '上海市浦东新区', '1990-01-01', '2026-07-26 16:20:54', '20', NULL, '1');
INSERT INTO `users` (`id`, `username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`, `created_at`, `points`, `member_expire`, `is_certified`) VALUES ('2', '张三', '$2y$10$h2ymQu/7H5d.1AgWGcm57OcZLLA1neiQJ5hTNRIfABD.4/6QYlXFO', 'male', 'zhangsan@ship.com', '13800000002', '北京市朝阳区', '1992-05-15', '2026-07-26 16:20:54', '0', NULL, '1');
INSERT INTO `users` (`id`, `username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`, `created_at`, `points`, `member_expire`, `is_certified`) VALUES ('3', '李四', '$2y$10$h2ymQu/7H5d.1AgWGcm57OcZLLA1neiQJ5hTNRIfABD.4/6QYlXFO', 'female', 'lisi@ship.com', '13800000003', '广州市天河区', '1993-08-20', '2026-07-26 16:20:54', '0', NULL, '1');
INSERT INTO `users` (`id`, `username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`, `created_at`, `points`, `member_expire`, `is_certified`) VALUES ('4', '王五', '$2y$10$h2ymQu/7H5d.1AgWGcm57OcZLLA1neiQJ5hTNRIfABD.4/6QYlXFO', 'male', 'wangwu@ship.com', '13800000004', '深圳市南山区', '1991-12-10', '2026-07-26 16:20:54', '0', NULL, '0');
INSERT INTO `users` (`id`, `username`, `password`, `gender`, `email`, `phone`, `address`, `birthdate`, `created_at`, `points`, `member_expire`, `is_certified`) VALUES ('5', '123', '$2y$10$2w4VdrngxJ6X1RmfF1lzTec3Ewl2obKAGUQR9c/vT.ZQE3da9/PSe', 'female', '', '', '', NULL, '2026-07-27 23:51:23', '10', NULL, '0');

SET FOREIGN_KEY_CHECKS = 1;
