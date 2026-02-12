# 徒步装备 · 微信小程序

轻量级徒步装备记录小程序，用于记录每件装备的名称、价格、重量与使用评价。

## 功能

- **装备列表**：展示已添加的装备，每条显示名称、价格、重量、评价；点击进入编辑，长按删除
- **添加/编辑装备**：填写装备名称（必填）、价格（元）、重量（如 500g）、评价（使用感受等），保存到本地

## 本地运行

1. 安装 [微信开发者工具](https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html)
2. 打开微信开发者工具，选择「导入项目」，目录选择 `miniprogram-hiking`
3. AppID 使用「测试号」或自己的小程序 AppID，编译预览

## 项目结构

```
miniprogram-hiking/
├── app.js / app.json / app.wxss
├── project.config.json
├── sitemap.json
├── pages/
│   ├── index/           # 装备列表
│   └── gear-add/        # 添加/编辑装备
└── README.md
```

## 说明

- 数据保存在本地 `wx.setStorageSync('gearList')`，卸载或清缓存会丢失。
- 发布前请在微信公众平台注册小程序并填写真实 appid。
