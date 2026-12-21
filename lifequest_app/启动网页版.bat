@echo off
chcp 65001 >nul
cd /d "%~dp0build\web"
if not exist "index.html" (
  echo 没有找到 build\web，请先在 lifequest_app 目录运行：
  echo flutter build web --release
  pause
  exit /b 1
)
start "LifeQuest Web Server" /min cmd /c "python -m http.server 8080"
timeout /t 2 >nul
start "" http://localhost:8080
exit
