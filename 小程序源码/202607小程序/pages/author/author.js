var request = require('../../utils/request.js');

Page({
  data: {
    authorId: 0,
    author: null,
    authorAvatar: '',
    tab: 'articles',
    articles: [],
    comments: [],
    currentUserId: 0,
    currentUserName: '',
    isSelf: false,
    statusBarHeight: 44,
    navHeight: 0,

    // 私信
    showChat: false,
    chatList: [],
    chatText: '',
    chatScrollTop: 0
  },

  // 返回
  goBack: function() { wx.navigateBack(); },

  onLoad: function(opts) {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    var uid = (app.globalData.userInfo && app.globalData.userInfo.id) ? app.globalData.userInfo.id : 0;
    var uname = (app.globalData.userInfo && app.globalData.userInfo.username) ? app.globalData.userInfo.username : '';
    this.setData({ authorId: parseInt(opts.id) || 0, currentUserId: uid, currentUserName: uname });
    if (!this.data.authorId) return;

    this.loadAuthor();
    this.loadArticles();
  },

  // 加载作者信息
  loadAuthor: function() {
    var that = this;
    request.get('/api/user_profile.php', { id: that.data.authorId }).then(function(res) {
      that.setData({ author: res.data, isSelf: res.data.id == that.data.currentUserId });
      wx.setNavigationBarTitle({ title: res.data.username + ' 的主页' });
      // 尝试读取头像（和其他用户头像 key 冲突，仅本机有效，仅作展示用）
      // 此处默认用文字头像
    });
  },

  // 加载作者文章
  loadArticles: function() {
    var that = this;
    request.get('/api/articles.php', { author_id: that.data.authorId, limit: 50 }).then(function(res) {
      that.setData({ articles: res.data.list });
    });
  },

  // 加载作者评论
  loadComments: function() {
    var that = this;
    if (that.data.comments.length > 0) return;  // 已加载则缓存
    request.get('/api/comment.php', { user_id: that.data.authorId, limit: 50 }).then(function(res) {
      that.setData({ comments: res.data.list });
    });
  },

  // 切换Tab
  switchTab: function(e) {
    var t = e.currentTarget.dataset.tab;
    this.setData({ tab: t });
    if (t == 'comments') this.loadComments();
    if (t == 'articles' && this.data.articles.length == 0) this.loadArticles();
  },

  // 点击评论 → 跳转到对应文章
  onCommentTap: function(e) {
    var id = e.currentTarget.dataset.id;
    if (id) wx.navigateTo({ url: '/pages/detail/detail?id=' + id });
  },

  // 打开私信
  onStartChat: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }
    this.setData({ showChat: true });
    this.loadChat();
  },

  // 关闭私信
  onCloseChat: function() {
    this.setData({ showChat: false });
  },

  // 加载聊天记录
  loadChat: function() {
    var that = this;
    request.get('/api/messages.php', {
      user_a: that.data.currentUserId,
      user_b: that.data.authorId
    }).then(function(res) {
      that.setData({ chatList: res.data.list });
      // 滚动到底部
      setTimeout(function() {
        that.setData({ chatScrollTop: 99999 });
      }, 200);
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
      sender_id: that.data.currentUserId,
      receiver_id: that.data.authorId,
      content: txt
    }).then(function() {
      that.setData({ chatText: '' });
      that.loadChat();
    });
  }
});
