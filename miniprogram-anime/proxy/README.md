# 代理服务说明

用于在小程序 web-view 中打开被微信限制的网页。你的小程序只访问「你的域名」，由你的服务器去请求目标站并返回页面。

## 1. 本地运行

```bash
cd proxy
npm install
npm start
```

浏览器访问：`http://localhost:3000/proxy?url=https://www.libvio.site/search/-------------.html?wd=进击的巨人&submit=`

## 2. 部署到自己的服务器

- 将 `proxy` 目录上传到你的服务器（需 Node.js 环境）
- 使用 **HTTPS** 和**备案域名**（微信小程序业务域名要求）
- 用 pm2 或 systemd 保持进程常驻，例如：
  ```bash
  PORT=3000 node server.js
  ```
- 若用 Nginx 反向代理，确保转发到本服务的 3000 端口

## 3. 小程序配置

1. 在 **utils/config.js** 中填写你的代理地址，例如：
   ```js
   proxyBaseUrl: 'https://你的域名.com'
   ```
2. 登录 [微信公众平台](https://mp.weixin.qq.com) → 开发 → 开发管理 → 开发设置 → **业务域名**，添加该域名并完成校验。

完成后，在小程序里点击「在线搜索」即可在 web-view 中打开搜索页。
