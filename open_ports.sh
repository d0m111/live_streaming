#!/bin/bash

echo "🚪 Opening Streaming Ports on macOS..."

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run as root: sudo ./open_ports.sh"
    exit 1
fi

# Temporary open ports using pfctl
echo "📡 Temporarily opening streaming ports..."
pfctl -E 2>/dev/null

# Create temporary rules
cat > /tmp/streaming.pf << 'EOF'
pass in inet proto tcp from any to any port = 1935
pass in inet proto tcp from any to any port = 8888
pass in inet proto tcp from any to any port = 8554
pass in inet proto tcp from any to any port = 8889
pass in inet proto udp from any to any port = 8000
pass in inet proto udp from any to any port = 8001
EOF

# Load the rules
pfctl -f /tmp/streaming.pf 2>/dev/null

echo "✅ Ports opened: 1935, 8888, 8554, 8889, 8000-8001"
echo "ℹ️  These rules are temporary and will reset on reboot"