Component({
  properties: {
    article: {
      type: Object,
      value: {}
    }
  },
  methods: {
    onTap: function() {
      var id = this.properties.article.id;
      if (id) {
        wx.navigateTo({ url: '/pages/detail/detail?id=' + id });
      }
    }
  }
});
