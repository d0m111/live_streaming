#!/bin/bash

echo "🔍 Detailed Port Checking..."
echo "============================"

# Check MediaMTX process
echo "1. MediaMTX Process:"
if pgrep -x "mediamtx" > /dev/null; then
    echo "   ✅ RUNNING (PID: $(pgrep -x "mediamtx"))"
    echo "   📊 Process details:"
    ps -p $(pgrep -x "mediamtx") -o pid,user,%cpu,%mem,command
else
    echo "   ❌ NOT RUNNING"
    echo "   💡 Start with: ./start_server.sh"
fi

echo ""
echo "2. Port Status:"
echo "---------------"

check_port() {
    local port=$1
    local service=$2
    
    # Method 1: Check if process is listening
    if lsof -i :$port > /dev/null 2>&1; then
        echo "   ✅ Port $port: OPEN ($service)"
        return 0
    fi
    
    # Method 2: Try to connect
    if nc -z localhost $port 2>/dev/null; then
        echo "   ✅ Port $port: OPEN ($service)"
        return 0
    fi
    
    # Method 3: Check netstat
    if netstat -an | grep "\.$port " | grep LISTEN > /dev/null; then
        echo "   ✅ Port $port: OPEN ($service)"
        return 0
    fi
    
    echo "   ❌ Port $port: CLOSED ($service)"
    return 1
}

check_port 1935 "RTMP (Phone Streaming)"
check_port 8888 "HLS (Web Viewing)"
check_port 8554 "RTSP (Alternative)"
check_port 8889 "WebRTC (Low Latency)"
check_port 8000 "RTP (Audio/Video)"
check_port 8001 "RTCP (Control)"

echo ""
echo "3. Network Information:"
echo "----------------------"
LOCAL_IP=$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null)
PUBLIC_IP=$(curl -s ifconfig.me)

echo "   📍 Local IP: $LOCAL_IP"
echo "   🌐 Public IP: $PUBLIC_IP"
echo ""
echo "4. Phone Streaming URLs:"
echo "-----------------------"
echo "   📱 RTMP: rtmp://$LOCAL_IP:1935/live/phone_1"
echo "   🌐 Web: http://$LOCAL_IP:8888/phone_1/"
echo ""
echo "5. Quick Test:"
echo "-------------"
echo "   💻 Open in browser: http://localhost:8888/"
echo "   📱 Use Larix: rtmp://$LOCAL_IP:1935/live/phone_1"