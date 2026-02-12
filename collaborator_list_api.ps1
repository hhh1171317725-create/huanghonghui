#Requires -Version 5.1
param([int]$MaxPages = 2)
# 调用巨量引擎「协作成员列表」接口，解析返回数据并导出为 Excel
# 若 Cookie/CSRF 过期，请从浏览器重新复制 curl 后更新下方 $cookie 和（可选）$xCsrfToken
#
# 【指纹锁 401/999999 的解决】
# 服务端会校验 TLS/浏览器指纹，用 PowerShell Invoke-RestMethod 易被识别。可选：
# 1) curl-impersonate：把 curl_chrome*.exe 放到本脚本同目录，或设置 $env:CURL_IMPERSONATE；本脚本会优先使用。
# 2) 详见 钱包脚本指纹锁说明.md（同一套方案适用于协作成员接口）。

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 从你提供的 cURL 解析：URL、Cookie、x-csrf-token
# 每页条数、请求页数（0=仅第1页）
$pageSize = 100
$maxPages = $MaxPages
$baseUrl = "https://business.oceanengine.com/account_node/api/account/collaborator/list?cc_account_id=1833168468251659&status=1"

$cookie = @'
gr_user_id=bb23e699-31a2-432c-9428-e668bec883ab; grwng_uid=60e00e12-1d31-4bc2-820e-f3ab1ef681e9; d_ticket=62a1d7937fcc19a6f67c153384ef1b7a017bc; n_mh=ymir6J68APSe1AA9Cf4Vf_pxmRkozlGIIo7-BV1-SHY; is_hit_partitioned_cookie_canary_ss=true; is_hit_partitioned_cookie_canary_ss=true; is_hit_partitioned_cookie_canary=true; is_hit_partitioned_cookie_canary=true; bd_ticket_guard_client_web_domain=2; _bd_ticket_crypt_doamin=3; __security_server_data_status=1; is_staff_user=false; ttcid=0d7345c4c1834ac1acd08775f111bf7526; tt_scid=Hl9zdFE6lyZIEktbTUBavdyDZ0xvRMLkockZ31orODz-HFRfiapxuitGLV8jaKjm7b8c; passport_csrf_token=fbbd48e3d08ec6ae102796a69d18cb11; passport_csrf_token_default=fbbd48e3d08ec6ae102796a69d18cb11; _bd_ticket_crypt_cookie=0a777921deac973838894739a81459a5; __security_mc_61_s_sdk_sign_data_key_web_protect=67207460-4961-9722; bd_ticket_guard_client_data=eyJiZC10aWNrZXQtZ3VhcmQtdmVyc2lvbiI6MiwiYmQtdGlja2V0LWd1YXJkLWl0ZXJhdGlvbi12ZXJzaW9uIjoxLCJiZC10aWNrZXQtZ3VhcmQtcmVlLXB1YmxpYy1rZXkiOiJCQTFzMzVOcEFKQXkzN0xwL3FoRlprT2x5dU1TNHg2NExCVDlYTEFkMWxUWGFYenlTWlRMaWxFYnpHN3Q5dWdjV2I3d3BQRFJJek9XMVM4WEdGZDI2R3M9IiwiYmQtdGlja2V0LWd1YXJkLXdlYi12ZXJzaW9uIjoyfQ%3D%3D; ttwid=1%7Cdxk_vCLpwqZ_nSAehbG3O7PZkMZ5G2qPOOuP311swXc%7C1767968857%7C8fd4f6d0769a6d81bd47d9bcf5158cbd4023af5bd769a67e457f83598842cad0; passport_mfa_token=CjGN6rNSSW7xo1QREfB2koamZqouqKCtyRnHxJZvXiZ8I%2FqSNXkjVm3rkHDf8t79tcAtGkoKPAAAAAAAAAAAAABP7oh5AsbPZ1EGn1Ggi3lTZBuY694kO0FKnmkwCdmjU0guFeZ4%2F2gNI4ZgBpqizITaEhDjuYYOGPax0WwgAiIBA4XxYsA%3D; sso_uid_tt=38fb348076fed0a9377f126bc1e86686; sso_uid_tt_ss=38fb348076fed0a9377f126bc1e86686; toutiao_sso_user=4a56f56d6429ecd3498edb53b8e8c1f4; toutiao_sso_user_ss=4a56f56d6429ecd3498edb53b8e8c1f4; sid_ucp_sso_v1=1.0.0-KDA4NTVmYTczOTlhNmY4MzA5NzkwYTg2OWI0NzEyOGI3NmFhZGU0NGUKIQiDutDJ98zbAhDooITLBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIDRhNTZmNTZkNjQyOWVjZDM0OThlZGI1M2I4ZThjMWY0; ssid_ucp_sso_v1=1.0.0-KDA4NTVmYTczOTlhNmY4MzA5NzkwYTg2OWI0NzEyOGI3NmFhZGU0NGUKIQiDutDJ98zbAhDooITLBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIDRhNTZmNTZkNjQyOWVjZDM0OThlZGI1M2I4ZThjMWY0; __security_mc_61_s_sdk_sign_data_key_sso=56f75aeb-4a09-af9a; odin_tt=d4a3373ac4cf79c4e68cbb8657c0cb23fa73cb3dcd12fb0303a79d90c5298cd8052351098abe8a4605954f8f00f94f00905829e573fe50af376f869c02075e66; bd_ticket_guard_server_data=eyJ0aWNrZXQiOiJoYXNoLjFlYU9qdVBTUVJKckxmdjZLWVFaVXdiMFhNazVvY2MxMk5xc0FpZGhMRkE9IiwidHNfc2lnbiI6InRzLjIuZWFhODRlMjg0MDNjZGI1MDhjOTNjYjZiMDgzNzBmYjI1YzYyNjE3NzhhYmU5MTc5OWI4ZDNmZjRjMTQ0YTkzOWM0ZmJlODdkMjMxOWNmMDUzMTg2MjRjZWRhMTQ5MTFjYTQwNmRlZGJlYmVkZGIyZTMwZmNlOGQ0ZmEwMjU3NWQiLCJjbGllbnRfY2VydCI6InB1Yi5CQTFzMzVOcEFKQXkzN0xwL3FoRlprT2x5dU1TNHg2NExCVDlYTEFkMWxUWGFYenlTWlRMaWxFYnpHN3Q5dWdjV2I3d3BQRFJJek9XMVM4WEdGZDI2R3M9IiwibG9nX2lkIjoiMjAyNjAxMDkyMjI3NTJBNEY4ODEzQzUwOTUwRDgyMjRBMiIsImNyZWF0ZV90aW1lIjoxNzY3OTY4ODcyfQ%3D%3D; bd_ticket_guard_web_domain=3; sid_guard=6a399d5ed41fe9143ad94065c71df512%7C1767968872%7C5184002%7CTue%2C+10-Mar-2026+14%3A27%3A54+GMT; uid_tt=f921dcc916f8d29280fbc569ff10e8d2; uid_tt_ss=f921dcc916f8d29280fbc569ff10e8d2; uid_tt_ss=f921dcc916f8d29280fbc569ff10e8d2; sid_tt=6a399d5ed41fe9143ad94065c71df512; sessionid=6a399d5ed41fe9143ad94065c71df512; sessionid_ss=6a399d5ed41fe9143ad94065c71df512; sessionid_ss=6a399d5ed41fe9143ad94065c71df512; session_tlb_tag=sttt%7C1%7CajmdXtQf6RQ62UBlxx31Ev_________otF_5s181wyI_4xQqrCpo0BINmhQ85X3msOwp9dpskoM%3D; session_tlb_tag=sttt%7C1%7CajmdXtQf6RQ62UBlxx31Ev_________otF_5s181wyI_4xQqrCpo0BINmhQ85X3msOwp9dpskoM%3D; sid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; sid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; ssid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; ssid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; aefa4e5d2593305f_gr_last_sent_cs1=1835145312499332; aefa4e5d2593305f_gr_cs1=1835145312499332; csrftoken=TcLUG03YTigHq2TCr4ZKuqpN; csrf_session_id=0f73694a3177c0b0646422f29aab90d9; business-account-center-csrf-secret=6a399d5ed41fe9143ad94065c71df512; business-account-center-csrf-token=DYiEUjZz-sN5o6sg2Oaq72h_bVxki2llspYk
'@

# 你提供的 cURL 中的 x-csrf-token 请求头（必须与当前会话一致）
$xCsrfTokenHeader = "9afd893d37cf7f9c6239bea50fcf089211770650777"

$cookieStr = $cookie.Trim()
# 仅当未显式设置时从 Cookie 解析；显式设置时不再覆盖
$csrfFromCookie = $null
foreach ($pair in $cookieStr.Split(';', [StringSplitOptions]::RemoveEmptyEntries)) {
    $kv = $pair.Trim().Split('=', 2, [StringSplitOptions]::RemoveEmptyEntries)
    if ($kv.Count -ge 2 -and $kv[0].Trim() -eq 'business-account-center-csrf-token') {
        $csrfFromCookie = $kv[1].Trim()
        break
    }
}
$tokenForRequest = $xCsrfTokenHeader
if ([string]::IsNullOrWhiteSpace($tokenForRequest)) { $tokenForRequest = $csrfFromCookie }
if ([string]::IsNullOrWhiteSpace($tokenForRequest)) { $tokenForRequest = 'e0b7a3a0c6e32d89838875ccd581e6f911770694676' }

$headers = @{
    "accept"             = "application/json, text/plain, */*"
    "accept-language"    = "zh-CN,zh;q=0.9,en-CN;q=0.8,en;q=0.7"
    "origin"             = "https://business.oceanengine.com"
    "priority"           = "u=1, i"
    "referer"            = "https://business.oceanengine.com/site/setting/member?cc_id=1833168468251659"
    "sec-ch-ua"          = '"Not(A:Brand";v="99", "Google Chrome";v="133", "Chromium";v="133"'
    "sec-ch-ua-mobile"   = "?0"
    "sec-ch-ua-platform" = '"Windows"'
    "sec-fetch-dest"     = "empty"
    "sec-fetch-mode"     = "cors"
    "sec-fetch-site"     = "same-origin"
    "user-agent"         = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36"
    "x-csrf-token"       = $tokenForRequest
    "Cookie"             = $cookieStr
}

$outDir = $PSScriptRoot
if (-not $outDir) { $outDir = (Get-Location).Path }
$exportDir = Join-Path $outDir "folder"
if (-not (Test-Path -LiteralPath $exportDir)) { New-Item -ItemType Directory -Path $exportDir -Force | Out-Null }

# 优先使用 curl-impersonate（Chrome TLS 指纹），绕过服务端指纹锁
$curlExe = $null
if ($env:CURL_IMPERSONATE -and (Test-Path -LiteralPath $env:CURL_IMPERSONATE)) {
    $curlExe = $env:CURL_IMPERSONATE
    Write-Host "Using curl-impersonate (Chrome fingerprint): $curlExe" -ForegroundColor Cyan
} else {
    $impersonateNames = @('curl_chrome_116.exe','curl_chrome_110.exe','curl_chrome104.exe','curl_chrome99.exe','curl_chrome.exe')
    foreach ($name in $impersonateNames) {
        $candidate = Join-Path $outDir $name
        if (Test-Path -LiteralPath $candidate) {
            $curlExe = $candidate
            Write-Host "Using curl-impersonate (Chrome fingerprint): $candidate" -ForegroundColor Cyan
            break
        }
    }
}
if (-not $curlExe -and (Get-Command curl.exe -ErrorAction SilentlyContinue)) {
    $curlExe = 'curl.exe'
    Write-Host "Using system curl.exe" -ForegroundColor Cyan
}

try {
    Write-Host "page_size=$pageSize, maxPages=$maxPages" -ForegroundColor Cyan
    Write-Host "x-csrf-token: $tokenForRequest" -ForegroundColor Gray

    $allList = [System.Collections.ArrayList]@()
    $totalCount = 0
    $pageNo = 1
    $pagesToFetch = if ($maxPages -gt 0) { $maxPages } else { 1 }

    while ($pageNo -le $pagesToFetch) {
        $apiUrl = "${baseUrl}&page_no=$pageNo&page_size=$pageSize"
        Write-Host "Requesting page $pageNo : $apiUrl" -ForegroundColor Cyan

        if ($curlExe) {
            $curlArgs = @(
                "-s", "-S",
                "-H", "accept: application/json, text/plain, */*",
                "-H", "accept-language: zh-CN,zh;q=0.9,en-CN;q=0.8,en;q=0.7",
                "-H", "priority: u=1, i",
                "-H", "referer: https://business.oceanengine.com/site/setting/member?cc_id=1833168468251659",
                "-H", "sec-ch-ua: `"Not(A:Brand`";v=`"99`", `"Google Chrome`";v=`"133`", `"Chromium`";v=`"133`"",
                "-H", "sec-ch-ua-mobile: ?0",
                "-H", "sec-ch-ua-platform: `"Windows`"",
                "-H", "sec-fetch-dest: empty",
                "-H", "sec-fetch-mode: cors",
                "-H", "sec-fetch-site: same-origin",
                "-H", "user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36",
                "-H", "x-csrf-token: $tokenForRequest",
                "-H", "Cookie: $cookieStr",
                $apiUrl
            )
            $psi = New-Object System.Diagnostics.ProcessStartInfo
            $psi.FileName = $curlExe
            $psi.Arguments = ($curlArgs | ForEach-Object { if ($_ -match '[\s&]') { "`"$_`"" } else { $_ } }) -join ' '
            $psi.RedirectStandardOutput = $true
            $psi.RedirectStandardError = $true
            $psi.UseShellExecute = $false
            $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
            $p = [System.Diagnostics.Process]::Start($psi)
            $raw = $p.StandardOutput.ReadToEnd()
            $p.WaitForExit(15000)
            if (-not $raw) {
                $err = $p.StandardError.ReadToEnd()
                throw "curl produced no output. ExitCode=$($p.ExitCode). stderr: $err"
            }
            $idx = $raw.IndexOf('{"code":')
            if ($idx -lt 0) { $idx = $raw.IndexOf('{') }
            if ($idx -ge 0) { $raw = $raw.Substring($idx) }
            try {
                $response = $raw | ConvertFrom-Json
            } catch {
                [System.IO.File]::WriteAllText((Join-Path $exportDir "collaborator_raw_fail.txt"), $raw, [System.Text.Encoding]::UTF8)
                throw "JSON parse failed. Raw saved to collaborator_raw_fail.txt: $_"
            }
        } else {
            $response = Invoke-RestMethod -Uri $apiUrl -Method Get -Headers $headers -ErrorAction Stop
        }

        if ($response.code -ne 0 -and $response.code -ne 200) {
            Write-Host "API error code=$($response.code) page=$pageNo" -ForegroundColor Red
            break
        }
        $pageList = @()
        if ($response.data -and $response.data.list) {
            $pageList = @($response.data.list)
            if ($pageList.Count -eq 1 -and $pageList[0] -eq $null) { $pageList = @() }
        }
        if ($response.data -and $response.data.PSObject.Properties['total']) {
            $totalCount = [int]$response.data.total
        }
        foreach ($item in $pageList) { [void]$allList.Add($item) }
        Write-Host "  Page $pageNo : got $($pageList.Count), total so far: $($allList.Count)" -ForegroundColor Gray
        if ($pageList.Count -lt $pageSize) { break }
        $pageNo++
        Start-Sleep -Milliseconds 300
    }

    Write-Host ""
    Write-Host "--- Summary ---" -ForegroundColor Yellow
    Write-Host "code   : 200"
    Write-Host "list: $($allList.Count) items" -ForegroundColor Cyan
    if ($totalCount -gt 0) { Write-Host "total_count: $totalCount" -ForegroundColor Gray }

    $list = @($allList)
    $outJson = Join-Path $exportDir ("collaborator_api_response_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".json")
    @{ code = 200; message = "success"; data = @{ list = $list; total = $totalCount } } | ConvertTo-Json -Depth 20 | Set-Content -Path $outJson -Encoding UTF8
    Write-Host "Saved JSON: $outJson" -ForegroundColor Gray

    # 导出 Excel
    $ts = Get-Date -Format "yyyyMMdd_HHmmss"
    $outXlsx = Join-Path $exportDir ("collaborator_list_" + $ts + ".xlsx")
    $outCsv = Join-Path $exportDir ("collaborator_list_" + $ts + ".csv")
    $exportedXlsx = $false

    if ($list.Count -gt 0) {
        $colNames = [System.Collections.ArrayList]@()
        foreach ($p in $list[0].PSObject.Properties) { [void]$colNames.Add($p.Name) }
        $rows = [System.Collections.ArrayList]@()
        $idx = 0
        foreach ($item in $list) {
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
                $rows | Export-Excel -Path $outXlsx -WorksheetName 'CollaboratorList' -AutoSize -FreezeTopRow -BoldTopRow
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
                $ws.Name = 'CollaboratorList'
                for ($c = 0; $c -lt $headers.Count; $c++) { $ws.Cells.Item(1, $c + 1) = $headers[$c] }
                for ($c = 0; $c -lt $headers.Count; $c++) {
                    $h = $headers[$c]
                    if ($h -match "id$|_id$|^id") { $ws.Cells.Item(1, $c + 1).EntireColumn.NumberFormat = "@" }
                }
                $rowNum = 1
                foreach ($r in $rows) {
                    $rowNum++
                    for ($c = 0; $c -lt $headers.Count; $c++) {
                        $h = $headers[$c]
                        $cellVal = $r.PSObject.Properties[$h].Value
                        if ($null -eq $cellVal) { $cellVal = "" }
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
                Write-Host "Excel COM failed, CSV saved: $outCsv" -ForegroundColor Yellow
            }
        }
        if ($exportedXlsx) { Write-Host "Excel saved: $outXlsx" -ForegroundColor Green } else { Write-Host "CSV saved: $outCsv" -ForegroundColor Gray }
    } else {
        Write-Host "No list data to export. Check API code/message or cookie." -ForegroundColor Yellow
    }
    if ($outJson -and (Test-Path -LiteralPath $outJson)) { Remove-Item -LiteralPath $outJson -Force; Write-Host "Removed temp JSON: $outJson" -ForegroundColor Gray }
}
catch {
    Write-Host "Request failed: $_" -ForegroundColor Red
    if ($_.Exception.Response) {
        $reader = [System.IO.StreamReader]::new($_.Exception.Response.GetResponseStream())
        $body = $reader.ReadToEnd()
        $reader.Dispose()
        Write-Host "Response body:"
        Write-Host $body
    }
    exit 1
}
