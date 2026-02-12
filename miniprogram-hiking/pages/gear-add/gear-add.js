// pages/gear-add/gear-add.js - 添加/编辑装备
const brandList = require('../../utils/brand-list.js')
const gearTypeList = require('../../utils/gear-type-list.js')

function filterBrands(list, keyword) {
  const k = (keyword || '').trim().toLowerCase()
  if (!k) return list
  return list.filter(function (b) {
    return (b || '').toLowerCase().indexOf(k) !== -1
  })
}

Page({
  data: {
    index: -1,
    name: '',
    brand: '',
    brandIndex: 0,
    brandList: brandList,
    brandFilteredList: brandList,
    brandSearch: '',
    showBrandDropdown: false,
    brandOther: '',
    gearType: '',
    gearTypeIndex: 0,
    gearTypeList: gearTypeList,
    showTypeDropdown: false,
    price: '',
    weight: '',
    stars: 0,
    evaluation: ''
  },

  onLoad(options) {
    const index = options.index !== undefined ? parseInt(options.index, 10) : -1
    const name = options.name ? decodeURIComponent(options.name) : ''
    const brand = options.brand ? decodeURIComponent(options.brand) : ''
    const price = options.price ? decodeURIComponent(options.price) : ''
    const weight = options.weight ? decodeURIComponent(options.weight) : ''
    const evaluation = options.evaluation ? decodeURIComponent(options.evaluation) : ''
    const stars = options.stars !== undefined ? parseInt(options.stars, 10) : 0
    const idx = brandList.indexOf(brand)
    const brandIndex = idx >= 0 ? idx : brandList.length - 1
    const brandOther = idx >= 0 ? '' : brand
    const gearType = options.gearType ? decodeURIComponent(options.gearType) : ''
    const typeIdx = gearTypeList.indexOf(gearType)
    const gearTypeIndex = typeIdx >= 0 ? typeIdx : 0
    this.setData({
      index,
      name,
      brand: brand || brandList[0],
      brandIndex,
      brandOther,
      gearType: gearType || gearTypeList[0],
      gearTypeIndex,
      price,
      weight,
      stars: stars >= 1 && stars <= 5 ? stars : 0,
      evaluation,
      brandFilteredList: brandList
    })
    wx.setNavigationBarTitle({ title: index >= 0 ? '编辑装备' : '添加装备' })
  },

  onNameInput(e) {
    this.setData({ name: e.detail.value })
  },

  openBrandDropdown() {
    this.setData({
      showBrandDropdown: true,
      brandSearch: '',
      brandFilteredList: this.data.brandList
    })
  },

  closeBrandDropdown() {
    this.setData({ showBrandDropdown: false })
  },

  onBrandSearchInput(e) {
    const keyword = e.detail.value
    const filtered = filterBrands(this.data.brandList, keyword)
    this.setData({
      brandSearch: keyword,
      brandFilteredList: filtered
    })
  },

  selectBrand(e) {
    const brand = e.currentTarget.dataset.brand
    const list = this.data.brandList
    const idx = list.indexOf(brand)
    const brandIndex = idx >= 0 ? idx : list.length - 1
    this.setData({
      brand,
      brandIndex,
      showBrandDropdown: false,
      brandSearch: '',
      brandFilteredList: list
    })
  },

  onBrandOtherInput(e) {
    this.setData({ brandOther: e.detail.value })
  },

  openTypeDropdown() {
    this.setData({ showTypeDropdown: true })
  },

  closeTypeDropdown() {
    this.setData({ showTypeDropdown: false })
  },

  selectType(e) {
    const type = e.currentTarget.dataset.type
    const list = this.data.gearTypeList
    const idx = list.indexOf(type)
    this.setData({
      gearType: type,
      gearTypeIndex: idx >= 0 ? idx : 0,
      showTypeDropdown: false
    })
  },

  onPriceInput(e) {
    this.setData({ price: e.detail.value })
  },

  onWeightInput(e) {
    this.setData({ weight: e.detail.value })
  },

  onStarTap(e) {
    const n = parseInt(e.currentTarget.dataset.star, 10)
    if (n >= 1 && n <= 5) this.setData({ stars: n })
  },

  onEvaluationInput(e) {
    this.setData({ evaluation: e.detail.value })
  },

  submit() {
    const { index, name, brandIndex, brandList, brandOther, gearTypeIndex, gearTypeList, price, weight, stars, evaluation } = this.data
    const nameTrim = (name || '').trim()
    if (!nameTrim) {
      wx.showToast({ title: '请填写装备名称', icon: 'none' })
      return
    }
    const brand = brandIndex === brandList.length - 1
      ? (brandOther || '').trim() || '其他'
      : brandList[brandIndex]
    const gearType = gearTypeList[gearTypeIndex] || gearTypeList[0]
    const list = wx.getStorageSync('gearList') || []
    const item = {
      name: nameTrim,
      brand: brand,
      gearType: gearType,
      price: (price || '').trim() || '',
      weight: (weight || '').trim() || '',
      stars: stars >= 1 && stars <= 5 ? stars : 0,
      evaluation: (evaluation || '').trim() || ''
    }
    if (index >= 0 && index < list.length) {
      list[index] = item
    } else {
      list.push(item)
    }
    wx.setStorageSync('gearList', list)
    wx.showToast({ title: index >= 0 ? '已更新' : '已添加', icon: 'success' })
    setTimeout(() => wx.navigateBack(), 800)
  }
})
