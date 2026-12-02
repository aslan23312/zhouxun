# 船舶知识学习平台

微信小程序 + PHP + MySQL 全栈项目

---

## 目录结构

```
202607/                          ← 后端（PHP，放在 XAMPP htdocs 下）
├── config/database.php          ← 数据库连接配置
├── models/
│   ├── User.php                 ← 用户模型
│   └── Article.php              ← 文章模型
├── controllers/
│   ├── UserController.php       ← 用户控制器
│   └── ArticleController.php    ← 文章控制器
├── api/
│   ├── register.php             ← 注册接口
│   ├── login.php                ← 登录接口
│   ├── articles.php             ← 文章列表接口
│   └── article.php              ← 文章详情/增删改接口
├── getusers.php                 ← 用户列表接口
└── schema.sql                   ← 建表语句

202607小程序/                     ← 前端（微信开发者工具打开）
├── app.js / app.json / app.wxss  ← 全局配置
├── utils/request.js              ← 网络请求封装
├── components/article-card/      ← 文章卡片组件
├── pages/
│   ├── index/                    ← 首页（新闻）
│   ├── knowledge/                ← 知识页
│   ├── info/                     ← 资讯页
│   ├── detail/                   ← 文章详情
│   └── user/                     ← 登录/注册/个人中心/发布
└── project.config.json           ← 微信项目配置
```

## 环境部署步骤

### 1. 数据库（MySQL）

- 使用 XAMPP 启动 MySQL 服务
- 打开 Navicat for MySQL，连接本地 MySQL（root / 空密码）
- 新建查询，粘贴 `schema.sql` 内容并执行
- 数据库名：**users**，字符集：**utf8mb4**

### 2. 后端（PHP）

- 将 `202607` 文件夹内容复制到 XAMPP 的 `htdocs` 目录下
  - 路径示例：`C:\xampp\htdocs\`
- 启动 XAMPP 的 Apache 服务
- 修改 `config/database.php` 中的数据库连接参数（如需要）
- 测试：浏览器访问 `http://localhost/getusers.php`

### 3. 前端（微信小程序）

- 打开微信开发者工具
- 导入项目 → 选择 `202607小程序` 文件夹
- AppID 使用测试号或你自己的 AppID
- 修改 `utils/request.js` 中 `BASE_URL` 为本机 IP（当前：`http://10.138.143.84`）
- 在微信开发者工具"详情 → 本地设置"中勾选"不校验合法域名"

## API 接口说明

| 接口 | 方法 | 参数 | 说明 |
|------|------|------|------|
| /api/register.php | POST | username, password, gender, email, phone, address, birthdate | 用户注册 |
| /api/login.php | POST | username, password | 用户登录 |
| /getusers.php | GET | page, limit（可选） | 用户列表 |
| /api/articles.php | GET | type, page, limit | 文章列表 |
| /api/article.php | GET | id | 文章详情 |
| /api/article.php | POST | title, content, type, cover_image, author_id | 新增文章 |
| /api/article.php?action=update&id=1 | POST | title, content, type, cover_image | 更新文章 |
| /api/article.php?action=delete&id=1 | POST | — | 删除文章（软删除） |

统一返回格式：`{"code": 0, "msg": "success", "data": {...}}`

## 测试账号

| 用户名 | 密码 |
|--------|------|
| admin | 123456 |
| 张三 | 123456 |
| 李四 | 123456 |
| 王五 | 123456 |

## 注意事项

- 图片仅支持 URL 地址，不支持上传
- 密码使用 password_hash 加密存储
- 所有数据库操作使用 mysqli 预处理语句
- 文章删除为软删除（deleted_at 标记），数据不真正删除
