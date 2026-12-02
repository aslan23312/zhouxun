var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    view: 'list',      // list/publish/detail/my
    filter: 'ship',
    tradeList: [],
    myTradeList: [],
    currentTrade: null,

    // 发布表单
    pubTitle: '', pubPrice: '', pubImage: '', pubDesc: '',
    catIdx: 0, cats: ['ship', 'equip', 'other'], catTexts: ['船舶', '设备', '其他'],
    editTradeId: 0
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    this.loadTrades();
  },

  goBack: function() {
    if (this.data.view != 'list') { this.setData({ view: 'list' }); return; }
    wx.navigateBack();
  },

  goPublish: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.setData({ view: 'publish' });
  },

  goList: function() { this.setData({ view: 'list' }); },

  // 悬浮圆钮菜单
  onFabTap: function() {
    var that = this;
    wx.showActionSheet({
      itemList: ['发布交易', '我的发布'],
      success: function(res) {
        if (res.tapIndex == 0) that.goPublish();
        else if (res.tapIndex == 1) that.goMy();
      }
    });
  },

  // 我的发布
  goMy: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadMyTrades();
    this.setData({ view: 'my' });
  },

  loadMyTrades: function() {
    var that = this;
    request.get('/api/trades.php', { action: 'my', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ myTradeList: res.data.list });
    });
  },

  // 标记状态（在售/已售/下架）
  onToggleStatus: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    var status = e.currentTarget.dataset.status;
    request.post('/api/trades.php', {
      action: 'status',
      user_id: getApp().globalData.userInfo.id,
      trade_id: id,
      status: status
    }).then(function() {
      wx.showToast({ title: '已更新', icon: 'success' });
      that.loadMyTrades();
    });
  },

  // 编辑交易
  onEditTrade: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.myTradeList.length; i++) {
      if (this.data.myTradeList[i].id == id) {
        var t = this.data.myTradeList[i];
        var catIdx = this.data.cats.indexOf(t.category);
        this.setData({
          view: 'publish', editTradeId: id,
          pubTitle: t.title, pubDesc: t.description, pubPrice: t.price,
          pubImage: t.image || '', catIdx: catIdx >= 0 ? catIdx : 0
        });
        break;
      }
    }
  },

  // 删除交易
  onDeleteTrade: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示', content: '确定删除该交易信息？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/trades.php', {
          action: 'delete', user_id: getApp().globalData.userInfo.id, trade_id: id
        }).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          that.loadMyTrades();
        });
      }
    });
  },

  loadTrades: function() {
    var that = this;
    request.get('/api/trades.php', { action: 'list', category: that.data.filter }).then(function(res) {
      that.setData({ tradeList: res.data.list });
    });
  },

  onFilter: function(e) {
    this.setData({ filter: e.currentTarget.dataset.f });
    this.loadTrades();
  },

  onTradeTap: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    request.get('/api/trades.php', { action: 'detail', id: id }).then(function(res) {
      that.setData({ currentTrade: res.data, view: 'detail' });
    });
  },

  onPubInput: function(e) {
    var d = {};
    d['pub' + e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onCatChg: function(e) {
    this.setData({ catIdx: e.detail.value });
  },

  onPublish: function() {
    var that = this;
    var app = getApp();
    if (!that.data.pubTitle || !that.data.pubDesc) { wx.showToast({ title: '标题和描述不能为空', icon: 'none' }); return; }
    var data = {
      user_id: app.globalData.userInfo.id,
      title: that.data.pubTitle,
      description: that.data.pubDesc,
      price: that.data.pubPrice || 0,
      category: that.data.cats[that.data.catIdx],
      image: that.data.pubImage
    };
    if (that.data.editTradeId > 0) {
      data.action = 'update';
      data.trade_id = that.data.editTradeId;
    } else {
      data.action = 'create';
    }
    request.post('/api/trades.php', data).then(function() {
      wx.showToast({ title: that.data.editTradeId > 0 ? '已更新' : '发布成功', icon: 'success' });
      that.setData({ view: 'list', editTradeId: 0, pubTitle: '', pubPrice: '', pubImage: '', pubDesc: '' });
      that.loadTrades();
    });
  },

  onContactSeller: function() {
    // 跳转作者主页（卖家即发布者），可私信
    var sellerId = this.data.currentTrade.user_id;
    if (sellerId) {
      wx.navigateTo({ url: '/pages/author/author?id=' + sellerId });
    }
  }
});
