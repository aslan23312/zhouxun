<?php
require_once dirname(__DIR__) . '/models/User.php';

class UserController {

    private $model;

    public function __construct() {
        $this->model = new User();
    }

    // 注册
    public function register($data) {
        if (empty($data['username']) || empty($data['password'])) {
            return array('code' => 400, 'msg' => '用户名和密码不能为空', 'data' => null);
        }

        if (mb_strlen($data['username']) < 2 || mb_strlen($data['username']) > 50) {
            return array('code' => 400, 'msg' => '用户名长度需在2-50个字符之间', 'data' => null);
        }

        if (strlen($data['password']) < 6) {
            return array('code' => 400, 'msg' => '密码至少6位', 'data' => null);
        }

        if ($this->model->findByUsername($data['username'])) {
            return array('code' => 409, 'msg' => '用户名已存在', 'data' => null);
        }

        $user = array(
            'username'  => trim($data['username']),
            'password'  => $data['password'],
            'gender'    => isset($data['gender']) ? $data['gender'] : 'other',
            'email'     => isset($data['email']) ? $data['email'] : '',
            'phone'     => isset($data['phone']) ? $data['phone'] : '',
            'address'   => isset($data['address']) ? $data['address'] : '',
            'birthdate' => isset($data['birthdate']) && $data['birthdate'] ? $data['birthdate'] : null
        );

        $uid = $this->model->create($user);
        if ($uid) {
            return array('code' => 0, 'msg' => '注册成功', 'data' => array('user_id' => $uid));
        }
        return array('code' => 500, 'msg' => '注册失败', 'data' => null);
    }

    // 登录
    public function login($data) {
        if (empty($data['username']) || empty($data['password'])) {
            return array('code' => 400, 'msg' => '用户名和密码不能为空', 'data' => null);
        }

        $user = $this->model->login($data['username'], $data['password']);
        if ($user) {
            return array('code' => 0, 'msg' => '登录成功', 'data' => $user);
        }
        return array('code' => 401, 'msg' => '用户名或密码错误', 'data' => null);
    }

    // 获取所有用户（支持关键词搜索）
    public function getAll($page = 1, $limit = 20, $keyword = '') {
        $r = $this->model->getAll($page, $limit, $keyword);
        return array('code' => 0, 'msg' => 'success', 'data' => $r);
    }
}
