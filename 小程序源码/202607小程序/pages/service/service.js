var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    menuRightGap: 96,
    view: 'list',
    filter: 'repair',
    svcList: [],
    currentSvc: null,
    orderList: [],
    bookTime: '', bookContact: '', bookShip: '',

    // 发布/编辑服务
    pubName: '', pubProvider: '', pubPrice: '', pubScope: '', pubDesc: '',
    editSvcId: 0,
    mySvcs: []
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      menuRightGap: app.globalData.menuRightGap
    });
    this.loadSvc();
  },

  goBack: function() {
    if (this.data.view != 'list') { this.setData({ view: 'list' }); return; }
    wx.navigateBack();
  },

  goOrders: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadOrders();
    this.setData({ view: 'orders' });
  },

  // 悬浮圆钮菜单
  onFabTap: function() {
    var that = this;
    wx.showActionSheet({
      itemList: ['发布服务', '我的服务', '我的预约'],
      success: function(res) {
        if (res.tapIndex == 0) that.goPublish();
        else if (res.tapIndex == 1) that.goMySvcs();
        else if (res.tapIndex == 2) that.goOrders();
      }
    });
  },

  // 发布服务（需认证）
  goPublish: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    request.get('/api/certify.php', { user_id: app.globalData.userInfo.id }).then(function(res) {
      if (res.data.is_certified != 1) {
        wx.showModal({
          title: '需官方认证', content: '发布服务需先完成官方公司认证', confirmText: '去认证',
          success: function(r) { if (r.confirm) wx.navigateTo({ url: '/pages/certify/certify' }); }
        });
        return;
      }
      that.setData({ view: 'publish', editSvcId: 0, pubName: '', pubProvider: '', pubPrice: '', pubScope: '', pubDesc: '' });
    });
  },

  // 我的服务（查询）
  goMySvcs: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadMySvcs();
    this.setData({ view: 'mysvcs' });
  },

  loadMySvcs: function() {
    var that = this;
    request.get('/api/service.php', { action: 'my', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ mySvcs: res.data.list });
    });
  },

  onPubInput: function(e) {
    var d = {};
    d['pub' + e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onPublish: function() {
    var that = this;
    var app = getApp();
    if (!that.data.pubName.trim()) { wx.showToast({ title: '请填写服务名称', icon: 'none' }); return; }
    var data = {
      user_id: app.globalData.userInfo.id,
      name: that.data.pubName, provider: that.data.pubProvider,
      price: that.data.pubPrice, scope: that.data.pubScope, description: that.data.pubDesc
    };
    if (that.data.editSvcId > 0) {
      data.action = 'update'; data.service_id = that.data.editSvcId;
    } else {
      data.action = 'create';
    }
    request.post('/api/service.php', data).then(function() {
      wx.showToast({ title: that.data.editSvcId > 0 ? '已更新' : '发布成功', icon: 'success' });
      that.setData({ view: 'list' });
      that.loadSvc();
    });
  },

  onEditSvc: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.mySvcs.length; i++) {
      if (this.data.mySvcs[i].id == id) {
        var s = this.data.mySvcs[i];
        this.setData({
          view: 'publish', editSvcId: id,
          pubName: s.name, pubProvider: s.provider, pubPrice: s.price,
          pubScope: s.scope, pubDesc: s.description
        });
        break;
      }
    }
  },

  onDeleteSvc: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示', content: '确定删除该服务？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/service.php', {
          action: 'delete', user_id: getApp().globalData.userInfo.id, service_id: id
        }).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          that.loadMySvcs();
        });
      }
    });
  },

  loadSvc: function() {
    var that = this;
    request.get('/api/service.php', { action: 'list', category: that.data.filter }).then(function(res) {
      that.setData({ svcList: res.data.list });
    });
  },

  onFilter: function(e) {
    this.setData({ filter: e.currentTarget.dataset.f });
    this.loadSvc();
  },

  onSvcTap: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    request.get('/api/service.php', { action: 'detail', id: id }).then(function(res) {
      that.setData({ currentSvc: res.data, view: 'detail' });
    });
  },

  goBook: function() {
    this.setData({ view: 'book', bookTime: '', bookContact: '', bookShip: '' });
  },

  onBookInput: function(e) {
    var d = {};
    d[e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onSubmitBook: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    if (!that.data.bookTime || !that.data.bookContact) {
      wx.showToast({ title: '请填写时间和联系方式', icon: 'none' }); return;
    }
    request.post('/api/service.php', {
      user_id: app.globalData.userInfo.id,
      service_id: that.data.currentSvc.id,
      time: that.data.bookTime,
      contact: that.data.bookContact,
      ship_info: that.data.bookShip
    }).then(function() {
      wx.showToast({ title: '预约成功', icon: 'success' });
      that.setData({ view: 'list' });
    });
  },

  loadOrders: function() {
    var that = this;
    request.get('/api/service.php', { action: 'orders', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ orderList: res.data.list });
    });
  },

  // 取消预约
  onCancelOrder: function(e) {
    var that = this;
    var oid = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示',
      content: '确定取消该预约吗？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/service.php', {
          action: 'cancel',
          user_id: getApp().globalData.userInfo.id,
          order_id: oid
        }).then(function() {
          wx.showToast({ title: '已取消', icon: 'success' });
          that.loadOrders();
        });
      }
    });
  }
});
