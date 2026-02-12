/**
 * 动漫视频列表 - 在此添加视频链接
 * 每项：id, title, cover(可选), episodes 数组，每集 { name, url }
 * 视频地址需 HTTPS，正式发布需在公众平台配置「下载文件合法域名」
 */
module.exports = [
  {
    id: '1',
    title: '示例番剧',
    cover: '',
    episodes: [
      { name: '第1集', url: 'https://example.com/ep1.m3u8' },
      { name: '第2集', url: 'https://example.com/ep2.m3u8' }
    ]
  }
]
