# 看动漫 · 微信小程序

在小程序内观看动漫，通过配置视频链接即可使用。

## 功能

- **动漫列表**：展示已配置的番剧，点击进入集数选择
- **集数选择**：选择某一集后进入播放页
- **视频播放**：使用小程序 `<video>` 组件播放，支持进度、全屏等

## 如何添加你的视频链接

打开 **`utils/video-list.js`**，按下面格式添加或修改：

```js
module.exports = [
  {
    id: '1',
    title: '番剧名称',
    cover: 'https://xxx.com/cover.jpg',  // 可选，封面图
    episodes: [
      { name: '第1集', url: 'https://你的视频链接1.mp4' },
      { name: '第2集', url: 'https://你的视频链接2.mp4' }
    ]
  }
]
```

- **title**：番剧名称  
- **cover**：封面图地址（可选，不填则显示「番剧」占位）  
- **episodes**：集数数组，每项 **name**（集数名）+ **url**（视频地址，需 HTTPS）

## 本地运行

1. 安装 [微信开发者工具](https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html)
2. 导入项目，目录选择 **`miniprogram-anime`**
3. 开发阶段在「详情 → 本地设置」中勾选 **不校验合法域名**，否则外链视频可能无法播放
4. 发布上线前，在微信公众平台「开发 → 开发管理 → 开发设置」里，将视频所在域名加入 **下载文件合法域名**

## 项目结构

```
miniprogram-anime/
├── app.js / app.json / app.wxss
├── project.config.json
├── utils/
│   └── video-list.js    # 在这里配置视频链接
├── pages/
│   ├── index/           # 动漫列表
│   └── play/            # 集数选择 + 播放
└── README.md
```

## 说明

- 视频链接需为 **HTTPS**
- 小程序 `<video>` 常见支持：**.mp4**、**.m3u8**（部分环境）等，建议优先使用 mp4
- 域名未配置或链接失效时，会提示「播放失败，请检查链接或域名配置」

把你要用的视频链接按上述格式填进 `utils/video-list.js` 即可在小程序里观看。
