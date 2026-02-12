Page({
  data: {
    url: ''
  },

  onLoad: function (options) {
    var url = ''
    if (options.url) {
      url = decodeURIComponent(options.url)
    }
    this.setData({ url: url })
    if (url) {
      wx.setNavigationBarTitle({ title: '搜索结果' })
    }
  }
})
