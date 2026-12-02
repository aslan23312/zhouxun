<?php
require_once dirname(__DIR__) . '/models/Article.php';

class ArticleController {

    private $model;

    public function __construct() {
        $this->model = new Article();
    }

    // 列表
    public function getList($type = '', $page = 1, $limit = 10, $authorId = 0, $keyword = '', $offset = 0, $showAll = 0) {
        $r = $this->model->getList($type, $page, $limit, $authorId, $keyword, $offset, $showAll);
        return array('code' => 0, 'msg' => 'success', 'data' => $r);
    }

    // 详情
    public function getDetail($id) {
        if (!$id) {
            return array('code' => 400, 'msg' => '缺少文章ID', 'data' => null);
        }

        $a = $this->model->getById($id);
        if (!$a) {
            return array('code' => 404, 'msg' => '文章不存在', 'data' => null);
        }

        $this->model->addView($id);

        return array('code' => 0, 'msg' => 'success', 'data' => $a);
    }

    // 新增
    public function create($data, $authorId) {
        if (empty($data['title']) || empty($data['content'])) {
            return array('code' => 400, 'msg' => '标题和内容不能为空', 'data' => null);
        }

        $t = isset($data['type']) && in_array($data['type'], array('news', 'knowledge', 'info'))
            ? $data['type'] : 'news';

        $d = array(
            'title'       => trim($data['title']),
            'content'     => trim($data['content']),
            'cover_image' => isset($data['cover_image']) ? $data['cover_image'] : '',
            'type'        => $t,
            'author_id'   => $authorId
        );

        $id = $this->model->create($d);
        if ($id) {
            return array('code' => 0, 'msg' => '发布成功', 'data' => array('article_id' => $id));
        }
        return array('code' => 500, 'msg' => '发布失败', 'data' => null);
    }

    // 更新
    public function update($id, $data) {
        if (!$id) {
            return array('code' => 400, 'msg' => '缺少文章ID', 'data' => null);
        }

        $a = $this->model->getById($id);
        if (!$a) {
            return array('code' => 404, 'msg' => '文章不存在', 'data' => null);
        }

        if ($this->model->update($id, $data)) {
            return array('code' => 0, 'msg' => '更新成功', 'data' => null);
        }
        return array('code' => 500, 'msg' => '更新失败', 'data' => null);
    }

    // 删除
    public function delete($id) {
        if (!$id) {
            return array('code' => 400, 'msg' => '缺少文章ID', 'data' => null);
        }

        $a = $this->model->getById($id);
        if (!$a) {
            return array('code' => 404, 'msg' => '文章不存在', 'data' => null);
        }

        if ($this->model->softDelete($id)) {
            return array('code' => 0, 'msg' => '删除成功', 'data' => null);
        }
        return array('code' => 500, 'msg' => '删除失败', 'data' => null);
    }
}
