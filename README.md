# Live Streaming Server

A local live-streaming server built with **MediaMTX** and **FFmpeg**, configured for Windows.

Stream video from an iPhone, webcam, or video file over your local network using RTMP. View streams through a browser using HLS.

## Requirements

- Windows 10 or Windows 11
- [FFmpeg](https://ffmpeg.org/download.html)
- MediaMTX (`mediamtx.exe`, included in this repository)
- iPhone or another streaming device on the same local network (optional)

## Installation

1. Clone or download this repository.
2. Install FFmpeg.
3. Make sure the FFmpeg executable is available at the path configured in `setup.ps1`, or update that path to match your installation.
4. Make sure `mediamtx.exe` is in the project folder.

## Start the Server

Run `START.bat` from the project folder, or open PowerShell and execute:

```powershell
.\START.bat
```

The launcher runs the setup script and starts MediaMTX in a separate PowerShell window.

Keep the MediaMTX window open while streaming.

## Stream from iPhone

Connect your iPhone and Windows PC to the same Wi-Fi network.

In your iPhone streaming app, configure:

- **Protocol:** RTMP
- **Server URL:** `rtmp://YOUR-PC-IP:1935/live`
- **Stream key:** `phone_1`

Replace `YOUR-PC-IP` with your Windows PC's local IPv4 address.

To find it, run:

```powershell
ipconfig
```

Look for the IPv4 address under your active Wi-Fi adapter.

## View the Stream

Open this address in a browser on your PC:

`http://localhost:8888/live/phone_1/`

To view it from another device on your network, replace `localhost` with your PC's local IP address.

## Available Services

| Service | Port |
|---|---:|
| RTMP | 1935 |
| RTSP | 8554 |
| HLS | 8888 |
| WebRTC | 8889 |
| SRT | 8890 |

## Windows Scripts

| File | Description |
|---|---|
| `START.bat` | Main launcher |
| `setup.ps1` | Checks required files and configures FFmpeg |
| `start_server.ps1` | Starts MediaMTX |
| `mediamtx.yml` | MediaMTX configuration |

## Troubleshooting

- Make sure the PC and iPhone are connected to the same network.
- Allow MediaMTX through Windows Firewall.
- Ensure TCP port `1935` is accessible for RTMP publishing.
- Ensure TCP port `8888` is accessible for HLS viewing.
- Keep the MediaMTX terminal window open while streaming.
- If the server is already running, do not launch another instance.

## Notes

This repository includes Windows-native launch scripts. The original macOS/Linux shell scripts are not intended to run directly in Windows PowerShell.
