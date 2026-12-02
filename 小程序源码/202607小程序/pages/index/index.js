var request = require('../../utils/request.js');

Page({
  data: {
    banners: [],    // 轮播数据（前4条新闻）
    list: [],
    page: 1,
    total: 0,
    loading: false,
    noMore: false,
    keyword: '',    // 搜索关键词
    statusBarHeight: 44,
    navHeight: 0,
    showGuide: false,
    guideStep: 0,
    showPrivacy: false,
    recommend: []   // 猜你喜欢
  },

  onLoad: function() {
    this.setData({
      statusBarHeight: getApp().globalData.statusBarHeight,
      navHeight: getApp().globalData.navBarHeight
    });
    this.getBanners();
    this.getList(1);
    this.getRecommend();
    this.checkPrivacy();
  },

  // 跳转工具箱
  goTools: function() {
    wx.navigateTo({ url: '/pages/tools/tools' });
  },

  // 猜你喜欢
  getRecommend: function() {
    var that = this;
    var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    request.get('/api/recommend.php', { user_id: uid, limit: 6 }).then(function(res) {
      that.setData({ recommend: res.data.list });
    });
  },

  // 隐私授权
  checkPrivacy: function() {
    var agreed = wx.getStorageSync('privacyAgreed');
    if (!agreed) {
      this.setData({ showPrivacy: true });
    } else {
      this.checkGuide();
    }
  },

  agreePrivacy: function() {
    wx.setStorageSync('privacyAgreed', true);
    this.setData({ showPrivacy: false });
    this.checkGuide();
  },

  refusePrivacy: function() {
    wx.showModal({
      title: '提示',
      content: '需同意隐私政策后才能使用本小程序',
      showCancel: false,
      confirmText: '知道了'
    });
  },

  // 新用户引导
  checkGuide: function() {
    var seen = wx.getStorageSync('hasSeenGuide');
    if (!seen) {
      this.setData({ showGuide: true, guideStep: 0 });
    }
  },

  guideNext: function() {
    var step = this.data.guideStep;
    if (step >= 2) {
      this.finishGuide();
    } else {
      this.setData({ guideStep: step + 1 });
    }
  },

  guideSkip: function() {
    this.finishGuide();
  },

  finishGuide: function() {
    wx.setStorageSync('hasSeenGuide', true);
    this.setData({ showGuide: false });
  },

  onPullDownRefresh: function() {
    this.setData({ banners: [], list: [], noMore: false });
    this.getBanners();
    this.getList(1);
  },

  onReachBottom: function() {
    if (this.data.noMore || this.data.loading) return;
    this.getList(this.data.page + 1);
  },

  // 取前4条当轮播
  getBanners: function() {
    var that = this;
    request.get('/api/articles.php', { type: 'news', limit: 4 }).then(function(res) {
      that.setData({ banners: res.data.list });
    });
  },

  getList: function(p) {
    var that = this;
    if (that.data.loading) return;
    that.setData({ loading: true });

    var params = { page: p, limit: 10 };
    if (that.data.keyword) {
      params.keyword = that.data.keyword;
    } else {
      params.type = 'news';
      params.offset = 4;  // 跳过轮播的前4条，避免与轮播重复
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
  },

  // 搜索
  onSearch: function(e) {
    var kw = e.detail.value.trim();
    this.setData({ keyword: kw, banners: [], list: [], page: 1, noMore: false });
    if (!kw) {
      // 清空搜索时，重新加载轮播和列表
      this.getBanners();
    }
    this.getList(1);
  },

  // 清除搜索
  onClearSearch: function() {
    this.setData({ keyword: '', banners: [], list: [], page: 1, noMore: false });
    this.getBanners();
    this.getList(1);
  },

  onBannerTap: function(e) {
    wx.navigateTo({ url: '/pages/detail/detail?id=' + e.currentTarget.dataset.id });
  }
});
