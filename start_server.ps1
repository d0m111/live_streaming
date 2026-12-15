
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# Find active network IPv4 addresses
$addresses = Get-NetIPConfiguration |
    Where-Object { $_.IPv4DefaultGateway -ne $null } |
    ForEach-Object { $_.IPv4Address.IPAddress } |
    Where-Object { $_ -notmatch '^(127\.|169\.254\.)' }

if (!$addresses) {
    Write-Host "WARNING: No active network IPv4 address found." -ForegroundColor Red
} else {
    Write-Host ""
    Write-Host "====================================" -ForegroundColor Cyan
    Write-Host "       LIVE STREAMING SERVER" -ForegroundColor Cyan
    Write-Host "====================================" -ForegroundColor Cyan

    foreach ($ip in $addresses) {
        Write-Host ""
        Write-Host "YOUR IP: $ip" -ForegroundColor Green
        Write-Host "iPhone RTMP server: rtmp://${ip}:1935/live"
        Write-Host "Camera 01 RTMP URL: rtmp://${ip}:1935/live/phone_1"
        Write-Host "Camera 02 RTMP URL: rtmp://${ip}:1935/live/phone_2"
        Write-Host "Camera 01 HLS: http://${ip}:8888/live/phone_1/"
        Write-Host "Camera 02 HLS: http://${ip}:8888/live/phone_2/"
    }

    Write-Host ""
    Write-Host "===================================="
}

Write-Host ""
Write-Host "Starting MediaMTX..." -ForegroundColor Green
Write-Host "Local MediaMTX status API: http://127.0.0.1:9997"
Write-Host "Keep this window open. Press Ctrl+C to stop."
Write-Host ""

& "$PSScriptRoot\mediamtx.exe" "$PSScriptRoot\mediamtx.yml"
