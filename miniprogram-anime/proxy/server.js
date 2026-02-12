/**
 * 代理服务：请求 /proxy?url=目标地址 时，拉取该页面并返回，并把页面内同域链接改写成走本代理
 * 部署到你自己的服务器，把该域名配置到小程序「业务域名」后，小程序 web-view 打开本代理即可
 */
const express = require('express')
const fetch = require('node-fetch')

const app = express()
const PORT = process.env.PORT || 3000
const FETCH_TIMEOUT = 15000  // 15 秒超时

app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*')
  next()
})

// 健康检查：直接访问 https://huanghaha.fun/ 可快速看到是否正常
app.get('/', (req, res) => {
  res.setHeader('Content-Type', 'text/html; charset=utf-8')
  res.send('<p>代理服务运行中</p><p>使用: /proxy?url=目标地址</p>')
})

app.get('/proxy', (req, res) => {
  const targetUrl = req.query.url
  if (!targetUrl || !targetUrl.startsWith('http')) {
    return res.status(400).send('缺少参数 url 或格式错误')
  }

  let targetOrigin
  try {
    targetOrigin = new URL(targetUrl).origin
  } catch (e) {
    return res.status(400).send('url 格式错误')
  }

  const proxyOrigin = req.protocol + '://' + req.get('host')

  const timeoutPromise = new Promise((_, reject) => {
    setTimeout(() => reject(new Error('TIMEOUT')), FETCH_TIMEOUT)
  })
  const fetchPromise = fetch(targetUrl, {
    method: 'GET',
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
      'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8'
    },
    redirect: 'follow'
  }).then(r => r.text())

  Promise.race([fetchPromise, timeoutPromise])
    .then(html => {
      if (typeof html !== 'string') throw new Error('TIMEOUT')
      // 把页面内指向同站的链接改成走本代理
      const originEscaped = targetOrigin.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
      html = html.replace(
        new RegExp('href="(' + originEscaped + '[^"]*)"', 'g'),
        (m, url) => 'href="' + proxyOrigin + '/proxy?url=' + encodeURIComponent(url) + '"'
      )
      html = html.replace(
        new RegExp('src="(' + originEscaped + '[^"]*)"', 'g'),
        (m, url) => 'src="' + proxyOrigin + '/proxy?url=' + encodeURIComponent(url) + '"'
      )
      res.setHeader('Content-Type', 'text/html; charset=utf-8')
      res.send(html)
    })
    .catch(err => {
      console.error(err)
      const msg = (err && err.message) === 'TIMEOUT' ? '目标网站响应超时（15秒），请稍后重试' : ('代理请求失败：' + (err && (err.message || err) || ''))
      res.status(502).send(msg)
    })
})

app.listen(PORT, () => {
  console.log('代理已启动: http://localhost:' + PORT + '  →  /proxy?url=目标地址')
})
