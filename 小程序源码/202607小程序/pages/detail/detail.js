var request = require('../../utils/request.js');

// 圆角矩形绘制辅助
function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

Page({
  data: {
    article: null,
    articleId: 0,
    isAuthor: false,
    liked: false,
    favorited: false,
    comments: [],
    commentText: '',
    commentPage: 1,
    commentTotal: 0,
    currentUserId: 0,    // 当前登录用户ID
    statusBarHeight: 44,
    navHeight: 0,
    showPoster: false
  },

  onShow: function() {
    var app = getApp();
    var uid = (app.globalData.userInfo && app.globalData.userInfo.id) ? app.globalData.userInfo.id : 0;
    this.setData({ currentUserId: uid });
  },

  onLoad: function(options) {
    if (!options.id) return;
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    var uid = (app.globalData.userInfo && app.globalData.userInfo.id) ? app.globalData.userInfo.id : 0;
    this.setData({ articleId: options.id, currentUserId: uid });
    this.loadArticle(options.id);
    this.loadComments(options.id, 1);
  },

  // 加载文章详情
  loadArticle: function(id) {
    var that = this;
    var app = getApp();
    var uid = (app.globalData.userInfo && app.globalData.userInfo.id) ? app.globalData.userInfo.id : 0;

    wx.showLoading({ title: '加载中' });
    request.get('/api/article.php', { id: id, user_id: uid }).then(function(res) {
      wx.hideLoading();
      var article = res.data;
      that.setData({
        article: article,
        liked: article.is_liked || false,
        favorited: article.is_favorited || false
      });

      if (app.globalData.userInfo && article.author_id == app.globalData.userInfo.id) {
        that.setData({ isAuthor: true });
      }

      // 保存浏览历史
      var his = wx.getStorageSync('browseHistory') || [];
      his = his.filter(function(h) { return h.id != article.id; });
      his.unshift({ id: article.id, title: article.title, cover_image: article.cover_image, type: article.type, created_at: article.created_at, author_name: article.author_name, views: article.views });
      if (his.length > 50) his.pop();
      wx.setStorageSync('browseHistory', his);
    }).catch(function() {
      wx.hideLoading();
      wx.showToast({ title: '加载失败', icon: 'none' });
    });
  },

  // 加载评论
  loadComments: function(articleId, page) {
    var that = this;
    request.get('/api/comment.php', { article_id: articleId, page: page, limit: 20 }).then(function(res) {
      var list = page == 1 ? res.data.list : that.data.comments.concat(res.data.list);
      that.setData({
        comments: list,
        commentPage: page,
        commentTotal: res.data.total
      });
    });
  },

  // 点赞切换
  onLike: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }

    request.post('/api/like.php', {
      article_id: that.data.articleId,
      user_id: app.globalData.userInfo.id
    }).then(function(res) {
      var art = that.data.article;
      art.like_count = res.data.count;
      that.setData({ article: art, liked: res.data.action == 'added' });
    });
  },

  // 收藏切换
  onFav: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }

    request.post('/api/favorite.php', {
      article_id: that.data.articleId,
      user_id: app.globalData.userInfo.id
    }).then(function(res) {
      var art = that.data.article;
      art.favorite_count = res.data.count;
      that.setData({ article: art, favorited: res.data.action == 'added' });
    });
  },

  // 输入评论
  onCommentInput: function(e) {
    this.setData({ commentText: e.detail.value });
  },

  // 发表评论
  onSubmitComment: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }

    var txt = that.data.commentText.trim();
    if (!txt) return;

    request.post('/api/comment.php', {
      article_id: that.data.articleId,
      user_id: app.globalData.userInfo.id,
      content: txt
    }).then(function() {
      wx.showToast({ title: '评论成功', icon: 'success' });
      that.setData({ commentText: '' });
      that.loadComments(that.data.articleId, 1);
      // 评论数+1
      var art = that.data.article;
      art.comment_count = (art.comment_count || 0) + 1;
      that.setData({ article: art });
    });
  },

  // 编辑文章
  onEdit: function() {
    var a = this.data.article;
    wx.navigateTo({
      url: '/pages/user/user?action=publish&editId=' + a.id +
           '&title=' + encodeURIComponent(a.title) +
           '&content=' + encodeURIComponent(a.content) +
           '&type=' + a.type +
           '&cover_image=' + encodeURIComponent(a.cover_image || '')
    });
  },

  // 删除文章
  onDelete: function() {
    var that = this;
    wx.showModal({
      title: '提示',
      content: '确定删除这篇文章吗？',
      confirmColor: '#D32F2F',
      success: function(res) {
        if (!res.confirm) return;
        request.post('/api/article.php?action=delete&id=' + that.data.articleId).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          setTimeout(function() { wx.navigateBack(); }, 1500);
        });
      }
    });
  },

  // 删除自己的评论
  onDeleteComment: function(e) {
    var that = this;
    var commentId = e.currentTarget.dataset.id;
    var app = getApp();
    if (!app.globalData.userInfo) return;

    wx.showModal({
      title: '删除评论',
      content: '确定删除这条评论吗？',
      confirmColor: '#D32F2F',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/comment.php', {
          action: 'delete',
          comment_id: commentId,
          user_id: app.globalData.userInfo.id
        }).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          // 从列表中移除
          var comments = that.data.comments.filter(function(c) { return c.id != commentId; });
          that.setData({ comments: comments, commentTotal: that.data.commentTotal - 1 });
          // 文章评论数-1
          var art = that.data.article;
          art.comment_count = Math.max(0, (art.comment_count || 1) - 1);
          that.setData({ article: art });
        });
      }
    });
  },

  // 返回
  goBack: function() { wx.navigateBack(); },

  // ========== 分享海报 ==========
  onGenPoster: function() {
    this.setData({ showPoster: true });
    var that = this;
    // 等弹窗渲染后再绘制
    setTimeout(function() { that.drawPoster(); }, 300);
  },

  onClosePoster: function() {
    this.setData({ showPoster: false });
  },

  drawPoster: function() {
    var that = this;
    var article = that.data.article;
    wx.createSelectorQuery().select('#posterCanvas').fields({ node: true, size: true }).exec(function(res) {
      if (!res || !res[0] || !res[0].node) return;
      var canvas = res[0].node;
      var ctx = canvas.getContext('2d');
      var dpr = wx.getSystemInfoSync().pixelRatio;
      var w = res[0].width;
      var h = res[0].height;
      canvas.width = w * dpr;
      canvas.height = h * dpr;
      ctx.scale(dpr, dpr);

      // 背景
      var bg = ctx.createLinearGradient(0, 0, 0, h);
      bg.addColorStop(0, '#4A90D9');
      bg.addColorStop(1, '#2E6BA8');
      ctx.fillStyle = bg;
      ctx.fillRect(0, 0, w, h);

      // 顶部标题
      ctx.fillStyle = '#fff';
      ctx.font = 'bold 18px sans-serif';
      ctx.fillText('舟讯 · 船舶知识学习平台', 24, 40);

      // 白色内容卡片
      ctx.fillStyle = '#fff';
      roundRect(ctx, 20, 70, w - 40, h - 220, 12);
      ctx.fill();

      // 封面图
      var img = canvas.createImage();
      var coverLoaded = false;
      if (article.cover_image) {
        img.onload = function() {
          ctx.drawImage(img, 36, 86, w - 72, 260);
          coverLoaded = true;
          drawText();
        };
        img.onerror = function() { drawText(); };
        img.src = article.cover_image;
      } else {
        drawText();
      }

      function drawText() {
        // 标题
        ctx.fillStyle = '#333';
        ctx.font = 'bold 16px sans-serif';
        var title = article.title.length > 18 ? article.title.slice(0, 18) + '...' : article.title;
        ctx.fillText(title, 36, coverLoaded ? 380 : 140);

        // 作者
        ctx.fillStyle = '#8C9FB0';
        ctx.font = '13px sans-serif';
        ctx.fillText('作者：' + (article.author_name || '未知'), 36, coverLoaded ? 410 : 170);

        // 底部文案
        ctx.fillStyle = '#fff';
        ctx.font = 'bold 16px sans-serif';
        ctx.fillText('长按识别，一起探索船舶世界', 24, h - 70);
        ctx.font = '12px sans-serif';
        ctx.fillStyle = 'rgba(255,255,255,0.8)';
        ctx.fillText('舟讯 · 船舶知识学习平台', 24, h - 46);
      }

      that._posterCanvas = canvas;
    });
  },

  onSavePoster: function() {
    var that = this;
    if (!that._posterCanvas) { wx.showToast({ title: '海报生成中', icon: 'none' }); return; }
    wx.canvasToTempFilePath({
      canvas: that._posterCanvas,
      success: function(res) {
        wx.saveImageToPhotosAlbum({
          filePath: res.tempFilePath,
          success: function() { wx.showToast({ title: '已保存到相册', icon: 'success' }); },
          fail: function() { wx.showToast({ title: '保存失败，请授权相册权限', icon: 'none' }); }
        });
      }
    });
  },

  // 点击作者 → 跳转作者主页
  onAuthorTap: function(e) {
    var id = e.currentTarget.dataset.id;
    if (id) wx.navigateTo({ url: '/pages/author/author?id=' + id });
  },

  onReachBottom: function() {
    if (this.data.comments.length >= this.data.commentTotal) return;
    this.loadComments(this.data.articleId, this.data.commentPage + 1);
  }
});
