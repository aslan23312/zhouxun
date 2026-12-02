var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    keyword: '',
    title: '分类',
    typeFilter: 'all',   // all/news/knowledge/info
    list: [],
    page: 1,
    total: 0,
    loading: false
  },

  onLoad: function(opts) {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      keyword: opts.keyword ? decodeURIComponent(opts.keyword) : '',
      title: opts.title ? decodeURIComponent(opts.title) : '分类'
    });
    this.getList(1);
  },

  goBack: function() { wx.navigateBack(); },

  onPullDownRefresh: function() {
    this.getList(1);
  },

  onReachBottom: function() {
    if (this.data.list.length >= this.data.total) return;
    this.getList(this.data.page + 1);
  },

  onTypeFilter: function(e) {
    this.setData({ typeFilter: e.currentTarget.dataset.t, list: [], page: 1 });
    this.getList(1);
  },

  getList: function(p) {
    var that = this;
    if (that.data.loading) return;
    that.setData({ loading: true });

    var params = { page: p, limit: 10 };
    if (that.data.keyword) {
      params.keyword = that.data.keyword;
    }
    if (that.data.typeFilter != 'all') {
      params.type = that.data.typeFilter;
    }

    request.get('/api/articles.php', params).then(function(res) {
      var list = p == 1 ? res.data.list : that.data.list.concat(res.data.list);
      that.setData({
        list: list, total: res.data.total, page: p, loading: false
      });
      wx.stopPullDownRefresh();
    }).catch(function() {
      that.setData({ loading: false });
      wx.stopPullDownRefresh();
    });
  }
});
