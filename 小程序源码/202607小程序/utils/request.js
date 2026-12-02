var BASE_URL = 'http://192.168.0.117';

function request(opts) {
  var url = opts.url;
  var method = opts.method || 'GET';
  var data = opts.data || {};
  var showLoading = opts.loading || false;

  if (showLoading) {
    wx.showLoading({ title: '加载中...', mask: true });
  }

  return new Promise(function(resolve, reject) {
    wx.request({
      url: BASE_URL + url,
      method: method,
      data: data,
      header: { 'Content-Type': 'application/json' },
      success: function(res) {
        if (showLoading) wx.hideLoading();

        if (res.statusCode != 200) {
          wx.showToast({ title: '网络错误(' + res.statusCode + ')', icon: 'none' });
          reject(res);
          return;
        }

        var r = res.data;
        if (r.code !== 0) {
          wx.showToast({ title: r.msg || '操作失败', icon: 'none' });
          reject(r);
          return;
        }

        resolve(r);
      },
      fail: function(e) {
        if (showLoading) wx.hideLoading();
        // 情感化错误提示
        var tip = '网络开小差了，请重试';
        if (e.errMsg && e.errMsg.indexOf('timeout') >= 0) tip = '连接超时，请检查网络';
        else if (e.errMsg && e.errMsg.indexOf('fail') >= 0 && e.errMsg.indexOf('url') < 0) tip = '无法连接服务器，请稍后重试';
        wx.showToast({ title: tip, icon: 'none' });
        reject(e);
      }
    });
  });
}

function get(url, data, loading) {
  return request({ url: url, method: 'GET', data: data, loading: loading });
}

function post(url, data, loading) {
  return request({ url: url, method: 'POST', data: data, loading: loading });
}

module.exports = { request: request, get: get, post: post, BASE_URL: BASE_URL };
