App({

  globalData: {
    baseURL: 'http://192.168.0.117',
    userInfo: null,
    isLoggedIn: false,
    statusBarHeight: 44,    // Mate 60 Pro 默认状态栏高度
    navBarHeight: 88,       // 状态栏 + 导航栏
    screenHeight: 926,      // 逻辑像素高
    screenWidth: 428,       // 逻辑像素宽
    isNotch: true,          // 是否有刘海/挖孔
    searchKeyword: '',      // 知识页搜索关键词（跨 tab 传参）
    searchTitle: '',        // 知识页搜索标题
    menuRightGap: 96        // 右侧内容避让胶囊按钮的距离(px)，默认96
  },

  onLaunch: function() {
    // 获取设备信息
    var sys = wx.getSystemInfoSync();
    if (sys) {
      this.globalData.statusBarHeight = sys.statusBarHeight || 44;
      this.globalData.screenHeight = sys.screenHeight || 926;
      this.globalData.screenWidth = sys.screenWidth || 428;
      this.globalData.isNotch = sys.statusBarHeight > 30;
      // navBarHeight ≈ statusBar + 44（WeChat 标准导航栏高度）
      this.globalData.navBarHeight = this.globalData.statusBarHeight + 44;

      // 获取胶囊按钮位置，精确计算导航栏高度与右侧避让距离
      try {
        var menu = wx.getMenuButtonBoundingClientRect();
        if (menu && menu.left) {
          // 右侧内容右边缘应位于胶囊按钮左边缘左侧
          this.globalData.menuRightGap = sys.windowWidth - menu.left + 10;
          // 用胶囊按钮底部 + 间距 作为更准确的导航栏高度（内容与胶囊按钮对齐）
          this.globalData.navBarHeight = menu.bottom + 6;
          // 导航栏内容顶部 = 胶囊按钮顶部上方 4px（比 statusBarHeight 更准确，避免返回键偏高）
          this.globalData.statusBarHeight = menu.top - 4;
        }
      } catch (e) {}
    }

    var u = wx.getStorageSync('userInfo');
    if (u) {
      this.globalData.userInfo = u;
      this.globalData.isLoggedIn = true;
    }
  },

  checkLogin: function() {
    if (!this.globalData.isLoggedIn) {
      wx.navigateTo({ url: '/pages/user/user?action=login' });
      return false;
    }
    return true;
  },

  setUserInfo: function(user) {
    this.globalData.userInfo = user;
    this.globalData.isLoggedIn = true;
    wx.setStorageSync('userInfo', user);
  },

  clearUserInfo: function() {
    this.globalData.userInfo = null;
    this.globalData.isLoggedIn = false;
    wx.removeStorageSync('userInfo');
  }
});
