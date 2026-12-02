var request = require('../../utils/request.js');

Page({
  data: {
    statusBarHeight: 44,
    navHeight: 0,
    toolTab: 'voyage',

    // 航次
    voyageDistance: '',
    voyageSpeed: '',
    voyageResult: '',

    // 油耗
    fuelDistance: '',
    fuelRate: '',
    fuelResult: '',

    // 换算
    nm: '', nmKm: '',
    knot: '', knotKmh: '',
    meter: '', meterFt: '',
    ton: '', tonLb: '',

    // 船舶规范
    specList: [
      { name: '集装箱船', length: '150-400 米', width: '25-58 米', dwt: '1万-20万吨', speed: '18-25 节' },
      { name: '散货船', length: '150-360 米', width: '23-65 米', dwt: '1万-40万吨', speed: '12-16 节' },
      { name: '油轮', length: '180-480 米', width: '30-70 米', dwt: '1万-55万吨', speed: '13-17 节' },
      { name: 'LNG船', length: '280-345 米', width: '43-55 米', dwt: '7万-10万吨', speed: '18-20 节' },
      { name: '客轮/邮轮', length: '250-360 米', width: '32-48 米', dwt: '7万-23万吨', speed: '20-25 节' },
      { name: '渔船', length: '20-120 米', width: '6-20 米', dwt: '100-1万吨', speed: '10-16 节' }
    ]
  },

  onLoad: function() {
    var app = getApp();
    this.setData({
      statusBarHeight: app.globalData.statusBarHeight,
      navHeight: app.globalData.navBarHeight
    });
  },

  goBack: function() { wx.navigateBack(); },

  switchTool: function(e) {
    this.setData({ toolTab: e.currentTarget.dataset.t });
  },

  onInput: function(e) {
    var d = {};
    d[e.currentTarget.dataset.f] = e.detail.value;
    this.setData(d);
  },

  // 航次计算
  calcVoyage: function() {
    var d = parseFloat(this.data.voyageDistance);
    var s = parseFloat(this.data.voyageSpeed);
    if (!d || !s || s <= 0) { wx.showToast({ title: '请输入有效数值', icon: 'none' }); return; }
    var hours = d / s;
    var days = Math.floor(hours / 24);
    var h = Math.floor(hours % 24);
    var m = Math.round((hours - days * 24 - h) * 60);
    var result = days > 0 ? days + '天 ' + h + '小时 ' + m + '分' : h + '小时 ' + m + '分';
    this.setData({ voyageResult: result });
    this.reward('voyage');
  },

  // 油耗估算
  calcFuel: function() {
    var d = parseFloat(this.data.fuelDistance);
    var r = parseFloat(this.data.fuelRate);
    if (!d || !r) { wx.showToast({ title: '请输入有效数值', icon: 'none' }); return; }
    var total = d * r;
    this.setData({ fuelResult: total.toFixed(2) });
    this.reward('fuel');
  },

  // 单位换算
  onConvertInput: function(e) {
    var f = e.currentTarget.dataset.f;
    var v = e.detail.value;
    var num = parseFloat(v);
    var d = {};
    d[f] = v;
    if (isNaN(num)) {
      d['nmKm'] = d['knotKmh'] = d['meterFt'] = d['tonLb'] = '';
    } else {
      if (f == 'nm') d.nmKm = (num * 1.852).toFixed(2);
      if (f == 'knot') d.knotKmh = (num * 1.852).toFixed(2);
      if (f == 'meter') d.meterFt = (num * 3.28084).toFixed(2);
      if (f == 'ton') d.tonLb = (num * 2204.62).toFixed(2);
    }
    this.setData(d);
  },

  // 工具使用积分奖励
  reward: function(tool) {
    var uid = getApp().globalData.userInfo ? getApp().globalData.userInfo.id : 0;
    if (!uid) return;
    request.post('/api/tool_reward.php', { user_id: uid, tool: tool }).then(function(res) {
      if (res.data && res.data.rewarded) {
        wx.showToast({ title: '使用工具 +' + res.data.points + ' 积分', icon: 'none' });
      }
    });
  }
});
