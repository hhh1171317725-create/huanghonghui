#Requires -Version 5.1
# 钱包广告主明细列表：每页 100 条，请求所有页并返回全部数据
# 用法: .\wallet_adv_detail_list_all_pages.ps1
#       .\wallet_adv_detail_list_all_pages.ps1 -MaxPages 5   (仅取前 5 页做测试)
# Cookie/CSRF 过期时请从浏览器重新复制 curl 更新下方变量
#
# 【指纹锁 999999 的解决】
# 服务端会校验 TLS/HTTP 指纹，普通 curl 易被识别。可选两种方式：
# 1) curl-impersonate：下载 Chrome 版（如 https://github.com/lwthiker/curl-impersonate/releases 或
#    https://github.com/depler/curl-impersonate-win），把 curl_chrome*.exe 放到本脚本同目录，或设置
#    $env:CURL_IMPERSONATE = "C:\path\to\curl_chrome_116.exe"；本脚本会优先使用。
# 2) 浏览器版：安装 Node.js 后运行 .\wallet_adv_detail_list_browser.ps1（真实浏览器指纹）。

param(
    [int]$MaxPages = 0
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$baseUrl = "https://business.oceanengine.com/cg_trade/funds_wallet_bff/backend/thrown/agent/wallet/adv_detail_list"
$queryString = "group_id=1833168468251659&is_ebp=false"
$apiUrl = "$baseUrl`?$queryString"
$pageSize = 100

$cookie = "__security_mc_61_s_sdk_crypt_sdk=1d14407e-4675-ac3a; bd_ticket_guard_client_web_domain=2; passport_csrf_token=775e3af1412958d41e3d41dd099019af; passport_csrf_token_default=775e3af1412958d41e3d41dd099019af; s_v_web_id=verify_mjjoel8j_V9GWdQor_fX7m_4MkA_Bb5V_acYTqfH7NNwR; d_ticket=2c6a896deb0cd3c4d3076b63779c262d902bd; n_mh=ymir6J68APSe1AA9Cf4Vf_pxmRkozlGIIo7-BV1-SHY; __security_mc_61_s_sdk_cert_key=4a1cc279-4c78-85d5; is_hit_partitioned_cookie_canary_ss=true; is_hit_partitioned_cookie_canary_ss=true; is_staff_user=false; is_hit_partitioned_cookie_canary=true; is_hit_partitioned_cookie_canary=true; ttcid=a2126b7bb273491691dd2c5d2d56769018; _bd_ticket_crypt_doamin=3; _bd_ticket_crypt_cookie=94f5d0c9dffbccda806ab3abbe5f873e; __security_mc_61_s_sdk_sign_data_key_web_protect=dbc28d71-464d-80b3; __security_server_data_status=1; bd_ticket_guard_client_data=eyJiZC10aWNrZXQtZ3VhcmQtdmVyc2lvbiI6MiwiYmQtdGlja2V0LWd1YXJkLWl0ZXJhdGlvbi12ZXJzaW9uIjoxLCJiZC10aWNrZXQtZ3VhcmQtcmVlLXB1YmxpYy1rZXkiOiJCTTZSSzNZVGpsbkxEa1BENDNLMG0yZ2dwd0s5REdEWXhPZ0c5c1ZmamtKWnArTEptNHlsaTVFYVg5bHM3cW9VOGQxSjczOExCZVJMaDVBTU9vK2kwdUU9IiwiYmQtdGlja2V0LWd1YXJkLXdlYi12ZXJzaW9uIjoyfQ%3D%3D; ttwid=1%7CxILu9Yes8hRRqjfog1OGviHy2war3fLJTYilS5RFQOs%7C1767494528%7C6fc179ca71aa2f44fe8102d1aae91c381c7923911a2b0c057a5e45901492c96c; passport_mfa_token=CjGzCbmvsGJA5yLnVaKsvEwBKeQ3YmzUqDlZxh8SuzeXBSbBxxyTHT8NayJyfMYNo4UbGkoKPAAAAAAAAAAAAABP6OG%2F7Y9EoXAM0ogmCDkmHQwDu3HxqCnjAW7YOWbzEjK%2FRBx7uPKDmTT5KLfPy%2BaRKxDD%2FIUOGPax0WwgAiIBAzgEp%2Fg%3D; sso_uid_tt=4716018b5ffd7b52d9c29adfe1a5f3a0; sso_uid_tt_ss=4716018b5ffd7b52d9c29adfe1a5f3a0; toutiao_sso_user=ffa7a93cbbbaf18edf0237b038ec7484; toutiao_sso_user_ss=ffa7a93cbbbaf18edf0237b038ec7484; sid_ucp_sso_v1=1.0.0-KDI3ZjFmNGE0OTVkZmNkNzEyZDcwNjNhMThiMjdjZDYxYWE1ZmFjMjcKIQiDutDJ98zbAhDOrufKBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIGZmYTdhOTNjYmJiYWYxOGVkZjAyMzdiMDM4ZWM3NDg0; ssid_ucp_sso_v1=1.0.0-KDI3ZjFmNGE0OTVkZmNkNzEyZDcwNjNhMThiMjdjZDYxYWE1ZmFjMjcKIQiDutDJ98zbAhDOrufKBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIGZmYTdhOTNjYmJiYWYxOGVkZjAyMzdiMDM4ZWM3NDg0; __security_mc_61_s_sdk_sign_data_key_sso=9cb94dc9-43a7-9d47; odin_tt=8b786064710abd6c52a242ab593c30581f41fee9034b18441d1b73e9a43270082b3c1184804619c39aabfa21bcd7cb0bca2232e2c06df2d80c37968af7602849; bd_ticket_guard_server_data=eyJ0aWNrZXQiOiJoYXNoLjBWaEZDa2p6NDBXRUNTMEpLTEVvanFPZHpBSDJHdjE1RWZEbmRNdVV4c1E9IiwidHNfc2lnbiI6InRzLjIuYTI4ZGI1MGJiM2FlOTc1MTliMWI5ZTVhNWM2ODUwYTFiNmUzYTcyZWU1MDZlZWIxM2JhNTU5MWUwYzhmOWY0N2M0ZmJlODdkMjMxOWNmMDUzMTg2MjRjZWRhMTQ5MTFjYTQwNmRlZGJlYmVkZGIyZTMwZmNlOGQ0ZmEwMjU3NWQiLCJjbGllbnRfY2VydCI6InB1Yi5CTTZSSzNZVGpsbkxEa1BENDNLMG0yZ2dwd0s5REdEWXhPZ0c5c1ZmamtKWnArTEptNHlsaTVFYVg5bHM3cW9VOGQxSjczOExCZVJMaDVBTU9vK2kwdUU9IiwibG9nX2lkIjoiMjAyNjAxMDQxMDU4MjIwQ0M0QTVERDUxQjhFMUMxNTJDNyIsImNyZWF0ZV90aW1lIjoxNzY3NDk1NTAyfQ%3D%3D; bd_ticket_guard_web_domain=3; sid_guard=951f37110ad91f3bdb5e137d40329d91%7C1767495502%7C5184002%7CThu%2C+05-Mar-2026+02%3A58%3A24+GMT; uid_tt=656ab2ebdf381be3312537ba05a71684; uid_tt_ss=656ab2ebdf381be3312537ba05a71684; uid_tt_ss=656ab2ebdf381be3312537ba05a71684; sid_tt=951f37110ad91f3bdb5e137d40329d91; sessionid=951f37110ad91f3bdb5e137d40329d91; sessionid_ss=951f37110ad91f3bdb5e137d40329d91; sessionid_ss=951f37110ad91f3bdb5e137d40329d91; session_tlb_tag=sttt%7C3%7ClR83EQrZHzvbXhN9QDKdkf_________W-KCtuySFosV9y9mrt4UZpM2MOq6IrT5v4TQR4N0UdTs%3D; session_tlb_tag=sttt%7C3%7ClR83EQrZHzvbXhN9QDKdkf_________W-KCtuySFosV9y9mrt4UZpM2MOq6IrT5v4TQR4N0UdTs%3D; sid_ucp_v1=1.0.0-KGI2OTJmYjBlYjc1YTBmYzYxODI3NjQyY2E5MTUyNzkwMmRlZTE0NjEKGwiDutDJ98zbAhDOrufKBhj6CiAMOAFA6wdIBBoCaGwiIDk1MWYzNzExMGFkOTFmM2JkYjVlMTM3ZDQwMzI5ZDkx; sid_ucp_v1=1.0.0-KGI2OTJmYjBlYjc1YTBmYzYxODI3NjQyY2E5MTUyNzkwMmRlZTE0NjEKGwiDutDJ98zbAhDOrufKBhj6CiAMOAFA6wdIBBoCaGwiIDk1MWYzNzExMGFkOTFmM2JkYjVlMTM3ZDQwMzI5ZDkx; ssid_ucp_v1=1.0.0-KGI2OTJmYjBlYjc1YTBmYzYxODI3NjQyY2E5MTUyNzkwMmRlZTE0NjEKGwiDutDJ98zbAhDOrufKBhj6CiAMOAFA6wdIBBoCaGwiIDk1MWYzNzExMGFkOTFmM2JkYjVlMTM3ZDQwMzI5ZDkx; ssid_ucp_v1=1.0.0-KGI2OTJmYjBlYjc1YTBmYzYxODI3NjQyY2E5MTUyNzkwMmRlZTE0NjEKGwiDutDJ98zbAhDOrufKBhj6CiAMOAFA6wdIBBoCaGwiIDk1MWYzNzExMGFkOTFmM2JkYjVlMTM3ZDQwMzI5ZDkx; tt_scid=WM59WZ5q1aNVUQqC4V0dWobdi0IMlW2zH0DXxlmmmb5OTVJoOW8lpno5VuF4EoND13f0; csrftoken=IHz4aOw4XCIu9OrAA2vUCXaE; csrf_session_id=94f1badb468bebee7cd64c9302c5783e; business-account-center-csrf-secret=951f37110ad91f3bdb5e137d40329d91; business-account-center-csrf-token=MVlgt5Sm-L7If3W_oAIQi19ya91ZOAbrjOjg"

$cookieStr = $cookie.Trim()
function Get-CookieValue($name) {
    foreach ($pair in $cookieStr.Split(';', [StringSplitOptions]::RemoveEmptyEntries)) {
        $kv = $pair.Trim().Split('=', 2, [StringSplitOptions]::RemoveEmptyEntries)
        if ($kv.Count -ge 2 -and $kv[0].Trim() -eq $name) { return $kv[1].Trim() }
    }
    return $null
}
$xCsrfToken = Get-CookieValue 'business-account-center-csrf-token'
if (-not $xCsrfToken) { $xCsrfToken = Get-CookieValue 'csrftoken' }
if (-not $xCsrfToken) { $xCsrfToken = "IHz4aOw4XCIu9OrAA2vUCXaE" }
$xCsrftoken = Get-CookieValue 'csrftoken'
if (-not $xCsrftoken) { $xCsrftoken = "IHz4aOw4XCIu9OrAA2vUCXaE" }

# POST 请求体模板（与 curl --data-raw 一致）
$bodyTemplate = '{"wallet_id":"7576889758635917610","bp_id":"1833168468251659","group_id":"1833168468251659","pageNumber":PAGENUM,"pageSize":PAGESIZE,"query_filter_parameter":{},"is_agent_authorized":true}'
$bodyTemplate = $bodyTemplate -replace 'PAGESIZE', $pageSize

$scriptDir = $PSScriptRoot
if (-not $scriptDir) { $scriptDir = (Get-Location).Path }

# 优先使用 curl-impersonate（Chrome TLS 指纹），绕过服务端指纹锁 999999
$curlExe = $null
if ([string]::IsNullOrEmpty($env:CURL_IMPERSONATE) -eq $false -and (Test-Path -LiteralPath $env:CURL_IMPERSONATE)) {
    $curlExe = $env:CURL_IMPERSONATE
    Write-Host 'Using curl-impersonate (Chrome fingerprint): ' $curlExe -ForegroundColor Cyan
} else {
    $impersonateNames = @('curl_chrome_116.exe','curl_chrome_110.exe','curl_chrome104.exe','curl_chrome99.exe','curl_chrome.exe')
    foreach ($name in $impersonateNames) {
        $candidate = Join-Path $scriptDir $name
        if (Test-Path -LiteralPath $candidate) {
            $curlExe = $candidate
            Write-Host 'Using curl-impersonate (Chrome fingerprint): ' $candidate -ForegroundColor Cyan
            break
        }
    }
}
if (-not $curlExe -and (Get-Command curl.exe -ErrorAction SilentlyContinue)) { $curlExe = 'curl.exe' }
if (-not $scriptDir) { $scriptDir = (Get-Location).Path }
$bodyFile = Join-Path $env:TEMP "wallet_adv_body_$PID.json"
$respFile = Join-Path $env:TEMP "wallet_adv_resp_$PID.json"
$curlConfigFile = Join-Path $env:TEMP "wallet_adv_curl_config_$PID.txt"
$secChUaLine = 'header = "sec-ch-ua: \"Google Chrome\";v=\"137\", \"Chromium\";v=\"137\", \"Not/A)Brand\";v=\"24\""'
$secChUaPlatformLine = 'header = "sec-ch-ua-platform: \"Windows\""'
Set-Content -Path $curlConfigFile -Value $secChUaLine -Encoding ASCII
Add-Content -Path $curlConfigFile -Value $secChUaPlatformLine -Encoding ASCII
$allList = [System.Collections.ArrayList]@()
$pageNumber = 1
$totalPage = 1
$totalCount = 0

try {
    if (-not $curlExe) {
        Write-Host 'curl.exe not found. This script needs curl to avoid 70001.' -ForegroundColor Red
        exit 1
    }
    Write-Host ('Fetching wallet adv list, pageSize=' + $pageSize + '...') -ForegroundColor Cyan
    do {
        $bodyJson = $bodyTemplate -replace 'PAGENUM', $pageNumber
        $bodyJson | Set-Content -Path $bodyFile -Encoding UTF8 -NoNewline
        # 与 Postman 导出 cURL 一致：头顺序、无 x-csrf；sec-ch-ua 通过 -K config 传入避免 Windows 拆参数
        $userAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Safari/537.36'
        $curlArgs = @(
            "-s", "-S", "-K", $curlConfigFile,
            "-X", "POST",
            "-H", "accept: application/json, text/plain, */*",
            "-H", "accept-language: zh-CN,zh;q=0.9",
            "-H", "content-type: application/json",
            "-H", "origin: https://business.oceanengine.com",
            "-H", "priority: u=1, i",
            "-H", "referer: https://business.oceanengine.com/site/finances/share_wallets/home?cc_id=1833168468251659",
            "-H", "sec-ch-ua-mobile: ?0",
            "-H", "sec-fetch-dest: empty",
            "-H", "sec-fetch-mode: cors",
            "-H", "sec-fetch-site: same-origin",
            "-H", "user-agent: $userAgent",
            "-H", "Cookie: $cookieStr",
            "-d", "@$bodyFile",
            "-o", $respFile,
            $apiUrl
        )
        & $curlExe @curlArgs | Out-Null
        $raw = Get-Content -Path $respFile -Raw -Encoding UTF8 -ErrorAction Stop
        $response = $raw | ConvertFrom-Json

        # 兼容多种返回结构：code 可能为 .code 或 .Code（PowerShell 解析 JSON 有时会帕斯卡命名）
        $code = $response.code
        if ($null -eq $code) { $code = $response.Code }
        if ($null -eq $code -and $response.PSObject.Properties['err_no']) { $code = $response.err_no }
        $msg = $response.message; if ($null -eq $msg) { $msg = $response.Message }
        if ($null -ne $code -and $code -ne 0) {
            Write-Host ('API error code=' + $code + ' ' + $msg) -ForegroundColor Red
            if ($code -eq 70001) { Write-Host 'Login/auth failed. Please refresh the page in browser and copy the latest Cookie into the script.' -ForegroundColor Yellow }
            break
        }

        $data = $response.data
        if ($null -eq $data) { $data = $response.Data }
        if (-not $data) {
            $data = $response
        }
        if (-not $data) {
            $tsDebug = Get-Date -Format 'yyyyMMdd_HHmmss'
            $debugFile = Join-Path $scriptDir ('wallet_api_raw_response_' + $tsDebug + '.json')
            $response | ConvertTo-Json -Depth 15 | Set-Content -Path $debugFile -Encoding UTF8
            Write-Host ('No data. Raw response saved to: ' + $debugFile) -ForegroundColor Yellow
            break
        }

        $list = $null
        if ($data.PSObject.Properties['list'])        { $list = $data.list }
        elseif ($data.PSObject.Properties['data'])     { $list = $data.data }
        elseif ($data.PSObject.Properties['adv_list']) { $list = $data.adv_list }
        elseif ($data.PSObject.Properties['items'])    { $list = $data.items }
        elseif ($data.PSObject.Properties['records']) { $list = $data.records }
        if (-not $list) { $list = @() }
        if ($list -isnot [Array]) { $list = @($list) }

        if ($pageNumber -eq 1 -and $list.Count -eq 0) {
            $tsDebug = Get-Date -Format 'yyyyMMdd_HHmmss'
            $debugFile = Join-Path $scriptDir ('wallet_api_raw_response_' + $tsDebug + '.json')
            $response | ConvertTo-Json -Depth 15 | Set-Content -Path $debugFile -Encoding UTF8
            Write-Host ('Page1 empty. Raw response saved: ' + $debugFile) -ForegroundColor Yellow
        }

        $totalCount = 0
        if ($data.PSObject.Properties['total'])       { $totalCount = [int]$data.total }
        elseif ($data.PSObject.Properties['total_count']) { $totalCount = [int]$data.total_count }
        elseif ($data.PSObject.Properties['totalCount']) { $totalCount = [int]$data.totalCount }
        if ($data.pagination) {
            $p = $data.pagination
            if ($p.PSObject.Properties['total'])      { $totalCount = [int]$p.total }
            if ($p.PSObject.Properties['total_count']) { $totalCount = [int]$p.total_count }
            if ($p.PSObject.Properties['total_page'])  { $totalPage = [int]$p.total_page }
            if ($p.PSObject.Properties['totalPage'])   { $totalPage = [int]$p.totalPage }
        }
        if ($totalCount -gt 0 -and $totalPage -eq 1) {
            $totalPage = [Math]::Max(1, [Math]::Ceiling($totalCount / $pageSize))
        }

        foreach ($item in $list) { [void]$allList.Add($item) }
        Write-Host ('Page ' + $pageNumber + ': got ' + $list.Count + ', total ' + $allList.Count) -NoNewline
        if ($totalCount -gt 0) { Write-Host (' / ' + $totalCount) } else { Write-Host '' }

        $hasMore = $list.Count -ge $pageSize
        if ($totalCount -gt 0) { $hasMore = $allList.Count -lt $totalCount }
        if (-not $hasMore -or $list.Count -eq 0) { break }
        if ($MaxPages -gt 0 -and $pageNumber -ge $MaxPages) { Write-Host ('MaxPages=' + $MaxPages + ', stop.') -ForegroundColor Gray; break }
        $pageNumber++
        Start-Sleep -Milliseconds 300
    } while ($true)

    foreach ($f in @($bodyFile, $respFile, $curlConfigFile)) { if ([string]::IsNullOrEmpty($f) -eq $false -and (Test-Path -LiteralPath $f)) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue } }
    Write-Host ''
    Write-Host ('Total rows: ' + $allList.Count) -ForegroundColor Green

    $ts = Get-Date -Format "yyyyMMdd_HHmmss"
    $outDir = if ([string]::IsNullOrEmpty($scriptDir)) { (Get-Location).Path } else { $scriptDir }
    $exportDir = Join-Path $outDir "folder"
    if ([string]::IsNullOrEmpty($exportDir) -eq $false) {
        try { if (-not (Test-Path -LiteralPath $exportDir)) { New-Item -ItemType Directory -Path $exportDir -Force | Out-Null } } catch {}
    }
    $outJson = Join-Path $exportDir ('wallet_adv_detail_list_all_' + $ts + '.json')
    if (-not [string]::IsNullOrEmpty($outJson)) { @{ total_count = $allList.Count; list = $allList } | ConvertTo-Json -Depth 20 | Set-Content -Path $outJson -Encoding UTF8 }
    if ($outJson) { Write-Host ('Saved: ' + $outJson) -ForegroundColor Gray }

    # 生成 Excel：将每条记录展平为一行，列名从第一条数据的属性推断
    $outXlsx = if ($exportDir) { Join-Path $exportDir ('wallet_adv_detail_list_' + $ts + '.xlsx') } else { $null }
    $outCsv = if ($exportDir) { Join-Path $exportDir ('wallet_adv_detail_list_' + $ts + '.csv') } else { $null }
    $exportedXlsx = $false

    if ($allList.Count -gt 0) {
        $colNames = [System.Collections.ArrayList]@()
        foreach ($p in $allList[0].PSObject.Properties) { [void]$colNames.Add($p.Name) }
        $rows = [System.Collections.ArrayList]@()
        $idx = 0
        foreach ($item in $allList) {
            $idx++
            $row = [ordered]@{ No = $idx }
            foreach ($col in $colNames) {
                $val = $item.PSObject.Properties[$col].Value
                if ($null -eq $val) { $row[$col] = '' }
                elseif ($val -is [Array] -or $val -is [System.Collections.IEnumerable]) {
                    $row[$col] = ($val | ForEach-Object { $_.ToString() }) -join '; '
                }
                elseif ($val -is [PSCustomObject] -or $val -is [System.Management.Automation.PSCustomObject]) {
                    $row[$col] = ($val | ConvertTo-Json -Compress -Depth 3)
                }
                else { $row[$col] = $val }
            }
            [void]$rows.Add([PSCustomObject]$row)
        }
        $headers = @('No') + @($colNames)

        if (Get-Module -ListAvailable -Name ImportExcel) {
            try {
                Import-Module ImportExcel -ErrorAction Stop
                $rows | Export-Excel -Path $outXlsx -WorksheetName 'WalletAdvList' -AutoSize -FreezeTopRow -BoldTopRow
                $exportedXlsx = $true
            } catch {}
        }
        if (-not $exportedXlsx) {
            try {
                $xl = New-Object -ComObject Excel.Application
                $xl.Visible = $false
                $xl.DisplayAlerts = $false
                $wb = $xl.Workbooks.Add()
                $ws = $wb.Worksheets.Item(1)
                $ws.Name = 'WalletAdvList'
                for ($c = 0; $c -lt $headers.Count; $c++) { $ws.Cells.Item(1, $c + 1) = $headers[$c] }
                $rowNum = 1
                foreach ($r in $rows) {
                    $rowNum++
                    for ($c = 0; $c -lt $headers.Count; $c++) {
                        $h = $headers[$c]
                        $cellVal = $r.PSObject.Properties[$h].Value
                        if ($null -eq $cellVal) { $cellVal = '' }
                        $ws.Cells.Item($rowNum, $c + 1) = $cellVal
                    }
                }
                $wb.SaveAs($outXlsx, 51)
                $wb.Close($false)
                $xl.Quit()
                [System.Runtime.Interopservices.Marshal]::ReleaseComObject($ws) | Out-Null
                [System.Runtime.Interopservices.Marshal]::ReleaseComObject($wb) | Out-Null
                [System.Runtime.Interopservices.Marshal]::ReleaseComObject($xl) | Out-Null
                $exportedXlsx = $true
            } catch {
                $csvContent = ($rows | ConvertTo-Csv -NoTypeInformation | Out-String)
                $utf8Bom = New-Object System.Text.UTF8Encoding $true
                [System.IO.File]::WriteAllText($outCsv, $csvContent, $utf8Bom)
                Write-Host ('Excel COM failed, CSV: ' + $outCsv) -ForegroundColor Yellow
            }
        }
        Write-Host ''
        if ($exportedXlsx) { Write-Host ('Excel: ' + $outXlsx) -ForegroundColor Green } else { Write-Host ('CSV: ' + $outCsv) -ForegroundColor Gray }
    }

    $result = [PSCustomObject]@{
        total_count = $allList.Count
        list        = $allList
    }
    $result
}
catch {
    Write-Host ('Request failed: ' + $_) -ForegroundColor Red
    foreach ($f in @($bodyFile, $respFile, $curlConfigFile)) { if ([string]::IsNullOrEmpty($f) -eq $false -and (Test-Path -LiteralPath $f)) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue } }
    exit 1
}
