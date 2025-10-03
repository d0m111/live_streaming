#!/bin/bash
if [ $# -eq 0 ]; then
    echo "Usage: $0 <video-file> [stream-name]"
    echo "Example: $0 myvideo.mp4 mystream"
    exit 1
fi

FILE=$1
STREAM_NAME=${2:-test}

if [ ! -f "$FILE" ]; then
    echo "❌ File not found: $FILE"
    exit 1
fi

echo "🎥 Streaming $FILE as '$STREAM_NAME'..."
echo "👀 View at: http://localhost:8888/live/$STREAM_NAME/"
ffmpeg -re -stream_loop -1 -i "$FILE" -c copy -f flv "rtmp://localhost:1935/live/$STREAM_NAME"
