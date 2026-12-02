var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    menuRightGap: 96,
    view: 'list',
    filter: 'model',
    productList: [],
    currentProduct: null,
    cartList: [],
    orderList: [],

    // 下单信息
    receiver: '', phone: '', address: '',
    orderProductId: 0,
    orderFromCart: false,

    // 发布/编辑商品
    pubTitle: '', pubIntro: '', pubPrice: '', pubStock: '', pubCover: '',
    editProductId: 0,
    myProducts: []
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      menuRightGap: app.globalData.menuRightGap
    });
    this.loadProducts();
  },

  goBack: function() {
    if (this.data.view != 'list') { this.setData({ view: 'list' }); return; }
    wx.navigateBack();
  },

  goCart: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadCart();
    this.setData({ view: 'cart' });
  },

  goOrders: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadOrders();
    this.setData({ view: 'orders' });
  },

  // 悬浮圆钮：弹出操作菜单
  onFabTap: function() {
    var that = this;
    wx.showActionSheet({
      itemList: ['发布商品', '我的商品', '购物车', '我的订单'],
      success: function(res) {
        if (res.tapIndex == 0) that.goPublish();
        else if (res.tapIndex == 1) that.goMyProducts();
        else if (res.tapIndex == 2) that.goCart();
        else if (res.tapIndex == 3) that.goOrders();
      }
    });
  },

  // 发布商品
  goPublish: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.setData({ view: 'publish', editProductId: 0, pubTitle: '', pubIntro: '', pubPrice: '', pubStock: '', pubCover: '' });
  },

  // 我的商品（查询）
  goMyProducts: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadMyProducts();
    this.setData({ view: 'myproducts' });
  },

  loadMyProducts: function() {
    var that = this;
    request.get('/api/shop.php', { action: 'my', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ myProducts: res.data.list });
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
    if (!that.data.pubTitle.trim()) { wx.showToast({ title: '请填写商品名称', icon: 'none' }); return; }
    var data = {
      user_id: app.globalData.userInfo.id,
      title: that.data.pubTitle, intro: that.data.pubIntro,
      price: that.data.pubPrice, stock: that.data.pubStock, cover_image: that.data.pubCover
    };
    if (that.data.editProductId > 0) {
      data.action = 'update'; data.product_id = that.data.editProductId;
    } else {
      data.action = 'create';
    }
    request.post('/api/shop.php', data).then(function() {
      wx.showToast({ title: that.data.editProductId > 0 ? '已更新' : '发布成功', icon: 'success' });
      that.setData({ view: 'list' });
      that.loadProducts();
    });
  },

  onEditProduct: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.myProducts.length; i++) {
      if (this.data.myProducts[i].id == id) {
        var p = this.data.myProducts[i];
        this.setData({
          view: 'publish', editProductId: id,
          pubTitle: p.title, pubIntro: p.intro, pubPrice: p.price,
          pubStock: p.stock, pubCover: p.cover_image
        });
        break;
      }
    }
  },

  onDeleteProduct: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示', content: '确定删除该商品？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/shop.php', {
          action: 'delete', user_id: getApp().globalData.userInfo.id, product_id: id
        }).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          that.loadMyProducts();
        });
      }
    });
  },

  loadProducts: function() {
    var that = this;
    request.get('/api/shop.php', { action: 'list', category: that.data.filter }).then(function(res) {
      that.setData({ productList: res.data.list });
    });
  },

  onFilter: function(e) {
    this.setData({ filter: e.currentTarget.dataset.f });
    this.loadProducts();
  },

  onProductTap: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    request.get('/api/shop.php', { action: 'detail', id: id }).then(function(res) {
      that.setData({ currentProduct: res.data, view: 'detail' });
    });
  },

  onAddCart: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    request.post('/api/shop.php', {
      action: 'add_cart',
      user_id: app.globalData.userInfo.id,
      product_id: that.data.currentProduct.id,
      quantity: 1
    }).then(function() {
      wx.showToast({ title: '已加入购物车', icon: 'success' });
    });
  },

  onBuyNow: function() {
    this.setData({
      view: 'order',
      orderProductId: this.data.currentProduct.id,
      orderFromCart: false,
      receiver: '', phone: '', address: ''
    });
  },

  // 购物车结算
  onCheckout: function() {
    this.setData({
      view: 'order',
      orderFromCart: true,
      receiver: '', phone: '', address: ''
    });
  },

  loadCart: function() {
    var that = this;
    request.get('/api/shop.php', { action: 'cart', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ cartList: res.data.list });
    });
  },

  onDelCart: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    request.post('/api/shop.php', {
      action: 'del_cart',
      user_id: getApp().globalData.userInfo.id,
      cart_id: id
    }).then(function() {
      that.loadCart();
    });
  },

  onOrderInput: function(e) {
    var d = {};
    d[e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onSubmitOrder: function() {
    var that = this;
    var app = getApp();
    if (!that.data.receiver || !that.data.phone || !that.data.address) {
      wx.showToast({ title: '请填写完整收货信息', icon: 'none' }); return;
    }

    var orderInfo = {
      user_id: app.globalData.userInfo.id,
      receiver: that.data.receiver,
      phone: that.data.phone,
      address: that.data.address
    };

    // 购物车结算：为购物车所有商品下单
    if (that.data.orderFromCart) {
      var items = that.data.cartList;
      if (items.length == 0) { wx.showToast({ title: '购物车为空', icon: 'none' }); return; }
      var done = 0;
      items.forEach(function(item) {
        var d = Object.assign({}, orderInfo, { action: 'order', product_id: item.product_id, quantity: item.quantity });
        request.post('/api/shop.php', d).then(function() {
          done++;
          if (done >= items.length) {
            wx.showToast({ title: '下单成功', icon: 'success' });
            that.setData({ view: 'list', cartList: [] });
            that.loadOrders();
          }
        });
      });
      return;
    }

    // 立即购买
    request.post('/api/shop.php', Object.assign({}, orderInfo, {
      action: 'order',
      product_id: that.data.orderProductId,
      quantity: 1
    })).then(function() {
      wx.showToast({ title: '下单成功', icon: 'success' });
      that.setData({ view: 'list' });
      that.loadOrders();
    });
  },

  loadOrders: function() {
    var that = this;
    request.get('/api/shop.php', { action: 'orders', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ orderList: res.data.list });
    });
  }
});
