var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    menuRightGap: 96,
    view: 'list',
    filter: '',
    jobList: [],
    currentJob: null,
    resume: {},
    appList: [],

    // 发布/编辑职位
    pubTitle: '', pubCompany: '', pubSalary: '', pubLocation: '',
    pubShipType: '', pubRequirements: '', pubDescription: '',
    editJobId: 0,
    myJobs: []
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight,
      menuRightGap: app.globalData.menuRightGap
    });
    this.loadJobs();
  },

  goBack: function() {
    if (this.data.view != 'list') { this.setData({ view: 'list' }); return; }
    wx.navigateBack();
  },

  goResume: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadResume();
    this.setData({ view: 'resume' });
  },

  goApps: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadApps();
    this.setData({ view: 'apps' });
  },

  // 悬浮圆钮：弹出操作菜单
  onFabTap: function() {
    var that = this;
    wx.showActionSheet({
      itemList: ['发布职位', '我的职位', '我的简历', '投递记录'],
      success: function(res) {
        if (res.tapIndex == 0) that.goPublish();
        else if (res.tapIndex == 1) that.goMyJobs();
        else if (res.tapIndex == 2) that.goResume();
        else if (res.tapIndex == 3) that.goApps();
      }
    });
  },

  // 发布职位（需认证）
  goPublish: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    // 检查认证
    request.get('/api/certify.php', { user_id: app.globalData.userInfo.id }).then(function(res) {
      if (res.data.is_certified != 1) {
        wx.showModal({
          title: '需官方认证',
          content: '发布招聘需先完成官方公司认证',
          confirmText: '去认证',
          success: function(r) {
            if (r.confirm) wx.navigateTo({ url: '/pages/certify/certify' });
          }
        });
        return;
      }
      that.setData({
        view: 'publish', editJobId: 0,
        pubTitle: '', pubCompany: '', pubSalary: '', pubLocation: '',
        pubShipType: '', pubRequirements: '', pubDescription: ''
      });
    });
  },

  // 我的职位（查询）
  goMyJobs: function() {
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    this.loadMyJobs();
    this.setData({ view: 'myjobs' });
  },

  loadMyJobs: function() {
    var that = this;
    request.get('/api/jobs.php', { action: 'my', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ myJobs: res.data.list });
    });
  },

  onPubInput: function(e) {
    var d = {};
    d['pub' + e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  // 发布/更新职位
  onPublish: function() {
    var that = this;
    var app = getApp();
    if (!that.data.pubTitle.trim()) { wx.showToast({ title: '请填写职位名称', icon: 'none' }); return; }
    var data = {
      user_id: app.globalData.userInfo.id,
      title: that.data.pubTitle, company: that.data.pubCompany,
      salary: that.data.pubSalary, location: that.data.pubLocation,
      ship_type: that.data.pubShipType, requirements: that.data.pubRequirements,
      description: that.data.pubDescription
    };
    var url = '/api/jobs.php';
    if (that.data.editJobId > 0) {
      data.action = 'update';
      data.job_id = that.data.editJobId;
    } else {
      data.action = 'create';
    }
    request.post(url, data).then(function() {
      wx.showToast({ title: that.data.editJobId > 0 ? '已更新' : '发布成功', icon: 'success' });
      that.setData({ view: 'list' });
      that.loadJobs();
    });
  },

  // 编辑职位
  onEditJob: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.myJobs.length; i++) {
      if (this.data.myJobs[i].id == id) {
        var j = this.data.myJobs[i];
        this.setData({
          view: 'publish', editJobId: id,
          pubTitle: j.title, pubCompany: j.company, pubSalary: j.salary,
          pubLocation: j.location, pubShipType: j.ship_type,
          pubRequirements: j.requirements, pubDescription: j.description
        });
        break;
      }
    }
  },

  // 删除职位
  onDeleteJob: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示', content: '确定删除该职位？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/jobs.php', {
          action: 'delete', user_id: getApp().globalData.userInfo.id, job_id: id
        }).then(function() {
          wx.showToast({ title: '已删除', icon: 'success' });
          that.loadMyJobs();
        });
      }
    });
  },

  loadJobs: function() {
    var that = this;
    request.get('/api/jobs.php', { action: 'list', ship_type: that.data.filter }).then(function(res) {
      that.setData({ jobList: res.data.list });
    });
  },

  onFilter: function(e) {
    this.setData({ filter: e.currentTarget.dataset.f });
    this.loadJobs();
  },

  onJobTap: function(e) {
    var that = this;
    var id = e.currentTarget.dataset.id;
    request.get('/api/jobs.php', { action: 'detail', id: id }).then(function(res) {
      that.setData({ currentJob: res.data, view: 'detail' });
    });
  },

  loadResume: function() {
    var that = this;
    request.get('/api/jobs.php', { action: 'resume', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ resume: res.data || {} });
    });
  },

  onResumeInput: function(e) {
    var d = {};
    d['resume.' + e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onSaveResume: function() {
    var that = this;
    var r = that.data.resume;
    if (!r.name || !r.phone) { wx.showToast({ title: '请填写姓名和手机号', icon: 'none' }); return; }
    request.post('/api/jobs.php', {
      action: 'save_resume',
      user_id: getApp().globalData.userInfo.id,
      name: r.name, phone: r.phone, education: r.education, experience: r.experience, skills: r.skills
    }).then(function() {
      wx.showToast({ title: '简历已保存', icon: 'success' });
      that.setData({ view: 'list' });
    });
  },

  onApply: function() {
    var that = this;
    var app = getApp();
    if (!app.globalData.isLoggedIn) { wx.showToast({ title: '请先登录', icon: 'none' }); return; }
    var uid = app.globalData.userInfo.id;
    request.get('/api/jobs.php', { action: 'resume', user_id: uid }).then(function(res) {
      var resume = res.data;
      if (!resume) { wx.showToast({ title: '请先完善简历', icon: 'none' }); return; }
      request.post('/api/jobs.php', {
        action: 'apply',
        user_id: uid,
        job_id: that.data.currentJob.id,
        resume_id: resume.id
      }).then(function() {
        wx.showToast({ title: '投递成功', icon: 'success' });
      });
    });
  },

  loadApps: function() {
    var that = this;
    request.get('/api/jobs.php', { action: 'applications', user_id: getApp().globalData.userInfo.id }).then(function(res) {
      that.setData({ appList: res.data.list });
    });
  },

  // 撤销投递
  onCancelApplication: function(e) {
    var that = this;
    var appId = e.currentTarget.dataset.id;
    wx.showModal({
      title: '提示',
      content: '确定撤销该投递吗？',
      success: function(r) {
        if (!r.confirm) return;
        request.post('/api/jobs.php', {
          action: 'cancel',
          user_id: getApp().globalData.userInfo.id,
          application_id: appId
        }).then(function() {
          wx.showToast({ title: '已撤销', icon: 'success' });
          that.loadApps();
        });
      }
    });
  }
});
