var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    view: 'list',       // list/detail/study
    isLogin: false,
    courseList: [],
    myCourses: [],
    currentCourse: null,
    currentChapter: null,
    enrolled: false,
    learnedChapters: [],   // 已学章节ID
    progressPercent: 0     // 学习进度百分比
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      isLogin: app.globalData.isLoggedIn
    });
    this.loadCourses();
  },

  goBack: function() {
    if (this.data.view == 'detail') { this.setData({ view: 'list' }); return; }
    if (this.data.view == 'study') { this.setData({ view: 'detail' }); return; }
    wx.navigateBack();
  },

  loadCourses: function() {
    var that = this;
    request.get('/api/courses.php', { action: 'list' }).then(function(res) {
      that.setData({ courseList: res.data.list });
    });
  },

  loadMyCourses: function() {
    var that = this;
    var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    if (!uid) return;
    request.get('/api/courses.php', { action: 'my', user_id: uid }).then(function(res) {
      that.setData({ myCourses: res.data.list, view: 'list' });
      // 简单处理：我的课程作为列表展示（复用 courseList 渲染）
      if (res.data.list.length > 0) {
        that.setData({ courseList: res.data.list, showingMy: true });
      } else {
        wx.showToast({ title: '还没有报名课程', icon: 'none' });
      }
    });
  },

  switchMy: function() {
    this.loadMyCourses();
  },

  onCourseTap: function(e) {
    var id = e.currentTarget.dataset.id;
    var that = this;
    request.get('/api/courses.php', { action: 'detail', id: id }).then(function(res) {
      that.setData({ currentCourse: res.data, view: 'detail', enrolled: false });
      // 检查是否已报名
      var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
      if (uid && that.data.myCourses.length > 0) {
        for (var i = 0; i < that.data.myCourses.length; i++) {
          if (that.data.myCourses[i].id == id) that.setData({ enrolled: true });
        }
      }
    });
  },

  onEnroll: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) {
      wx.showToast({ title: '请先登录', icon: 'none' });
      return;
    }
    request.post('/api/courses.php', {
      action: 'enroll',
      user_id: app.globalData.userInfo.id,
      course_id: that.data.currentCourse.id
    }).then(function() {
      wx.showToast({ title: '报名成功', icon: 'success' });
      that.setData({ enrolled: true });
    });
  },

  onChapterTap: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.currentCourse.chapters.length; i++) {
      if (this.data.currentCourse.chapters[i].id == id) {
        this.setData({ currentChapter: this.data.currentCourse.chapters[i], view: 'study' });
        break;
      }
    }
  },

  onMarkDone: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }

    // 记录已学章节（去重）
    var learned = that.data.learnedChapters;
    var cid = that.data.currentChapter.id;
    if (learned.indexOf(cid) < 0) {
      learned.push(cid);
    }

    // 标记章节完成状态
    var chapters = that.data.currentCourse.chapters;
    for (var i = 0; i < chapters.length; i++) {
      if (chapters[i].id == cid) chapters[i].done = true;
    }

    var total = chapters.length;
    var progress = learned.length;
    var percent = total > 0 ? Math.round(progress / total * 100) : 0;

    request.post('/api/courses.php', {
      action: 'progress',
      user_id: app.globalData.userInfo.id,
      course_id: that.data.currentCourse.id,
      progress: progress
    }).then(function() {
      that.setData({
        learnedChapters: learned,
        'currentCourse.chapters': chapters,
        progressPercent: percent
      });
      var msg = progress >= total ? '🎉 课程已完成' : '本章已完成 (' + progress + '/' + total + ')';
      wx.showToast({ title: msg, icon: 'success' });
    });
  },

  backToDetail: function() {
    this.setData({ view: 'detail' });
  }
});
