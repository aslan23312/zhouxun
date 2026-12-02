var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    statusIcon: '🏢',
    statusText: '官方公司认证',
    statusSub: '认证后可发布招聘和服务',
    showForm: true,
    companyName: '',
    licenseNo: '',
    contact: ''
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
    this.loadCertStatus();
  },

  goBack: function() { wx.navigateBack(); },

  loadCertStatus: function() {
    var that = this;
    var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    if (!uid) return;
    request.get('/api/certify.php', { user_id: uid }).then(function(res) {
      var cert = res.data.cert;
      var isCert = res.data.is_certified;
      if (isCert == 1) {
        that.setData({
          statusIcon: '✅', statusText: '已认证', statusSub: '官方认证公司，可发布招聘和服务',
          showForm: false, companyName: cert.company_name
        });
      } else if (cert && cert.status == 0) {
        that.setData({
          statusIcon: '⏳', statusText: '审核中', statusSub: '认证已提交，请等待审核',
          showForm: false, companyName: cert.company_name, licenseNo: cert.license_no, contact: cert.contact
        });
      } else {
        that.setData({
          statusIcon: '🏢', statusText: '未认证', statusSub: '提交公司信息完成认证',
          showForm: true
        });
      }
    });
  },

  onInput: function(e) {
    var d = {};
    d[e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  onSubmit: function() {
    var that = this;
    var app = getApp();
    if (!that.data.companyName.trim()) { wx.showToast({ title: '请填写公司名称', icon: 'none' }); return; }
    request.post('/api/certify.php', {
      user_id: app.globalData.userInfo.id,
      company_name: that.data.companyName,
      license_no: that.data.licenseNo,
      contact: that.data.contact
    }).then(function() {
      wx.showToast({ title: '已提交，等待审核', icon: 'success' });
      that.loadCertStatus();
    });
  }
});
