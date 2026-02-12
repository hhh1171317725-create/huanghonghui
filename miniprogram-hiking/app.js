// app.js
App({
  onLaunch() {
    try {
      const logs = wx.getStorageSync('logs') || []
      logs.unshift(Date.now())
      wx.setStorageSync('logs', logs)
    } catch (e) {}
  },
  globalData: {}
})
