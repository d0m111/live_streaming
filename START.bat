 @echo off
cd /d "%~dp0"

echo ====================================
echo       LIVE STREAMING SERVER
echo ====================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup.ps1"

if errorlevel 1 (
    echo Setup failed.
    pause
    exit /b 1
)

start "MediaMTX Server" powershell.exe -NoExit -NoProfile -ExecutionPolicy Bypass -File "%~dp0start_server.ps1"

timeout /t 3 /nobreak >nul

echo.
echo ====================================
echo SERVER STARTED
echo ====================================
echo.
echo iPhone RTMP:
echo rtmp://YOUR-PC-IP:1935/live/phone_1
echo.
echo Local stream viewer:
echo http://localhost:8888/live/phone_1/
echo.

start "" "http://localhost:8888/live/phone_1/"

pause