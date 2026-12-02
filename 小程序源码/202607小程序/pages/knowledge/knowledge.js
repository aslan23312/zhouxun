var request = require('../../utils/request.js');

Page({
  data: {
    list: [],
    page: 1,
    total: 0,
    loading: false,
    noMore: false,
    keyword: '',    // 搜索关键词（从船舶分类页传入）
    title: '知识',   // 页面标题
    statusBarHeight: 44,
    navHeight: 0
  },

  onLoad: function(opts) {
    this.setData({
      statusBarHeight: getApp().globalData.statusBarHeight,
      navHeight: getApp().globalData.navBarHeight
    });
    if (opts.keyword) {
      this.setData({ keyword: opts.keyword, title: decodeURIComponent(opts.title || '搜索结果') });
    }
    this.getList(1);
  },

  onShow: function() {
    // 从全局变量读取搜索关键词（tabBar 页面通过 switchTab 传参）
    var app = getApp();
    if (app.globalData.searchKeyword) {
      this.setData({
        keyword: app.globalData.searchKeyword,
        title: app.globalData.searchTitle || '搜索结果',
        list: [], page: 1, noMore: false
      });
      this.getList(1);
      app.globalData.searchKeyword = '';
      app.globalData.searchTitle = '';
    }
  },

  onPullDownRefresh: function() {
    this.setData({ list: [], noMore: false });
    this.getList(1);
  },

  onReachBottom: function() {
    if (this.data.noMore || this.data.loading) return;
    this.getList(this.data.page + 1);
  },

  // 跳转在线课程
  goCourse: function() {
    wx.navigateTo({ url: '/pages/course/course' });
  },

  // 点击文章卡片跳转详情
  onArticleTap: function(e) {
    var id = e.currentTarget.dataset.id;
    if (id) wx.navigateTo({ url: '/pages/detail/detail?id=' + id });
  },

  // 搜索
  onSearch: function(e) {
    var kw = e.detail.value.trim();
    this.setData({ keyword: kw, title: kw || '船舶知识', list: [], page: 1, noMore: false });
    if (kw) {
      wx.setNavigationBarTitle({ title: kw });
    } else {
      wx.setNavigationBarTitle({ title: '知识' });
    }
    this.getList(1);
  },

  // 清除搜索
  onClearSearch: function() {
    this.setData({ keyword: '', title: '船舶知识', list: [], page: 1, noMore: false });
    wx.setNavigationBarTitle({ title: '知识' });
    this.getList(1);
  },

  getList: function(p) {
    var that = this;
    if (that.data.loading) return;
    that.setData({ loading: true });

    var params = { page: p, limit: 10 };
    if (that.data.keyword) {
      params.keyword = that.data.keyword;
    } else {
      params.type = 'knowledge';
    }

    request.get('/api/articles.php', params).then(function(res) {
      var list = p == 1 ? res.data.list : that.data.list.concat(res.data.list);
      that.setData({
        list: list, total: res.data.total, page: p,
        loading: false, noMore: list.length >= res.data.total
      });
      wx.stopPullDownRefresh();
    }).catch(function() {
      that.setData({ loading: false });
      wx.stopPullDownRefresh();
    });
  }
});
