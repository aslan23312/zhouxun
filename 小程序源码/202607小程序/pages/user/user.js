var request = require('../../utils/request.js');

Page({
  data: {
    action: '',
    tab: 'published',
    isLogin: false,
    userInfo: null,
    avatarPath: '',     // 本地头像路径
    statusBarHeight: 44,
    navHeight: 0,

    // 登录
    loginName: '', loginPwd: '',

    // 注册
    regName: '', regPwd: '', regPwd2: '', regGender: 'other',
    regEmail: '', regPhone: '', regAddr: '', regBirth: '',
    genderIdx: 2, genders: ['male','female','other'], genderTexts: ['男','女','其他'],

    // 发布
    pubTitle: '', pubContent: '', pubType: 'news', pubCover: '',
    typeIdx: 0, types: ['news','knowledge','info'], typeTexts: ['新闻','知识','资讯'],
    editId: 0,

    // 发布的文章
    myArticles: [], myPage: 1, myTotal: 0,

    // 收藏
    favList: [], favPage: 1, favTotal: 0,

    // 历史
    history: [],

    // 消息
    notices: [], noticeTotal: 0,
    noticeFilter: 'all',   // 通知分类：all/like/comment
    noticeDnd: false,      // 免打扰

    // 私信
    conversations: [],
    showChat: false,
    chatPartnerId: 0,
    chatPartnerName: '',
    chatList: [],
    chatText: '',

    // 统计
    statPub: 0, statFav: 0, statHis: 0,

    // 签到
    showSign: false,
    signedToday: false,
    signContinuous: 0,
    signPoints: 0,
    signMonthList: [],

    // 成就
    achievements: [],

    // 业务消息反馈
    bizMessages: []
  },

  onLoad: function(opts) {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      isLogin: app.globalData.isLoggedIn,
      userInfo: app.globalData.userInfo
    });

    // 读取本地头像
    var av = wx.getStorageSync('userAvatar') || '';
    this.setData({ avatarPath: av });

    // 读取免打扰设置
    var dnd = wx.getStorageSync('noticeDnd') || false;
    this.setData({ noticeDnd: dnd });

    if (opts.action == 'publish' && app.globalData.isLoggedIn) {
      this.setData({ action: 'publish' });
      if (opts.editId) {
        this.setData({
          pubTitle: decodeURIComponent(opts.title || ''), pubContent: decodeURIComponent(opts.content || ''),
          pubType: opts.type || 'news', pubCover: decodeURIComponent(opts.cover_image || ''),
          typeIdx: opts.type == 'knowledge' ? 1 : (opts.type == 'info' ? 2 : 0), editId: parseInt(opts.editId)
        });
        wx.setNavigationBarTitle({ title: '编辑文章' });
      }
    }
    if (opts.action == 'login' && !app.globalData.isLoggedIn) this.setData({ action: 'login' });
    if (opts.action == 'register') this.setData({ action: 'register' });
  },

  onShow: function() {
    var app = getApp();
    this.setData({ isLogin: app.globalData.isLoggedIn, userInfo: app.globalData.userInfo });
    if (app.globalData.isLoggedIn) {
      this.loadStats();
      this.loadTabData();
      this.loadSignStatus();
      this.loadBizMessages();
      this.loadCertStatus();
    }
  },

  // 刷新认证状态（同步头像蓝V标识）
  loadCertStatus: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.userInfo) return;
    request.get('/api/certify.php', { user_id: app.globalData.userInfo.id }).then(function(res) {
      var u = that.data.userInfo;
      if (u && u.is_certified != res.data.is_certified) {
        u.is_certified = res.data.is_certified;
        that.setData({ userInfo: u });
        app.setUserInfo(u);
      }
    });
  },

  // ========== 业务消息反馈 ==========
  loadBizMessages: function() {
    var that = this;
    var uid = getApp().globalData.userInfo.id;
    var msgs = [
      { id: 'shop', icon: '🛒', name: '商城', desc: '暂无订单', url: '/pages/shop/shop' },
      { id: 'trade', icon: '🔄', name: '二手交易', desc: '暂无发布', url: '/pages/trade/trade' },
      { id: 'job', icon: '💼', name: '招聘', desc: '暂无投递', url: '/pages/job/job' },
      { id: 'service', icon: '🛠️', name: '服务', desc: '暂无预约', url: '/pages/service/service' }
    ];

    // 商城订单状态
    request.get('/api/shop.php', { action: 'orders', user_id: uid }).then(function(res) {
      var list = res.data.list;
      if (list.length > 0) {
        var s = list[0].status;
        msgs[0].desc = s == 'pending' ? '订单待发货' : (s == 'shipped' ? '订单已发货' : '订单已完成');
      }
      that.setData({ bizMessages: msgs });
    });

    // 二手交易状态
    request.get('/api/trades.php', { action: 'my', user_id: uid }).then(function(res) {
      var list = res.data.list;
      if (list.length > 0) {
        var s = list[0].status;
        msgs[1].desc = s == 'onsale' ? '发布在售中' : (s == 'sold' ? '发布已售出' : '发布已下架');
      }
      that.setData({ bizMessages: msgs });
    });

    // 招聘投递状态
    request.get('/api/jobs.php', { action: 'applications', user_id: uid }).then(function(res) {
      var list = res.data.list;
      if (list.length > 0) {
        var s = list[0].status;
        msgs[2].desc = s == 'pending' ? '投递待查看' : (s == 'viewed' ? '简历已查看' : '面试邀请中');
      }
      that.setData({ bizMessages: msgs });
    });

    // 服务预约状态
    request.get('/api/service.php', { action: 'orders', user_id: uid }).then(function(res) {
      var list = res.data.list;
      if (list.length > 0) {
        var s = list[0].status;
        msgs[3].desc = s == 'pending' ? '预约待确认' : (s == 'confirmed' ? '预约已确认' : '预约已完成');
      }
      that.setData({ bizMessages: msgs });
    });
  },

  // ========== 签到 ==========
  loadSignStatus: function() {
    var that = this;
    request.get('/api/sign.php', { user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({
        signedToday: res.data.signed_today,
        signContinuous: res.data.continuous,
        signPoints: res.data.points,
        signMonthList: res.data.month_list
      });
      that.loadAchievements();
    });
  },

  // 成就计算（基于已有统计 + 签到 + 积分数据）
  loadAchievements: function() {
    var d = this.data;
    var list = [
      { id: 'join',     name: '新手上路', icon: '🚀', desc: '加入平台',            unlocked: true },
      { id: 'firstpub', name: '首篇发布', icon: '📝', desc: '发布第一篇文章',      unlocked: d.statPub >= 1 },
      { id: 'creator',  name: '创作达人', icon: '✍️', desc: '发布 5 篇文章',       unlocked: d.statPub >= 5 },
      { id: 'fav',      name: '收藏达人', icon: '⭐', desc: '收藏 5 篇文章',       unlocked: d.statFav >= 5 },
      { id: 'sign3',    name: '签到新手', icon: '🔥', desc: '连续签到 3 天',       unlocked: d.signContinuous >= 3 },
      { id: 'sign7',    name: '签到王者', icon: '🏆', desc: '连续签到 7 天',       unlocked: d.signContinuous >= 7 },
      { id: 'points',   name: '积分达人', icon: '💎', desc: '积分达到 100',        unlocked: d.signPoints >= 100 }
    ];
    this.setData({ achievements: list });
  },

  onOpenSign: function() {
    this.setData({ showSign: true });
    this.loadSignStatus();
  },

  onCloseSign: function() {
    this.setData({ showSign: false });
  },

  onDoSign: function() {
    var that = this;
    if (that.data.signedToday) { wx.showToast({ title: '今天已签到', icon: 'none' }); return; }
    request.post('/api/sign.php', { user_id: getApp().globalData.userInfo.id }).then(function(res) {
      var msg = '签到成功 +' + res.data.points + '积分';
      if (res.data.is_lucky) msg = '🎉 彩蛋！+' + res.data.points + '积分';
      wx.showToast({ title: msg, icon: 'none' });
      that.loadSignStatus();
    });
  },

  // 换头像
  onChangeAvatar: function() {
    var that = this;
    wx.chooseImage({
      count: 1,
      sizeType: ['compressed'],
      sourceType: ['album', 'camera'],
      success: function(res) {
        var path = res.tempFilePaths[0];
        that.setData({ avatarPath: path });
        wx.setStorageSync('userAvatar', path);
        wx.showToast({ title: '头像已更新', icon: 'success' });
      }
    });
  },

  // 改用户名
  onChangeName: function() {
    var that = this;
    wx.showModal({
      title: '修改用户名',
      editable: true,
      placeholderText: '输入新用户名',
      content: that.data.userInfo.username,
      success: function(r) {
        if (r.confirm && r.content && r.content != that.data.userInfo.username) {
          request.post('/api/user_update.php', {
            user_id: that.data.userInfo.id,
            username: r.content
          }).then(function(res) {
            var u = that.data.userInfo;
            u.username = res.data.username;
            getApp().setUserInfo(u);
            that.setData({ userInfo: u });
            wx.showToast({ title: '用户名已更新', icon: 'success' });
          });
        }
      }
    });
  },

  // 加载统计数据
  loadStats: function() {
    var app = getApp();
    if (!app.globalData.userInfo) return;
    var uid = app.globalData.userInfo.id;
    var that = this;

    request.get('/api/articles.php', { author_id: uid, limit: 1 }).then(function(res) {
      that.setData({ statPub: res.data.total });
    });
    request.get('/api/favorite.php', { user_id: uid, limit: 1 }).then(function(res) {
      that.setData({ statFav: res.data.total });
    });
    var his = wx.getStorageSync('browseHistory') || [];
    that.setData({ statHis: his.length });
  },

  // 加载浏览历史
  loadHistory: function() {
    var his = wx.getStorageSync('browseHistory') || [];
    this.setData({ history: his.slice(0, 50), statHis: his.length });
  },

  // 切换tab
  switchTab: function(e) {
    var t = e.currentTarget.dataset.tab;
    this.setData({ tab: t });
    this.loadTabData();
  },

  loadTabData: function() {
    var app = getApp();
    if (!app.globalData.userInfo) return;
    var uid = app.globalData.userInfo.id;
    var tab = this.data.tab;

    if (tab == 'published') this.loadMyArticles(1);
    else if (tab == 'favorites') this.loadFavs(1);
    else if (tab == 'history') this.loadHistory();
    else if (tab == 'msgs') this.loadConversations();
    else if (tab == 'notices') this.loadNotices();
  },

  loadMyArticles: function(p) {
    var that = this;
    var uid = getApp().globalData.userInfo.id;
    request.get('/api/articles.php', { author_id: uid, page: p, limit: 10, show_all: 1 }).then(function(res) {
      var list = p == 1 ? res.data.list : that.data.myArticles.concat(res.data.list);
      that.setData({ myArticles: list, myPage: p, myTotal: res.data.total });
    });
  },

  loadFavs: function(p) {
    var that = this;
    request.get('/api/favorite.php', { user_id: getApp().globalData.userInfo.id, page: p, limit: 10 }).then(function(res) {
      var list = p == 1 ? res.data.list : that.data.favList.concat(res.data.list);
      that.setData({ favList: list, favPage: p, favTotal: res.data.total });
    });
  },

  loadNotices: function() {
    var that = this;
    request.get('/api/notifications.php', { user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ notices: res.data.list, noticeTotal: res.data.total });
    });
  },

  // 通知分类切换
  onNoticeFilter: function(e) {
    this.setData({ noticeFilter: e.currentTarget.dataset.f });
  },

  // 免打扰切换
  onToggleDnd: function() {
    var dnd = !this.data.noticeDnd;
    wx.setStorageSync('noticeDnd', dnd);
    this.setData({ noticeDnd: dnd });
    wx.showToast({ title: dnd ? '已开启免打扰' : '已关闭免打扰', icon: 'none' });
  },

  // ========== 私信 ==========

  // 加载会话列表
  loadConversations: function() {
    var that = this;
    var uid = getApp().globalData.userInfo.id;
    request.get('/api/messages.php', { action: 'conversations', user_id: uid }).then(function(res) {
      that.setData({ conversations: res.data.list });
    });
  },

  // 打开对话
  onOpenChat: function(e) {
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }
    this.setData({
      showChat: true,
      chatPartnerId: parseInt(e.currentTarget.dataset.id),
      chatPartnerName: e.currentTarget.dataset.name
    });
    this.loadChat();
  },

  // 关闭对话
  onCloseChat: function() {
    this.setData({ showChat: false });
    // 刷新会话列表（更新已读状态）
    this.loadConversations();
  },

  // 加载聊天记录
  loadChat: function() {
    var that = this;
    request.get('/api/messages.php', {
      user_a: getApp().globalData.userInfo.id,
      user_b: that.data.chatPartnerId
    }).then(function(res) {
      that.setData({ chatList: res.data.list });
      setTimeout(function() { that.setData({ chatScrollTop: 99999 }); }, 200);
    });
  },

  // 输入消息
  onChatInput: function(e) {
    this.setData({ chatText: e.detail.value });
  },

  // 发送消息
  onSendMsg: function() {
    var that = this;
    var txt = that.data.chatText.trim();
    if (!txt) return;

    request.post('/api/messages.php', {
      sender_id: getApp().globalData.userInfo.id,
      receiver_id: that.data.chatPartnerId,
      content: txt
    }).then(function() {
      that.setData({ chatText: '' });
      that.loadChat();
    });
  },

  // ========== 登录/注册 ==========
  goPanel: function(e) { this.setData({ action: e.currentTarget.dataset.p }); },
  goHome: function() { this.setData({ action: '' }); },

  onLoginName: function(e) { this.setData({ loginName: e.detail.value }); },
  onLoginPwd: function(e) { this.setData({ loginPwd: e.detail.value }); },

  // 管理员登录（自动填充账号）
  fillAdmin: function() {
    this.setData({ loginName: 'admin', loginPwd: '123456' });
    wx.showToast({ title: '已填充管理员账号', icon: 'none' });
  },

  doLogin: function() {
    var that = this;
    if (!that.data.loginName || !that.data.loginPwd) { wx.showToast({ title:'请输入用户名和密码', icon:'none' }); return; }
    request.post('/api/login.php', { username: that.data.loginName, password: that.data.loginPwd }, true).then(function(res) {
      getApp().setUserInfo(res.data);
      that.setData({ isLogin:true, userInfo:res.data, action:'' });
      that.loadStats(); that.loadHistory(); that.loadTabData();
      wx.showToast({ title:'登录成功', icon:'success' });
    }).catch(function(){});
  },

  onRegInput: function(e) { var d={}; d['reg'+e.currentTarget.dataset.field]=e.detail.value; this.setData(d); },
  onRegBirth: function(e) { this.setData({ regBirth:e.detail.value }); },
  onGenderChg: function(e) { var i=e.detail.value; this.setData({ genderIdx:i, regGender:this.data.genders[i] }); },

  doRegister: function() {
    var that = this;
    if (!that.data.regName || !that.data.regPwd) { wx.showToast({ title:'用户名密码不能为空', icon:'none' }); return; }
    if (that.data.regPwd != that.data.regPwd2) { wx.showToast({ title:'两次密码不一致', icon:'none' }); return; }
    if (that.data.regPwd.length < 6) { wx.showToast({ title:'密码至少6位', icon:'none' }); return; }
    request.post('/api/register.php', {
      username:that.data.regName, password:that.data.regPwd, gender:that.data.regGender,
      email:that.data.regEmail, phone:that.data.regPhone, address:that.data.regAddr, birthdate:that.data.regBirth
    }, true).then(function() {
      wx.showToast({ title:'注册成功', icon:'success' });
      that.setData({ action:'login', loginName:that.data.regName, loginPwd:'' });
    }).catch(function(){});
  },

  onPubInput: function(e) { var d={}; d['pub'+e.currentTarget.dataset.field]=e.detail.value; this.setData(d); },
  onTypeChg: function(e) { var i=e.detail.value; this.setData({ typeIdx:i, pubType:this.data.types[i] }); },

  doPublish: function() {
    var that=this, app=getApp();
    if (!that.data.pubTitle || !that.data.pubContent) { wx.showToast({ title:'标题内容不能为空', icon:'none' }); return; }
    var url, data;
    if (that.data.editId > 0) {
      url='/api/article.php?action=update&id='+that.data.editId;
      data={ title:that.data.pubTitle, content:that.data.pubContent, type:that.data.pubType, cover_image:that.data.pubCover };
    } else {
      url='/api/article.php';
      data={ title:that.data.pubTitle, content:that.data.pubContent, type:that.data.pubType, cover_image:that.data.pubCover, author_id:app.globalData.userInfo.id };
    }
    request.post(url, data, true).then(function() {
      wx.showToast({ title:that.data.editId>0?'更新成功':'发布成功', icon:'success' });
      that.setData({ pubTitle:'',pubContent:'',pubCover:'',typeIdx:0,editId:0,action:'' });
      that.loadTabData(); that.loadStats();
    }).catch(function(){});
  },

  // 管理后台
  goAdmin: function() {
    wx.navigateTo({ url: '/pages/admin/admin' });
  },

  // 会员中心
  goMember: function() {
    wx.navigateTo({ url: '/pages/member/member' });
  },

  // 官方认证
  goCertify: function() {
    wx.navigateTo({ url: '/pages/certify/certify' });
  },

  // 业务消息跳转
  goBiz: function(e) {
    var url = e.currentTarget.dataset.url;
    if (url) wx.navigateTo({ url: url });
  },

  // 意见反馈
  doFeedback: function() {
    var that = this;
    wx.showModal({
      title: '意见反馈',
      editable: true,
      placeholderText: '请输入您的建议或遇到的问题...',
      content: '',
      confirmText: '提交',
      success: function(r) {
        if (r.confirm && r.content && r.content.trim()) {
          request.post('/api/feedback.php', {
            user_id: getApp().globalData.userInfo.id,
            content: r.content.trim(),
            type: 'suggestion'
          }).then(function() {
            wx.showToast({ title: '感谢您的反馈', icon: 'success' });
          });
        }
      }
    });
  },

  // 切换账号
  doSwitchAccount: function() {
    var that = this;
    wx.showModal({
      title: '切换账号',
      content: '将退出当前账号并返回登录页',
      success: function(r) {
        if (r.confirm) {
          getApp().clearUserInfo();
          that.setData({ isLogin: false, userInfo: null, action: 'login', tab: 'published', loginName: '', loginPwd: '' });
        }
      }
    });
  },

  doLogout: function() {
    var that = this;
    wx.showModal({
      title: '退出账号',
      content: '确定退出当前账号？',
      success: function(r) {
        if (r.confirm) {
          getApp().clearUserInfo();
          that.setData({ isLogin: false, userInfo: null, tab: 'published' });
        }
      }
    });
  },

  onNoticeTap: function(e) {
    var id = e.currentTarget.dataset.id;
    if (id) wx.navigateTo({ url:'/pages/detail/detail?id='+id });
  },

  clearHistory: function() {
    var that=this;
    wx.showModal({ title:'提示', content:'清除全部浏览记录？', success:function(r) {
      if (r.confirm) { wx.removeStorageSync('browseHistory'); that.loadHistory(); }
    }});
  }
});
