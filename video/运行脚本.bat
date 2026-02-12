@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo.
echo 正在运行：视频列表（默认50页）...
echo 结果将保存到本目录下的 folder 文件夹。
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File ".\video_list_all_pages_to_excel.ps1"

echo.
pause
