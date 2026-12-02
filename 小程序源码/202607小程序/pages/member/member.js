var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    plans: [],
    planIdx: 0,
    isMember: false,
    expire: '',
    points: 0
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    this.loadPlans();
    this.loadStatus();
  },

  goBack: function() { wx.navigateBack(); },

  loadPlans: function() {
    var that = this;
    request.get('/api/member.php', { action: 'plans' }).then(function(res) {
      that.setData({ plans: res.data.list });
    });
  },

  loadStatus: function() {
    var that = this;
    var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    if (!uid) return;
    request.get('/api/member.php', { action: 'status', user_id: uid }).then(function(res) {
      that.setData({ isMember: res.data.is_member, expire: res.data.expire, points: res.data.points });
    });
  },

  onSelectPlan: function(e) {
    this.setData({ planIdx: e.currentTarget.dataset.idx });
  },

  onBuy: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    var plan = that.data.plans[that.data.planIdx];
    if (!plan) return;
    wx.showModal({
      title: '确认购买',
      content: plan.name + ' ¥' + plan.price + '（模拟支付）',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/member.php', {
          action: 'buy',
          user_id: app.globalData.userInfo.id,
          plan_id: plan.id
        }).then(function(res) {
          wx.showToast({ title: '开通成功', icon: 'success' });
          that.loadStatus();
        });
      }
    });
  },

  onRedeem: function(e) {
    var that = this;
    var days = parseInt(e.currentTarget.dataset.days);
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    request.post('/api/member.php', {
      action: 'redeem',
      user_id: app.globalData.userInfo.id,
      days: days
    }).then(function() {
      wx.showToast({ title: '兑换成功', icon: 'success' });
      that.loadStatus();
    });
  }
});
