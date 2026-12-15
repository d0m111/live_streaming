
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "WINDOWS LIVE STREAMING SETUP" -ForegroundColor Cyan
Write-Host "----------------------------"

# Check MediaMTX
if (!(Test-Path ".\mediamtx.exe")) {
    throw "mediamtx.exe is missing!"
}

# Locate FFmpeg
$ffmpegDir = "C:\ffmpeg-2026-08-23-git-1019f8f036-essentials_build\bin"
$ffmpeg = Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
if (!$ffmpeg -and (Test-Path "$ffmpegDir\ffmpeg.exe")) {
    $ffmpeg = Get-Item "$ffmpegDir\ffmpeg.exe"
}
if (!$ffmpeg) {
    throw "FFmpeg was not found on PATH or at $ffmpegDir"
}

if (!(Get-Command node.exe -ErrorAction SilentlyContinue)) {
    throw "Node.js is required. Install Node.js and reopen this terminal."
}

Write-Host "FFmpeg detected: $($ffmpeg.Source)" -ForegroundColor Green
Write-Host "Node.js and MediaMTX detected." -ForegroundColor Green
Write-Host "Setup complete!" -ForegroundColor Green
