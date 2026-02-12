// pages/index/index.js - 徒步装备列表
Page({
  data: {
    list: []
  },

  onLoad() {
    this.loadList()
  },

  onShow() {
    this.loadList()
  },

  loadList() {
    try {
      const list = wx.getStorageSync('gearList') || []
      this.setData({ list })
    } catch (e) {
      this.setData({ list: [] })
    }
  },

  goAdd() {
    wx.navigateTo({ url: '/pages/gear-add/gear-add' })
  },

  goEdit(e) {
    const index = e.currentTarget.dataset.index
    const item = this.data.list[index]
    wx.navigateTo({
      url: '/pages/gear-add/gear-add?index=' + index + '&name=' + encodeURIComponent(item.name || '') + '&brand=' + encodeURIComponent(item.brand || '') + '&gearType=' + encodeURIComponent(item.gearType || '') + '&price=' + encodeURIComponent(String(item.price ?? '')) + '&weight=' + encodeURIComponent(String(item.weight ?? '')) + '&stars=' + (item.stars || 0) + '&evaluation=' + encodeURIComponent(item.evaluation || '')
    })
  },

  deleteItem(e) {
    const index = e.currentTarget.dataset.index
    const list = this.data.list
    wx.showModal({
      title: '确认删除',
      content: '确定删除这条装备记录吗？',
      success: (res) => {
        if (res.confirm) {
          list.splice(index, 1)
          wx.setStorageSync('gearList', list)
          this.setData({ list })
          wx.showToast({ title: '已删除', icon: 'none' })
        }
      }
    })
  }
})
