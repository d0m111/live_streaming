# iPhone Recording Desk

A local Windows recording dashboard for two independent iPhone camera streams. MediaMTX receives the phone streams; FFmpeg records each one separately. Recordings are written as MKV and automatically remuxed to MP4 when stopped. No re-encoding is performed.

## Requirements

- Windows 10 or Windows 11
- Node.js (no npm packages are required)
- FFmpeg available on `PATH` or at the default path in `setup.ps1`
- `mediamtx.exe` in this folder
- Both iPhones and the PC on the same local network

## Start

Run `START.bat`, or start the dashboard from PowerShell:

```powershell
node .\server.js
```

For phone streams, MediaMTX must also be running. `START.bat` checks the setup, starts MediaMTX in its own PowerShell window, starts the dashboard, and opens `http://localhost:3000/`.

In each iPhone streaming app, choose RTMP and use the matching URL shown on that camera card:

- Camera 01: `rtmp://YOUR-PC-IP:1935/live/phone_1`
- Camera 02: `rtmp://YOUR-PC-IP:1935/live/phone_2`

Start the stream on each phone. The dashboard shows each connection independently. Press **Record** to capture that camera and **Stop** to finalize its MKV and start MP4 conversion. You can record one or both cameras at the same time.

## Recordings

Files are stored by date and camera beneath `recordings`:

```text
recordings\2026-12-15\camera_1\camera_1_2026-12-15_14-30-00.mkv
recordings\2026-12-15\camera_1\camera_1_2026-12-15_14-30-00.mp4
```

MKV is the live capture format. Stopping a recording asks FFmpeg to close the MKV, then remuxes its streams into an MP4 beside it. Both files are retained. The dashboard library lists local recordings in separate Camera 01 and Camera 02 columns and opens them in the browser.

## OBS

For live phone video, add a **Media Source** or **VLC Video Source** and use the RTSP address shown on the camera card, for example:

```text
rtsp://127.0.0.1:8554/live/phone_1
```

Use the PC's local address instead of `127.0.0.1` if OBS runs on another computer on the LAN. MediaMTX also retains its RTMP, RTSP, HLS, WebRTC, and SRT ports.

For a playlist of completed recordings that updates itself, add an OBS **Browser Source** with this local URL:

```text
http://localhost:3000/obs-playlist
```

Use two OBS Browser Sources for independent camera playback:

```text
http://localhost:3000/obs-playlist?camera=camera_1
http://localhost:3000/obs-playlist?camera=camera_2
```

Each plays only its camera's completed MP4s, adds new MP4s automatically, and shows the current filename in the video overlay. The dashboard gives each camera its own queue commands, schedule, end behavior, playback buttons, and seek bar. Use **Play now**, **Next**, or **Schedule** on a clip. Choose **Play once**, **Loop playlist**, or **Loop current video** independently for each player. Keep the matching OBS Browser Source active at the scheduled time. MKV capture files are skipped. The no-query URL (`/obs-playlist`) remains available as a combined playlist. This is separate from VLC Video Source, whose folder playlist does not automatically rescan.

## Windows scripts and ports

| File | Purpose |
|---|---|
| `START.bat` | Starts MediaMTX and the dashboard |
| `start_server.ps1` | Starts MediaMTX using the checked-in configuration |
| `server.js` | Local dashboard, independent FFmpeg recorders, and library API |
| `dashboard.html` | Local two-camera interface |
| `obs-playlist.html` | Auto-updating OBS Browser Source playlist with now-playing filename |
| `mediamtx.yml` | Existing streaming configuration plus loopback-only status API |

| Service | Port |
|---|---:|
| RTMP ingest | 1935 |
| RTSP | 8554 |
| HLS | 8888 |
| WebRTC | 8889 |
| SRT | 8890 |
| Dashboard | 3000 (loopback only) |
| MediaMTX status API | 9997 (loopback only) |

The MediaMTX API is bound to loopback for local camera status checks; the existing streaming ports and catch-all publisher path remain in place. Allow MediaMTX through Windows Firewall for phone ingest. Do not start a second MediaMTX instance if one is already running.
