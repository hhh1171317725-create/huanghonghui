脚本备份 - 保留一份与根目录相同的脚本副本
备份时间：按文件夹创建/复制时间为准
用途：后续若修改根目录脚本，可从此处恢复或对比。

包含（均为可绕过指纹锁的脚本）：
- collaborator_list_api.ps1    协作成员列表（curl-impersonate/系统 curl）
- wallet_adv_detail_list_browser.ps1  钱包广告主明细（浏览器版 Playwright）
- wallet_adv_detail_list_all_pages.ps1 钱包广告主明细（curl-impersonate 优先）
- wallet_adv_fetch_browser.js  浏览器版 Node 脚本
- wallet_adv_detail_list_request_body.json  请求体模板
- 钱包脚本指纹锁说明.md  指纹锁解决说明

运行脚本请仍在项目根目录 d:\workspace\hahaha 执行（依赖 node_modules、folder 等）。
