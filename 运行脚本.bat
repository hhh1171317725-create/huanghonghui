@echo off
chcp 65001 >nul
cd /d "%~dp0"

:menu
cls
echo.
echo  ==========  巨量引擎脚本启动器  ==========
echo.
echo   1. 协作成员列表
echo   2. 视频列表（默认50页）
echo   3. 钱包广告主 - 浏览器版（需先 cd wallet ^& npm install）
echo   4. 钱包广告主 - API版（curl）
echo   0. 退出
echo.
set /p choice=请输入数字 (0-4): 

if "%choice%"=="0" exit /b 0
if "%choice%"=="1" goto run_collab
if "%choice%"=="2" goto run_video
if "%choice%"=="3" goto run_wallet_browser
if "%choice%"=="4" goto run_wallet_api
echo 无效输入，请重试。
timeout /t 2 >nul
goto menu

:run_collab
echo.
echo 正在运行：协作成员列表...
powershell -NoProfile -ExecutionPolicy Bypass -File ".\collaborator_list_api.ps1"
goto end

:run_video
echo.
echo 正在运行：视频列表...
cd video
powershell -NoProfile -ExecutionPolicy Bypass -File ".\video_list_all_pages_to_excel.ps1"
cd ..
goto end

:run_wallet_browser
echo.
echo 正在运行：钱包广告主（浏览器版）...
cd wallet
powershell -NoProfile -ExecutionPolicy Bypass -File ".\wallet_adv_detail_list_browser.ps1"
cd ..
goto end

:run_wallet_api
echo.
echo 正在运行：钱包广告主（API版）...
cd wallet
powershell -NoProfile -ExecutionPolicy Bypass -File ".\wallet_adv_detail_list_all_pages.ps1"
cd ..
goto end

:end
echo.
pause
