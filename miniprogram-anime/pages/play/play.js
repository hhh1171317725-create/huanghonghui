Page({
  data: {
    title: '播放',
    listIndex: 0,
    episodeIndex: -1,
    episodes: [],
    currentUrl: '',
    showVideo: false
  },

  onLoad(options) {
    var title = '播放'
    var listIndex = 0
    var episodeIndex = -1
    if (options.title) title = decodeURIComponent(options.title)
    if (options.index !== undefined) listIndex = parseInt(options.index, 10) || 0
    if (options.episodeIndex !== undefined) episodeIndex = parseInt(options.episodeIndex, 10) || -1

    var episodes = []
    try {
      var videoList = require('../../utils/video-list.js')
      if (Array.isArray(videoList) && videoList[listIndex] && Array.isArray(videoList[listIndex].episodes)) {
        episodes = videoList[listIndex].episodes
      }
    } catch (e) {}

    var showVideo = false
    var currentUrl = ''
    if (episodeIndex >= 0 && episodeIndex < episodes.length && episodes[episodeIndex].url) {
      showVideo = true
      currentUrl = episodes[episodeIndex].url
    }

    var navTitle = title
    if (showVideo && episodes[episodeIndex].name) navTitle = episodes[episodeIndex].name
    wx.setNavigationBarTitle({ title: navTitle })

    this.setData({
      title: title,
      listIndex: listIndex,
      episodeIndex: episodeIndex,
      episodes: episodes,
      currentUrl: currentUrl,
      showVideo: showVideo
    })
  },

  selectEpisode(e) {
    var i = parseInt(e.currentTarget.dataset.index, 10)
    var episodes = this.data.episodes
    if (i < 0 || i >= episodes.length) return
    var ep = episodes[i]
    var url = ep && ep.url ? ep.url : ''
    if (url.indexOf('http') !== 0) {
      wx.showToast({ title: '链接无效', icon: 'none' })
      return
    }
    var name = ep.name || ('第' + (i + 1) + '集')
    wx.setNavigationBarTitle({ title: name })
    this.setData({
      episodeIndex: i,
      currentUrl: url,
      showVideo: true
    })
  },

  backToList() {
    this.setData({
      showVideo: false,
      episodeIndex: -1,
      currentUrl: ''
    })
    wx.setNavigationBarTitle({ title: this.data.title })
  },

  onVideoError() {
    wx.showToast({ title: '播放失败，请检查链接或域名', icon: 'none' })
  }
})
