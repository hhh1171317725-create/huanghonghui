/**
 * 在真实浏览器环境里用 fetch 请求钱包广告主明细接口，避免 curl 被服务端 999999。
 * 依赖: npm install playwright 后 npx playwright install chromium
 * 用法: set WALLET_COOKIE=你的Cookie字符串 后 node wallet_adv_fetch_browser.js
 *   或: node wallet_adv_fetch_browser.js --cookie-file cookie.txt
 *   或: node wallet_adv_fetch_browser.js --max-pages 1
 */

const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const API_URL = 'https://business.oceanengine.com/cg_trade/funds_wallet_bff/backend/thrown/agent/wallet/adv_detail_list?group_id=1833168468251659&is_ebp=false';
const ORIGIN = 'https://business.oceanengine.com';
const PAGE_SIZE = 100;

function parseCookieString(str) {
  if (!str || !str.trim()) return [];
  const domain = 'business.oceanengine.com';
  return str.split(';').map(pair => {
    const idx = pair.indexOf('=');
    const name = (idx >= 0 ? pair.slice(0, idx) : pair).trim();
    const value = (idx >= 0 ? pair.slice(idx + 1) : '').trim();
    return { name, value, domain, path: '/' };
  }).filter(c => c.name);
}

function getCookieFromArgs() {
  const idx = process.argv.indexOf('--cookie-file');
  if (idx >= 0 && process.argv[idx + 1]) {
    try {
      return fs.readFileSync(process.argv[idx + 1], 'utf8').trim();
    } catch (e) {
      console.error('Read cookie file failed:', e.message);
    }
  }
  return process.env.WALLET_COOKIE || '';
}

function getMaxPages() {
  const idx = process.argv.indexOf('--max-pages');
  if (idx >= 0 && process.argv[idx + 1]) return parseInt(process.argv[idx + 1], 10) || 0;
  return 0;
}

async function fetchPage(page, pageNumber) {
  const body = {
    wallet_id: '7576889758635917610',
    bp_id: '1833168468251659',
    group_id: '1833168468251659',
    pageNumber,
    pageSize: PAGE_SIZE,
    query_filter_parameter: {},
    is_agent_authorized: true
  };
  return page.evaluate(async ({ url, body }) => {
    const r = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'same-origin',
      body: JSON.stringify(body)
    });
    const text = await r.text();
    // 大整数(>=15位)在 JS 中会失精，先转成字符串再 parse；含 key: 数字 与 数组内数字
    let safe = text.replace(/:(\s*)(\d{15,})(?:\.0)?(\s*[,}\]]|\s*$)/g, (_, s1, num, s2) => ':$1"' + num + '"' + (s2 || ''));
    safe = safe.replace(/,(\s*)(\d{15,})(?:\.0)?(\s*[,}\]]|\s*$)/g, (_, s1, num, s2) => ',$1"' + num + '"' + (s2 || ''));
    return JSON.parse(safe);
  }, { url: API_URL, body });
}

async function main() {
  const cookieStr = getCookieFromArgs();
  const maxPages = getMaxPages();
  const outArg = process.argv.indexOf('--output');
  const outputPath = outArg >= 0 && process.argv[outArg + 1] ? process.argv[outArg + 1] : null;

  const browser = await chromium.launch({
    headless: true,
    channel: 'chrome'
  });
  try {
    const context = await browser.newContext({
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36',
      viewport: { width: 1280, height: 720 }
    });

    if (cookieStr) {
      const cookies = parseCookieString(cookieStr);
      await context.addCookies(cookies);
    }

    const page = await context.newPage();
    await page.goto(ORIGIN + '/site/finances/share_wallets/home?cc_id=1833168468251659', {
      waitUntil: 'domcontentloaded',
      timeout: 30000
    });

    const allList = [];
    let pageNumber = 1;
    let totalPage = 1;
    let totalCount = 0;

    while (true) {
      const res = await fetchPage(page, pageNumber);
      const code = res.code != null ? res.code : res.Code;
      const msg = res.message != null ? res.message : res.Message;
      if (code !== 0) {
        console.error('API error code=%s %s', code, msg || '');
        break;
      }
      const data = res.data != null ? res.data : res.Data || res;
      const list = data.list || data.data || data.adv_list || data.items || data.records || [];
      const arr = Array.isArray(list) ? list : [list];
      totalCount = data.total != null ? +data.total : (data.total_count != null ? +data.total_count : data.totalCount);
      if (data.pagination) {
        const p = data.pagination;
        if (p.total_page != null) totalPage = +p.total_page;
        if (p.totalPage != null) totalPage = +p.totalPage;
      }
      if (totalCount > 0 && totalPage === 1) totalPage = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));
      allList.push(...arr);
      console.error('Page %d: got %d, total %d', pageNumber, arr.length, allList.length);
      if (arr.length < PAGE_SIZE || (totalCount > 0 && allList.length >= totalCount)) break;
      if (maxPages > 0 && pageNumber >= maxPages) break;
      pageNumber++;
      await new Promise(r => setTimeout(r, 300));
    }

    const result = { total_count: allList.length, list: allList };
    const json = JSON.stringify(result, null, 2);
    if (outputPath) {
      fs.writeFileSync(outputPath, json, 'utf8');
      console.error('Saved: %s', outputPath);
    } else {
      console.log(json);
    }
  } finally {
    await browser.close();
  }
}

main().catch(err => {
  console.error(err);
  process.exit(1);
});
