#!/bin/bash
echo "📹 Starting webcam stream..."
echo "👀 View at: http://localhost:8888/live/webcam/"
ffmpeg -f avfoundation -framerate 30 -video_size 1280x720 -i "0" -c:v libx264 -preset veryfast -f flv rtmp://localhost:1935/live/webcam
