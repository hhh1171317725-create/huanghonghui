Page({
  data: {
    list: [],
    showList: [],
    searchKeyword: ''
  },

  onLoad: function () {
    var list = []
    try {
      var raw = require('../../utils/video-list.js')
      if (Array.isArray(raw)) {
        for (var i = 0; i < raw.length; i++) {
          var item = raw[i]
          if (!item) continue
          list.push({
            id: item.id || ('i' + i),
            title: item.title || '未命名',
            cover: item.cover || '',
            episodes: Array.isArray(item.episodes) ? item.episodes : [],
            originalIndex: i
          })
        }
      }
    } catch (e) {}
    this.setData({ list: list, showList: list })
  },

  onSearchInput: function (e) {
    var keyword = (e.detail.value || '').trim().toLowerCase()
    var list = this.data.list
    var showList = []
    for (var i = 0; i < list.length; i++) {
      var item = list[i]
      var title = (item.title || '').toLowerCase()
      if (keyword === '' || title.indexOf(keyword) !== -1) {
        showList.push(item)
      }
    }
    this.setData({ searchKeyword: e.detail.value, showList: showList })
  },

  onSearchConfirm: function () {
    var keyword = (this.data.searchKeyword || '').trim()
    if (!keyword) {
      wx.showToast({ title: '请输入关键词', icon: 'none' })
      return
    }
    var searchUrl = 'https://www.libvio.site/search/-------------.html?wd=' + encodeURIComponent(keyword) + '&submit='
    var config = {}
    try {
      config = require('../../utils/config.js')
    } catch (e) {}
    var proxyBase = (config.proxyBaseUrl || '').trim().replace(/\/$/, '')
    if (proxyBase) {
      var webUrl = proxyBase + '/proxy?url=' + encodeURIComponent(searchUrl)
      wx.navigateTo({
        url: '/pages/webview/webview?url=' + encodeURIComponent(webUrl)
      })
    } else {
      wx.setClipboardData({
        data: searchUrl,
        success: function () {
          wx.showModal({
            title: '未配置代理',
            content: '在 utils/config.js 中填写 proxyBaseUrl 并部署 proxy 目录下的代理服务，即可在小程序内直接打开搜索页。当前已复制链接，可到浏览器粘贴打开。',
            showCancel: false,
            confirmText: '知道了'
          })
        }
      })
    }
  },

  goDetail: function (e) {
    var originalIndex = e.currentTarget.dataset.originalIndex
    var list = this.data.list
    var item = list[originalIndex]
    if (!item || !item.episodes || item.episodes.length === 0) {
      wx.showToast({ title: '暂无集数', icon: 'none' })
      return
    }
    var title = item.title || '播放'
    wx.navigateTo({
      url: '/pages/play/play?title=' + encodeURIComponent(title) + '&index=' + originalIndex
    })
  }
})
