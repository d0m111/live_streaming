$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$ffmpeg = Get-Command ffmpeg.exe -ErrorAction SilentlyContinue
if (!$ffmpeg) {
    $defaultFfmpeg = "C:\ffmpeg-2026-08-23-git-1019f8f036-essentials_build\bin\ffmpeg.exe"
    if (Test-Path $defaultFfmpeg) {
        $ffmpeg = Get-Item $defaultFfmpeg
    }
}

if (!$ffmpeg) {
    throw "FFmpeg was not found. Run setup.ps1 first."
}

$env:FFMPEG_PATH = $ffmpeg.Source
Write-Host "Recording dashboard: http://localhost:3000/" -ForegroundColor Green
Write-Host "FFmpeg: $env:FFMPEG_PATH"
Write-Host "Keep this window open while using the dashboard. Press Ctrl+C to stop."
& node.exe "$PSScriptRoot\server.js"
