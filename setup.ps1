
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

if (Test-Path "$ffmpegDir\ffmpeg.exe") {
    $env:Path += ";$ffmpegDir"
    Write-Host "FFmpeg detected and PATH updated." -ForegroundColor Green
} else {
    throw "FFmpeg executable not found at $ffmpegDir"
}

Write-Host "MediaMTX detected." -ForegroundColor Green
Write-Host "Setup complete!" -ForegroundColor Green
