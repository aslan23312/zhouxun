var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    adminTab: 'feedback',
    stats: {},
    feedbackList: [],
    articleList: [],
    pendingList: [],
    auditFilter: 'pending',
    auditType: '',
    auditKeyword: ''
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    this.loadStats();
    this.loadFeedback();
  },

  goBack: function() { wx.navigateBack(); },

  // 加载统计
  loadStats: function() {
    var that = this;
    var adminId = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    request.get('/api/admin.php', { action: 'stats', admin_id: adminId }).then(function(res) {
      that.setData({ stats: res.data });
    });
  },

  // 加载反馈
  loadFeedback: function() {
    var that = this;
    var adminId = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    request.get('/api/admin.php', { action: 'feedback', admin_id: adminId }).then(function(res) {
      that.setData({ feedbackList: res.data.list });
    });
  },

  // 加载文章
  loadArticles: function() {
    var that = this;
    var adminId = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    request.get('/api/articles.php', { limit: 50 }).then(function(res) {
      that.setData({ articleList: res.data.list });
    });
  },

  switchAdminTab: function(e) {
    var t = e.currentTarget.dataset.t;
    this.setData({ adminTab: t });
    if (t == 'articles' && this.data.articleList.length == 0) this.loadArticles();
    if (t == 'audit') this.loadPending();
  },

  // 加载审核内容
  loadPending: function() {
    var that = this;
    var adminId = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    request.get('/api/admin.php', {
      action: 'pending', admin_id: adminId,
      filter: that.data.auditFilter, type: that.data.auditType, keyword: that.data.auditKeyword
    }).then(function(res) {
      var typeNames = { article: '文章', comment: '评论', product: '商品', job: '职位', service: '服务', trade: '交易' };
      var list = res.data.list.map(function(item) {
        item.typeName = typeNames[item.type] || item.type;
        // 判断是否已发布（approved/onsale/sold）
        item.isApproved = (item.status == 'approved' || item.status == 'onsale' || item.status == 'sold');
        return item;
      });
      that.setData({ pendingList: list });
    });
  },

  // 审核筛选
  onAuditFilter: function(e) {
    this.setData({ auditFilter: e.currentTarget.dataset.f });
    this.loadPending();
  },

  // 审核搜索
  onAuditSearch: function(e) {
    this.setData({ auditKeyword: e.detail.value.trim() });
    this.loadPending();
  },

  // 审核类型筛选
  onAuditType: function(e) {
    this.setData({ auditType: e.currentTarget.dataset.t });
    this.loadPending();
  },

  // 点击查看详情
  onViewItem: function(e) {
    var type = e.currentTarget.dataset.type;
    var id = e.currentTarget.dataset.id;
    var title = e.currentTarget.dataset.title;
    if (type == 'article') {
      wx.navigateTo({ url: '/pages/detail/detail?id=' + id });
    } else {
      wx.showModal({ title: '内容详情', content: title, showCancel: false, confirmText: '关闭' });
    }
  },

  // 审核通过
  onAudit: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    var type = e.currentTarget.dataset.type;
    var adminId = getApp().globalData.userInfo.id;
    request.post('/api/admin.php', {
      action: 'audit', admin_id: adminId, id: id, type: type, status: 'approved'
    }).then(function() {
      wx.showToast({ title: '已通过', icon: 'success' });
      that.loadPending();
    });
  },

  // 审核驳回（弹窗填原因）
  onAuditReject: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    var type = e.currentTarget.dataset.type;
    var adminId = getApp().globalData.userInfo.id;
    wx.showModal({
      title: '驳回原因',
      editable: true,
      placeholderText: '请输入驳回原因',
      content: '',
      success: function(r) {
        if (r.confirm && r.content && r.content.trim()) {
          request.post('/api/admin.php', {
            action: 'audit', admin_id: adminId, id: id, type: type, status: 'rejected', reason: r.content.trim()
          }).then(function() {
            wx.showToast({ title: '已驳回', icon: 'success' });
            that.loadPending();
          });
        }
      }
    });
  },

  // 回复反馈
  onReplyFeedback: function(e) {
    var that = this;
    var fid = e.currentTarget.dataset.id;
    var adminId = getApp().globalData.userInfo.id;
    wx.showModal({
      title: '回复反馈',
      editable: true,
      placeholderText: '输入回复内容...',
      content: '',
      success: function(r) {
        if (r.confirm && r.content && r.content.trim()) {
          request.post('/api/admin.php', {
            action: 'reply',
            admin_id: adminId,
            feedback_id: fid,
            reply: r.content.trim()
          }).then(function() {
            wx.showToast({ title: '回复成功', icon: 'success' });
            that.loadFeedback();
          });
        }
      }
    });
  },

  // 文章上下架
  onToggleArticle: function(e) {
    var that = this;
    var aid = e.currentTarget.dataset.id;
    var adminId = getApp().globalData.userInfo.id;
    request.post('/api/admin.php', {
      action: 'toggle_article',
      admin_id: adminId,
      article_id: aid
    }).then(function(res) {
      wx.showToast({ title: res.msg, icon: 'success' });
      that.loadArticles();
    });
  }
});
