#Requires -Version 5.1
# 按日期拉取「前一天的视频」列表，page_size=100，导出 Excel。
# 日期码格式：YYMMDD，如今天 2月10日 输入 260210，明天输入 260211；会拉取该日「前一天」的视频。
# Usage: .\video_list_all_pages_to_excel.ps1 -DateCode "260210"           (拉取 2月9日 的视频，file_name=260210-四翼鸟)
#        .\video_list_all_pages_to_excel.ps1 -DateCode "260210" -MaxPages 5
#        .\video_list_all_pages_to_excel.ps1 -DateCode "260211"            (拉取 2月10日 的视频)

param(
    [string]$DateCode = "",
    [int]$MaxPages = 50
)
$DateCode = [string]$DateCode
if ([string]::IsNullOrWhiteSpace($DateCode) -and $args.Count -gt 0) { $DateCode = [string]$args[0] }
if ([string]::IsNullOrWhiteSpace($DateCode) -and $env:VIDEO_DATE_CODE) { $DateCode = [string]$env:VIDEO_DATE_CODE }
$_dateFile = Join-Path (if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }) "video_date_code.txt"
if ([string]::IsNullOrWhiteSpace($DateCode) -and (Test-Path -LiteralPath $_dateFile)) {
    $_line = Get-Content -Path $_dateFile -TotalCount 1 -ErrorAction SilentlyContinue
    if ($_line) { $DateCode = [string]$_line.Trim() }
}
if ([string]::IsNullOrWhiteSpace($DateCode)) {
    $d = Get-Date
    $DateCode = "{0:D2}{1:D2}{2:D2}" -f ($d.Year % 100), $d.Month, $d.Day
}

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$apiUrl = ("https://business.oceanengine.com/nbs/api/bm/video/list?group_id=1833168468251659").Trim().TrimStart([char]0xFEFF)
$pageSize = 100

# 解析日期码 YYMMDD -> 当天日期，并计算前一天
$dc = ($DateCode.Trim() -replace '[^0-9]', '')
if ($dc.Length -lt 6) {
    $d = Get-Date
    $DateCode = "{0:D2}{1:D2}{2:D2}" -f ($d.Year % 100), $d.Month, $d.Day
    $dc = $DateCode
}
if ($dc.Length -lt 6) { Write-Host "DateCode should be 6 digits, e.g. 260210" -ForegroundColor Red; exit 1 }
$yy = [int]($dc.Substring(0, 2))
$mm = [int]($dc.Substring(2, 2))
$dd = [int]($dc.Substring(4, 2))
$year = 2000 + $yy
$todayDt = [DateTime]::new($year, $mm, $dd)
$prevDt = $todayDt.AddDays(-1)
$metricsStartTime = $prevDt.ToString("yyyy-MM-dd 00:00:00")
$metricsEndTime   = $todayDt.ToString("yyyy-MM-dd 00:00:00")
$fileSuffix = "-" + [char]0x56DB + [char]0x7FFC + [char]0x9E1F
$fileName = if ($DateCode -match '^[0-9]+$') { $DateCode + $fileSuffix } else { $DateCode.Trim() }
if (-not $fileName.EndsWith($fileSuffix)) { $fileName = $fileName + $fileSuffix }

$cookie = "gr_user_id=bb23e699-31a2-432c-9428-e668bec883ab; grwng_uid=60e00e12-1d31-4bc2-820e-f3ab1ef681e9; d_ticket=62a1d7937fcc19a6f67c153384ef1b7a017bc; n_mh=ymir6J68APSe1AA9Cf4Vf_pxmRkozlGIIo7-BV1-SHY; is_hit_partitioned_cookie_canary_ss=true; is_hit_partitioned_cookie_canary_ss=true; is_hit_partitioned_cookie_canary=true; is_hit_partitioned_cookie_canary=true; bd_ticket_guard_client_web_domain=2; _bd_ticket_crypt_doamin=3; __security_server_data_status=1; is_staff_user=false; ttcid=0d7345c4c1834ac1acd08775f111bf7526; tt_scid=Hl9zdFE6lyZIEktbTUBavdyDZ0xvRMLkockZ31orODz-HFRfiapxuitGLV8jaKjm7b8c; passport_csrf_token=fbbd48e3d08ec6ae102796a69d18cb11; passport_csrf_token_default=fbbd48e3d08ec6ae102796a69d18cb11; _bd_ticket_crypt_cookie=0a777921deac973838894739a81459a5; __security_mc_61_s_sdk_sign_data_key_web_protect=67207460-4961-9722; bd_ticket_guard_client_data=eyJiZC10aWNrZXQtZ3VhcmQtdmVyc2lvbiI6MiwiYmQtdGlja2V0LWd1YXJkLWl0ZXJhdGlvbi12ZXJzaW9uIjoxLCJiZC10aWNrZXQtZ3VhcmQtcmVlLXB1YmxpYy1rZXkiOiJCQTFzMzVOcEFKQXkzN0xwL3FoRlprT2x5dU1TNHg2NExCVDlYTEFkMWxUWGFYenlTWlRMaWxFYnpHN3Q5dWdjV2I3d3BQRFJJek9XMVM4WEdGZDI2R3M9IiwiYmQtdGlja2V0LWd1YXJkLXdlYi12ZXJzaW9uIjoyfQ%3D%3D; ttwid=1%7Cdxk_vCLpwqZ_nSAehbG3O7PZkMZ5G2qPOOuP311swXc%7C1767968857%7C8fd4f6d0769a6d81bd47d9bcf5158cbd4023af5bd769a67e457f83598842cad0; passport_mfa_token=CjGN6rNSSW7xo1QREfB2koamZqouqKCtyRnHxJZvXiZ8I%2FqSNXkjVm3rkHDf8t79tcAtGkoKPAAAAAAAAAAAAABP7oh5AsbPZ1EGn1Ggi3lTZBuY694kO0FKnmkwCdmjU0guFeZ4%2F2gNI4ZgBpqizITaEhDjuYYOGPax0WwgAiIBA4XxYsA%3D; sso_uid_tt=38fb348076fed0a9377f126bc1e86686; sso_uid_tt_ss=38fb348076fed0a9377f126bc1e86686; toutiao_sso_user=4a56f56d6429ecd3498edb53b8e8c1f4; toutiao_sso_user_ss=4a56f56d6429ecd3498edb53b8e8c1f4; sid_ucp_sso_v1=1.0.0-KDA4NTVmYTczOTlhNmY4MzA5NzkwYTg2OWI0NzEyOGI3NmFhZGU0NGUKIQiDutDJ98zbAhDooITLBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIDRhNTZmNTZkNjQyOWVjZDM0OThlZGI1M2I4ZThjMWY0; ssid_ucp_sso_v1=1.0.0-KDA4NTVmYTczOTlhNmY4MzA5NzkwYTg2OWI0NzEyOGI3NmFhZGU0NGUKIQiDutDJ98zbAhDooITLBhj6CiAMMJ6n3rsGOAFA6wdIBhoCbGYiIDRhNTZmNTZkNjQyOWVjZDM0OThlZGI1M2I4ZThjMWY0; __security_mc_61_s_sdk_sign_data_key_sso=56f75aeb-4a09-af9a; odin_tt=d4a3373ac4cf79c4e68cbb8657c0cb23fa73cb3dcd12fb0303a79d90c5298cd8052351098abe8a4605954f8f00f94f00905829e573fe50af376f869c02075e66; bd_ticket_guard_server_data=eyJ0aWNrZXQiOiJoYXNoLjFlYU9qdVBTUVJKckxmdjZLWVFaVXdiMFhNazVvY2MxMk5xc0FpZGhMRkE9IiwidHNfc2lnbiI6InRzLjIuZWFhODRlMjg0MDNjZGI1MDhjOTNjYjZiMDgzNzBmYjI1YzYyNjE3NzhhYmU5MTc5OWI4ZDNmZjRjMTQ0YTkzOWM0ZmJlODdkMjMxOWNmMDUzMTg2MjRjZWRhMTQ5MTFjYTQwNmRlZGJlYmVkZGIyZTMwZmNlOGQ0ZmEwMjU3NWQiLCJjbGllbnRfY2VydCI6InB1Yi5CQTFzMzVOcEFKQXkzN0xwL3FoRlprT2x5dU1TNHg2NExCVDlYTEFkMWxUWGFYenlTWlRMaWxFYnpHN3Q5dWdjV2I3d3BQRFJJek9XMVM4WEdGZDI2R3M9IiwibG9nX2lkIjoiMjAyNjAxMDkyMjI3NTJBNEY4ODEzQzUwOTUwRDgyMjRBMiIsImNyZWF0ZV90aW1lIjoxNzY3OTY4ODcyfQ%3D%3D; bd_ticket_guard_web_domain=3; sid_guard=6a399d5ed41fe9143ad94065c71df512%7C1767968872%7C5184002%7CTue%2C+10-Mar-2026+14%3A27%3A54+GMT; uid_tt=f921dcc916f8d29280fbc569ff10e8d2; uid_tt_ss=f921dcc916f8d29280fbc569ff10e8d2; uid_tt_ss=f921dcc916f8d29280fbc569ff10e8d2; sid_tt=6a399d5ed41fe9143ad94065c71df512; sessionid=6a399d5ed41fe9143ad94065c71df512; sessionid_ss=6a399d5ed41fe9143ad94065c71df512; sessionid_ss=6a399d5ed41fe9143ad94065c71df512; session_tlb_tag=sttt%7C1%7CajmdXtQf6RQ62UBlxx31Ev_________otF_5s181wyI_4xQqrCpo0BINmhQ85X3msOwp9dpskoM%3D; session_tlb_tag=sttt%7C1%7CajmdXtQf6RQ62UBlxx31Ev_________otF_5s181wyI_4xQqrCpo0BINmhQ85X3msOwp9dpskoM%3D; sid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; sid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; ssid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; ssid_ucp_v1=1.0.0-KDM0NmRlYTgwYTMyZjc1OGRmNTJkNzBiMGE4Y2IwNGE3YzYxOTE2YjIKGwiDutDJ98zbAhDooITLBhj6CiAMOAFA6wdIBBoCbGYiIDZhMzk5ZDVlZDQxZmU5MTQzYWQ5NDA2NWM3MWRmNTEy; aefa4e5d2593305f_gr_last_sent_cs1=1835145312499332; aefa4e5d2593305f_gr_cs1=1835145312499332; csrftoken=V61HLFZALmgST609XGp-H8VL; csrf_session_id=e3671f2533d23712065e7d06fc77919b"

$cookieStr = $cookie.Trim()
function Get-CookieValue($name) {
    foreach ($pair in $cookieStr.Split(';', [StringSplitOptions]::RemoveEmptyEntries)) {
        $kv = $pair.Trim().Split('=', 2, [StringSplitOptions]::RemoveEmptyEntries)
        if ($kv.Count -ge 2 -and $kv[0].Trim() -eq $name) { return $kv[1].Trim() }
    }
    return $null
}
$xCsrfToken = "f086f7540018cd1357b9e5d99a7d7c8611770813167"
$xCsrftoken = Get-CookieValue 'csrftoken'
if (-not $xCsrftoken) { $xCsrftoken = "V61HLFZALmgST609XGp-H8VL" }

# 请求体：file_name=日期码-四翼鸟，时间范围为前一天 00:00 ~ 当天 00:00，limit=100
$bodyObj = @{
    group_id = "1833168468251659"
    version = "v2"
    material_platform = 49
    tags = @()
    image_mode_filter = @()
    material_property_filter = @()
    sources = @()
    order_by = "create_time"
    is_asc = $false
    file_name = $fileName
    include_metrics = @("stat_cost", "show_cnt", "total_play")
    metrics_start_time = $metricsStartTime
    metrics_end_time = $metricsEndTime
    page = 1
    limit = $pageSize
    owner = @{ owner_id = "1833168468251659"; owner_type = 9 }
}

$curlExe = $null
if (Get-Command curl.exe -ErrorAction SilentlyContinue) { $curlExe = "curl.exe" }
$scriptDir = $PSScriptRoot
if (-not $scriptDir) { $scriptDir = (Get-Location).Path }
$exportDir = Join-Path $scriptDir "folder"
if (-not (Test-Path -LiteralPath $exportDir)) { New-Item -ItemType Directory -Path $exportDir -Force | Out-Null }

$allVideos = [System.Collections.ArrayList]@()
$page = 1
$totalPage = 1
$bodyFile = Join-Path $scriptDir "video_list_body_$PID.json"
$respFile = Join-Path $scriptDir "video_list_resp_$PID.json"

try {
    if (-not $curlExe) {
        Write-Host "curl.exe not found. Need curl for this script." -ForegroundColor Red
        exit 1
    }
    Write-Host "DateCode=$DateCode -> 拉取前一天: $metricsStartTime ~ $metricsEndTime, file_name=$fileName" -ForegroundColor Cyan
    Write-Host "Fetching video list, page_size=$pageSize, max pages=$($(if ($MaxPages -eq 0) { 'all' } else { $MaxPages }))..." -ForegroundColor Cyan
    do {
        $bodyObj.page = $page
        $bodyJson = $bodyObj | ConvertTo-Json -Depth 5 -Compress
        $utf8NoBom = New-Object System.Text.UTF8Encoding $false
        [System.IO.File]::WriteAllText($bodyFile, $bodyJson, $utf8NoBom)
        $curlArgs = @(
            "-s", "-S", "-X", "POST",
            "-H", "accept: application/json, text/plain, */*",
            "-H", "accept-language: zh-CN,zh;q=0.9,en-CN;q=0.8,en;q=0.7",
            "-H", "content-type: application/json",
            "-H", "origin: https://business.oceanengine.com",
            "-H", "priority: u=1, i",
            "-H", "referer: https://business.oceanengine.com/site/asset/material_center/management/video?cc_id=1833168468251659",
            "-H", "sec-ch-ua: ""Not(A:Brand"";v=""99"", ""Google Chrome"";v=""133"", ""Chromium"";v=""133""",
            "-H", "sec-ch-ua-mobile: ?0",
            "-H", "sec-ch-ua-platform: ""Windows""",
            "-H", "sec-fetch-dest: empty",
            "-H", "sec-fetch-mode: cors",
            "-H", "sec-fetch-site: same-origin",
            "-H", "user-agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/133.0.0.0 Safari/537.36",
            "-H", "x-csrf-token: $xCsrfToken",
            "-H", "x-csrftoken: $xCsrftoken",
            "-H", "Cookie: $cookieStr",
            "-d", "@$bodyFile",
            "-o", $respFile,
            $apiUrl
        )
        $curlErr = & $curlExe @curlArgs 2>&1
        if (Test-Path -LiteralPath $respFile) {
            $raw = Get-Content -Path $respFile -Raw -Encoding UTF8 -ErrorAction Stop
        } elseif ($curlErr -match '\{') {
            $errStr = if ($curlErr -is [string]) { $curlErr } else { $curlErr -join "`n" }
            $start = $errStr.IndexOf('{')
            $end = $errStr.LastIndexOf('}')
            if ($start -ge 0 -and $end -gt $start) { $raw = $errStr.Substring($start, $end - $start + 1) } else { $raw = $errStr }
        } else {
            Write-Host "curl failed (no response file)." -ForegroundColor Red
            if ($curlErr) { Write-Host $curlErr -ForegroundColor Yellow }
            exit 1
        }
        # 大整数(>=15位)在 ConvertFrom-Json 中会失精，先转成 JSON 字符串再解析
        $raw = $raw -replace ':\s*(\d{15,})(?:\.0)?(\s*[,}\]]|\s*$)', ':"$1"$2'
        $raw = $raw -replace ',(\s*)(\d{15,})(?:\.0)?(\s*[,}\]]|\s*$)', ',$1"$2"$3'
        $response = $raw | ConvertFrom-Json
        if ($response.code -ne 0) {
            Write-Host "API error code=$($response.code) page=$page" -ForegroundColor Red
            break
        }
        $videos = $response.data.videos
        $pagination = $response.data.pagination
        $totalPage = [int]$pagination.total_page
        $totalCount = [int]$pagination.total_count
        foreach ($v in $videos) { [void]$allVideos.Add($v) }
        Write-Host "Page $page / $totalPage (got $($videos.Count) items, total so far: $($allVideos.Count) / $totalCount)"
        if ($page -ge $totalPage -or $videos.Count -eq 0) { break }
        if ($MaxPages -gt 0 -and $page -ge $MaxPages) { Write-Host "Stopped at MaxPages=$MaxPages"; break }
        $page++
        Start-Sleep -Milliseconds 300
    } while ($true)

    Remove-Item -Path $bodyFile, $respFile -Force -ErrorAction SilentlyContinue

    if ($allVideos.Count -eq 0) {
        Write-Host "No data to export." -ForegroundColor Yellow
        exit 0
    }

    $rows = [System.Collections.ArrayList]@()
    $idx = 0
    foreach ($v in $allVideos) {
        $idx++
        $info = $v.video_info
        $duration = if ($info.duration) { [math]::Round([double]$info.duration, 2) } else { "" }
        $width = if ($info.width) { $info.width } else { "" }
        $height = if ($info.height) { $info.height } else { "" }
        $sizeMb = if ($info.initial_size) { [math]::Round([long]$info.initial_size / 1MB, 2) } else { "" }
        $sourceWords = if ($v.source_type_words -is [Array]) { ($v.source_type_words -join "; ") } else { [string]$v.source_type_words }
        $ownerIds = ""
        if ($v.source_owners -is [Array] -and $v.source_owners.Count -gt 0) {
            $ownerIds = ($v.source_owners | ForEach-Object { [string]$_.id }) -join "; "
        }
        [void]$rows.Add([PSCustomObject]@{
            No               = $idx
            video_id         = [string]$v.video_id
            material_id      = [string]$v.material_id
            create_time      = $v.create_time
            video_name       = $v.video_name
            duration_s       = $duration
            width            = $width
            height           = $height
            size_mb          = $sizeMb
            source           = $sourceWords
            source_owners_id = $ownerIds
            status           = $v.status
            video_url        = $v.video_url
            poster_url       = $v.video_poster
        })
    }

    $ts = Get-Date -Format "yyyyMMdd_HHmmss"
    $outXlsx = Join-Path $exportDir ("video_list_all_$ts.xlsx")
    $outCsv = Join-Path $exportDir ("video_list_all_$ts.csv")
    $exportedXlsx = $false

    if (Get-Module -ListAvailable -Name ImportExcel) {
        try {
            Import-Module ImportExcel -ErrorAction Stop
            $rows | Export-Excel -Path $outXlsx -WorksheetName "VideoList" -AutoSize -FreezeTopRow -BoldTopRow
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
            $ws.Name = "VideoList"
            $headers = @("No","video_id","material_id","create_time","video_name","duration_s","width","height","size_mb","source","source_owners_id","status","video_url","poster_url")
            for ($c = 0; $c -lt $headers.Count; $c++) { $ws.Cells.Item(1, $c + 1) = $headers[$c] }
            $idCols = @(2, 3, 11)
            foreach ($col in $idCols) { $ws.Cells.Item(1, $col).EntireColumn.NumberFormat = "@" }
            $rowNum = 1
            foreach ($r in $rows) {
                $rowNum++
                $ws.Cells.Item($rowNum, 1) = $r.No
                $ws.Cells.Item($rowNum, 2) = $r.video_id
                $ws.Cells.Item($rowNum, 3) = $r.material_id
                $ws.Cells.Item($rowNum, 4) = $r.create_time
                $ws.Cells.Item($rowNum, 5) = $r.video_name
                $ws.Cells.Item($rowNum, 6) = $r.duration_s
                $ws.Cells.Item($rowNum, 7) = $r.width
                $ws.Cells.Item($rowNum, 8) = $r.height
                $ws.Cells.Item($rowNum, 9) = $r.size_mb
                $ws.Cells.Item($rowNum, 10) = $r.source
                $ws.Cells.Item($rowNum, 11) = $r.source_owners_id
                $ws.Cells.Item($rowNum, 12) = $r.status
                $ws.Cells.Item($rowNum, 13) = $r.video_url
                $ws.Cells.Item($rowNum, 14) = $r.poster_url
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
            Write-Host "Excel COM failed. Exported CSV: $outCsv" -ForegroundColor Yellow
        }
    }
    Write-Host ""
    Write-Host "Done. Total rows: $($rows.Count)" -ForegroundColor Green
    if ($exportedXlsx) { Write-Host "Exported: $outXlsx" -ForegroundColor Green } else { Write-Host "CSV: $outCsv" -ForegroundColor Gray }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    Remove-Item -Path $bodyFile, $respFile -Force -ErrorAction SilentlyContinue
    exit 1
}
