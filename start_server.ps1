
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# Make FFmpeg available
$ffmpegDir = "C:\ffmpeg-2026-08-23-git-1019f8f036-essentials_build\bin"
$env:Path += ";$ffmpegDir"

# Check if MediaMTX is already running
$existing = Get-NetTCPConnection -LocalPort 1935 -State Listen -ErrorAction SilentlyContinue

if ($existing) {
    Write-Host "MediaMTX is already running!" -ForegroundColor Yellow
    exit
}

Write-Host "Starting MediaMTX..." -ForegroundColor Green
Write-Host "HLS: http://localhost:8888/"
Write-Host "RTMP: rtmp://localhost:1935/live/phone_1"
Write-Host ""
Write-Host "Keep this window open. Press Ctrl+C to stop."

& "$PSScriptRoot\mediamtx.exe" "$PSScriptRoot\mediamtx.yml"
