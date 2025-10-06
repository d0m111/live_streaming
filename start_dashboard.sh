#!/bin/bash

echo "📱 Starting Streaming Server with Dashboard..."
echo "=============================================="

# Check if dashboard exists
if [ ! -f "dashboard.html" ]; then
    echo "❌ dashboard.html not found. Creating basic dashboard..."
    cat > dashboard.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Phone Streams</title>
    <style>
        body { font-family: Arial; margin: 20px; }
        .stream { margin: 20px; padding: 10px; border: 1px solid #ccc; }
        video { max-width: 400px; }
    </style>
</head>
<body>
    <h1>📱 Phone Streams Dashboard</h1>
    <p>Server: 192.168.1.178:8888</p>
    
    <div class="stream">
        <h3>Phone 1</h3>
        <video controls muted playsinline>
            <source src="http://192.168.1.178:8888/phone_1/" type="application/x-mpegURL">
        </video>
        <p>RTMP: rtmp://192.168.1.178:1935/live/phone_1</p>
    </div>

    <div class="stream">
        <h3>Phone 2</h3>
        <video controls muted playsinline>
            <source src="http://192.168.1.178:8888/phone_2/" type="application/x-mpegURL">
        </video>
        <p>RTMP: rtmp://192.168.1.178:1935/live/phone_2</p>
    </div>
</body>
</html>
EOF
    echo "✅ Created dashboard.html"
fi

# Start MediaMTX in background
echo "🚀 Starting MediaMTX server..."
mediamtx mediamtx.yml &
MEDIAMTX_PID=$!

# Wait for server to start
echo "⏳ Waiting for server to start..."
sleep 5

# Check if MediaMTX is running
if ps -p $MEDIAMTX_PID > /dev/null; then
    echo "✅ MediaMTX started (PID: $MEDIAMTX_PID)"
else
    echo "❌ Failed to start MediaMTX"
    exit 1
fi

# Get local IP
LOCAL_IP=$(ipconfig getifaddr en0)

echo ""
echo "🎯 Streaming Server Ready!"
echo "📱 Phone URL: rtmp://${LOCAL_IP}:1935/live/phone_1"
echo "🌐 HLS URLs: http://${LOCAL_IP}:8888/phone_1/"
echo ""

# Start Python server and open browser
echo "📊 Starting dashboard server..."
echo "💻 Dashboard will open automatically..."

# Kill any existing Python server on port 8000
pkill -f "python.*8000" 2>/dev/null || true

# Start Python server and open browser
python3 -m http.server 8000 &
PYTHON_PID=$!

# Wait a moment for server to start
sleep 2

# Open browser
echo "🌐 Opening dashboard in browser..."
open "http://localhost:8000/dashboard.html" 2>/dev/null || \
xdg-open "http://localhost:8000/dashboard.html" 2>/dev/null || \
echo "⚠️  Please open manually: http://localhost:8000/dashboard.html"

echo ""
echo "🛑 To stop servers: Press Ctrl+C or run: pkill -f 'mediamtx|python'"
echo ""

# Wait for user to press Ctrl+C
echo "📡 MediaMTX running on: http://${LOCAL_IP}:8888/"
echo "📊 Dashboard running on: http://localhost:8000/"
echo ""
echo "⏳ Press Ctrl+C to stop all servers"

# Wait for Ctrl+C
wait $MEDIAMTX_PID