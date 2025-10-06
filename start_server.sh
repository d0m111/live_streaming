#!/bin/bash

echo "📱 Starting Multi-Phone Streaming Server..."
echo "==========================================="

# Create clean config
cat > mediamtx.yml << 'EOF'
logLevel: info
rtmpAddress: :1935
rtspAddress: :8554
hlsAddress: :8888
webrtcAddress: :8889
paths:
  "~":
    source: publisher
readTimeout: 15s
writeTimeout: 15s
EOF

echo "✅ Created clean configuration"

# Check system resources
echo "🔍 Checking system resources..."
TOTAL_MEMORY=$(sysctl -n hw.memsize | awk '{print $1/1024/1024/1024}')
echo "💾 Available Memory: ${TOTAL_MEMORY}GB"
echo "🎥 Estimated max streams: $(echo "$TOTAL_MEMORY / 0.2" | bc)"

# Get network info
LOCAL_IP=$(ipconfig getifaddr en0)
PUBLIC_IP=$(curl -s ifconfig.me)

echo ""
echo "🚀 Starting MediaMTX server..."
echo "✅ Configuration: CLEAN (ready for 15+ phones)"
echo ""
echo "📱 Phone Stream URLs:"
echo "   rtmp://${LOCAL_IP}:1935/live/phone_1"
echo "   rtmp://${LOCAL_IP}:1935/live/phone_2"
echo "   ... up to phone_15 or any name"
echo ""
echo "💻 Web Interface: http://${LOCAL_IP}:8888/"
echo "🌐 Public IP: ${PUBLIC_IP}"
echo ""
echo "🎯 Ready for phone streaming!"
echo "🛑 Press Ctrl+C to stop the server"
echo ""

# Start MediaMTX
mediamtx mediamtx.yml