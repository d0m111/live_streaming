#!/bin/bash
echo "📹 Starting webcam stream..."
echo "🔍 Looking for available cameras..."

# List available devices
ffmpeg -f avfoundation -list_devices true -i "" 2>&1 | grep -A 10 "AVFoundation video devices"

echo ""
echo "🎥 Streaming webcam to: rtmp://localhost:1935/live/webcam"
echo "👀 View at: http://localhost:8888/live/webcam/"
echo "🛑 Press Ctrl+C to stop"
echo ""

# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo "❌ FFmpeg not found. Run ./setup.sh first."
    exit 1
fi

# Stream webcam (device 0 = default camera)
ffmpeg -f avfoundation -framerate 30 -video_size 1280x720 -i "0" -c:v libx264 -preset veryfast -f flv rtmp://localhost:1935/live/webcam