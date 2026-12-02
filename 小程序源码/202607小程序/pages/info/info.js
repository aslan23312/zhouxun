Page({
  data: {
    ships: [
      { id:1, name:'集装箱船', keyword:'集装箱', desc:'运输标准集装箱的大型货船', detail:'集装箱船是专门运输标准集装箱的货船，是国际海上贸易的主力。船体为多层甲板结构，可装载数千至上万个标准箱(TEU)，航速通常在18-25节。', image:'https://picsum.photos/seed/containership/400/300' },
      { id:2, name:'邮轮', keyword:'邮轮', desc:'豪华海上度假船', detail:'邮轮是集住宿、餐饮、娱乐、休闲于一体的豪华海上度假船，配备剧院、泳池、免税店等完善设施，可容纳数千名乘客。', image:'https://picsum.photos/seed/cruiseship/400/300' },
      { id:3, name:'油轮', keyword:'油轮', desc:'运输原油和成品油的液货船', detail:'油轮是运输原油和成品油的大型液货船，载重吨位从几万吨到几十万吨不等，是海上油气运输的主要工具，需严格防火防爆。', image:'https://picsum.photos/seed/tanker/400/300' },
      { id:4, name:'LNG船', keyword:'LNG', desc:'液化天然气运输船', detail:'LNG船是运输液化天然气的专用船舶，需在-162℃低温下储运液化气，技术难度极高，被誉为"造船皇冠上的明珠"。', image:'https://picsum.photos/seed/lngship/400/300' },
      { id:5, name:'散货船', keyword:'散货', desc:'运输散装货物的船舶', detail:'散货船用于运输矿石、煤炭、谷物等散装货物，船体宽大、货舱众多，是全球干散货贸易的主要运力。', image:'https://picsum.photos/seed/bulker/400/300' },
      { id:6, name:'军舰', keyword:'军舰', desc:'海军作战舰艇', detail:'军舰是海军执行作战与防卫任务的水面舰艇，包括驱逐舰、护卫舰、巡洋舰等，配备武器、雷达、电子战等多种系统。', image:'https://picsum.photos/seed/warship/400/300' },
      { id:7, name:'工程船', keyword:'工程', desc:'海洋工程作业特种船舶', detail:'工程船是用于海洋工程作业的特种船舶，包括起重船、铺管船、风电安装船、挖泥船等，是海洋资源开发的重要装备。', image:'https://picsum.photos/seed/engineership/400/300' },
      { id:8, name:'渔船', keyword:'渔船', desc:'捕捞渔业资源的作业船舶', detail:'渔船是用于捕捞渔业资源的作业船舶，按作业方式分为拖网渔船、围网渔船、延绳钓渔船等，是渔业生产的基础装备。', image:'https://picsum.photos/seed/fishingship/400/300' }
    ],
    keyword: '',
    statusBarHeight: 44,
    navHeight: 0,
    previewShip: null
  },

  onLoad: function() {
    this.setData({
      statusBarHeight: getApp().globalData.statusBarHeight,
      navHeight: getApp().globalData.navBarHeight
    });
  },

  // 跳转二手交易
  goTrade: function() {
    wx.navigateTo({ url: '/pages/trade/trade' });
  },

  // 跳转招聘求职
  goJob: function() {
    wx.navigateTo({ url: '/pages/job/job' });
  },

  // 跳转服务对接
  goService: function() {
    wx.navigateTo({ url: '/pages/service/service' });
  },

  // 跳转商城
  goShop: function() {
    wx.navigateTo({ url: '/pages/shop/shop' });
  },

  // 点击图片放大预览
  onPreviewImage: function(e) {
    var id = e.currentTarget.dataset.id;
    for (var i = 0; i < this.data.ships.length; i++) {
      if (this.data.ships[i].id == id) {
        this.setData({ previewShip: this.data.ships[i] });
        break;
      }
    }
  },

  // 关闭预览
  onClosePreview: function() {
    this.setData({ previewShip: null });
  },

  // 阻止冒泡（空处理）
  noop: function() {},

  // 预览弹窗内查看相关文章
  goPreviewArticles: function() {
    var ship = this.data.previewShip;
    if (!ship) return;
    this.setData({ previewShip: null });  // 先关闭弹窗
    this.goKnowledge(ship.keyword, ship.name);
  },

  // 搜索：跳转到知识页搜索
  onSearch: function(e) {
    var kw = e.detail.value.trim();
    if (!kw) return;
    this.goKnowledge(kw, kw);
  },

  // 清除搜索
  onClearSearch: function() {
    this.setData({ keyword: '' });
  },

  onShipTap: function(e) {
    this.goKnowledge(e.currentTarget.dataset.keyword, e.currentTarget.dataset.name);
  },

  // 统一跳转分类结果页（展示该船型所有类型文章）
  goKnowledge: function(kw, title) {
    wx.navigateTo({
      url: '/pages/category/category?keyword=' + encodeURIComponent(kw) + '&title=' + encodeURIComponent(title)
    });
  }
});
