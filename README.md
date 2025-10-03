Live Streaming Server

A complete local streaming setup using MediaMTX and FFmpeg. Stream video files, webcam, or screen capture to multiple viewers via RTMP, RTSP, HLS, and WebRTC.
🚀 Quick Start
1. Install Dependencies
bash

# Run the setup script
./setup.sh

2. Start Streaming
bash

# Terminal 1 - Start the server
./start_server.sh

# Terminal 2 - Stream webcam
./stream_webcam.sh

# Terminal 3 - Stream a video file
./stream_file.sh your_video.mp4

📺 View Your Streams

Open your browser to: http://localhost:8888/

Or use direct links:

    HLS: http://localhost:8888/live/stream-name/

    RTMP: rtmp://localhost:1935/live/stream-name

    RTSP: rtsp://localhost:8554/live/stream-name

    🛠️ Manual Setup (if needed)
bash

# Install dependencies manually
brew install ffmpeg mediamtx

# Create config
echo 'logLevel: debug
paths:
  "~^.*$":
    source: publisher
    sourceProtocol: automatic' > mediamtx.yml

# Fix permissions
chmod +x *.sh

🌐 Supported Protocols

    RTMP (port 1935) - OBS, FFmpeg

    RTSP (port 8554) - IP cameras, VLC

    HLS (port 8888) - Web browsers, mobile

    WebRTC (port 8889) - Low-latency web

❓ Troubleshooting

Permission denied?
bash

chmod +x *.sh

Port already in use?

    Stop other MediaMTX instances

    Check ps aux | grep mediamtx

Stream not found?

    Wait 10-30 seconds for HLS segments

    Use RTMP/RTSP for instant viewing

📋 Files

    setup.sh - Install all dependencies

    start_server.sh - Start streaming server

    stream_webcam.sh - Stream webcam

    stream_file.sh - Stream video files

    stream_screen.sh - Stream screen capture

    mediamtx.yml - Server configuration