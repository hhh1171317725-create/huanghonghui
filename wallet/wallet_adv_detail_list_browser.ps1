#Requires -Version 5.1
# 用真实浏览器（Playwright）请求钱包广告主明细，避免 curl 被 999999
# 用法: .\wallet_adv_detail_list_browser.ps1
#       .\wallet_adv_detail_list_browser.ps1 -MaxPages 1

param(
    [int]$MaxPages = 0
)

$scriptDir = $PSScriptRoot
if (-not $scriptDir) { $scriptDir = (Get-Location).Path }
Set-Location $scriptDir

# 从钱包 curl 脚本里读取 Cookie（与 wallet_adv_detail_list_all_pages.ps1 一致）
$walletScript = Join-Path $scriptDir 'wallet_adv_detail_list_all_pages.ps1'
$cookie = ''
if (Test-Path $walletScript) {
    $content = Get-Content $walletScript -Raw -Encoding UTF8
    if ($content -match '(?m)^\$cookie\s*=\s*"([^"]+)"') {
        $cookie = $Matches[1]
    }
}
if (-not $cookie.Trim()) {
    Write-Host 'No cookie found in wallet script. Paste cookie into wallet_adv_detail_list_all_pages.ps1 $cookie or create wallet_cookie.txt.' -ForegroundColor Red
    exit 1
}

$cookieFile = Join-Path $env:TEMP "wallet_cookie_$PID.txt"
$cookie.Trim() | Set-Content -Path $cookieFile -Encoding UTF8 -NoNewline

$exportDir = Join-Path $scriptDir "folder"
if (-not (Test-Path -LiteralPath $exportDir)) { New-Item -ItemType Directory -Path $exportDir -Force | Out-Null }
$outJson = Join-Path $exportDir ('wallet_adv_detail_list_browser_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.json')

# 需要 Node.js：未安装时请从 https://nodejs.org 安装，并在“开发人员 PowerShell”或已配置 PATH 的终端中运行
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    Write-Host 'Node.js 未找到。请安装 Node.js 后在终端执行: cd ' $scriptDir '; npm install; .\wallet_adv_detail_list_browser.ps1' -ForegroundColor Red
    Remove-Item $cookieFile -Force -ErrorAction SilentlyContinue
    exit 1
}
if (-not (Test-Path (Join-Path $scriptDir 'node_modules'))) {
    Write-Host 'Installing Node dependencies (playwright)...' -ForegroundColor Cyan
    & npm install 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'npm install failed. In project folder run: npm install' -ForegroundColor Red
        Remove-Item $cookieFile -Force -ErrorAction SilentlyContinue
        exit 1
    }
}

$nodeArgs = @('wallet_adv_fetch_browser.js', '--cookie-file', $cookieFile, '--output', $outJson)
if ($MaxPages -gt 0) { $nodeArgs += '--max-pages'; $nodeArgs += [string]$MaxPages }

Write-Host 'Fetching wallet adv list in browser context...' -ForegroundColor Cyan
& node @nodeArgs
Remove-Item $cookieFile -Force -ErrorAction SilentlyContinue

if (-not (Test-Path $outJson)) {
    Write-Host 'No output file. Browser fetch may have failed.' -ForegroundColor Red
    exit 1
}

$raw = Get-Content -Path $outJson -Raw -Encoding UTF8
$result = $raw | ConvertFrom-Json
$allList = @()
if ($result.list) {
    $allList = @($result.list)
    if ($allList[0] -is [PSCustomObject]) { } else { $allList = @($result.list) }
}

Write-Host ('Total rows: ' + $allList.Count) -ForegroundColor Green
Write-Host ('Saved: ' + $outJson) -ForegroundColor Gray

# 导出 Excel（与 wallet_adv_detail_list_all_pages.ps1 一致）
$ts = Get-Date -Format 'yyyyMMdd_HHmmss'
$outXlsx = Join-Path $exportDir ('wallet_adv_detail_list_browser_' + $ts + '.xlsx')
$outCsv = Join-Path $exportDir ('wallet_adv_detail_list_browser_' + $ts + '.csv')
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
            Write-Host ('Excel COM failed, CSV: ' + $outCsv) -ForegroundColor Yellow
        }
    }
    if ($exportedXlsx) { Write-Host ('Excel: ' + $outXlsx) -ForegroundColor Green } else { Write-Host ('CSV: ' + $outCsv) -ForegroundColor Gray }
}
