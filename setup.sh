#!/bin/bash
echo "🚀 Setting up Live Streaming Environment..."

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "📦 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi

# Create Brewfile first
echo "📦 Creating Brewfile..."
cat > Brewfile << 'EOF'
# Brewfile - Live Streaming Dependencies
brew "ffmpeg"
brew "mediamtx"
brew "vlc"
cask "obs"
brew "curl"
brew "jq"
EOF

echo "📦 Installing dependencies from Brewfile..."
brew bundle

# Create MediaMTX configuration
echo "⚙️  Creating MediaMTX configuration..."
cat > mediamtx.yml << 'EOF'
logLevel: debug
paths:
  "~^.*$":
    source: publisher
    sourceProtocol: automatic
EOF

# Create streaming scripts
echo "📝 Creating streaming scripts..."

# Start server script
cat > start_server.sh << 'EOF'
#!/bin/bash
echo "🎬 Starting MediaMTX streaming server..."
echo "📊 Web Interface: http://localhost:8888/"
echo "📺 Available URLs:"
echo "   HLS: http://localhost:8888/live/{stream-name}/"
echo "   RTMP: rtmp://localhost:1935/live/{stream-name}"
echo "   RTSP: rtsp://localhost:8554/live/{stream-name}"
echo "🛑 Press Ctrl+C to stop"
echo ""

# Check if mediamtx is installed
if ! command -v mediamtx &> /dev/null; then
    echo "❌ MediaMTX not found. Run ./setup.sh first."
    exit 1
fi

# Check if config file exists
if [ ! -f "mediamtx.yml" ]; then
    echo "❌ mediamtx.yml not found. Run ./setup.sh first."
    exit 1
fi

# Start the server
mediamtx mediamtx.yml
EOF

# Webcam streaming script
cat > stream_webcam.sh << 'EOF'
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
EOF

# File streaming script
cat > stream_file.sh << 'EOF'
#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to show usage
show_usage() {
    echo "📁 Stream video files to live streaming server"
    echo ""
    echo "Usage: $0 <video-file> [stream-name]"
    echo ""
    echo "Examples:"
    echo "  $0 myvideo.mp4                    # Stream as 'test'"
    echo "  $0 movie.mp4 mymovie              # Stream as 'mymovie'"
    echo "  $0 /path/to/video.mp4 livestream  # Stream as 'livestream'"
    echo ""
    echo "Formats supported: MP4, MOV, AVI, MKV, and more"
}

# Check if no arguments provided
if [ $# -eq 0 ]; then
    echo -e "${RED}❌ Error: No video file specified${NC}"
    echo ""
    show_usage
    exit 1
fi

# Check for help flag
if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    show_usage
    exit 0
fi

FILE=$1
STREAM_NAME=${2:-test}

# Check if file exists
if [ ! -f "$FILE" ]; then
    echo -e "${RED}❌ Error: File not found: $FILE${NC}"
    echo ""
    echo "Please check:"
    echo "  - File path is correct"
    echo "  - File exists in the specified location"
    echo "  - You have read permissions"
    exit 1
fi

# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}❌ Error: FFmpeg not found. Run ./setup.sh first.${NC}"
    exit 1
fi

# Get file info
echo -e "${GREEN}📁 File:${NC} $FILE"
echo -e "${GREEN}🎬 Stream:${NC} $STREAM_NAME"
echo ""

# Show file information
echo -e "${YELLOW}🔍 Analyzing video file...${NC}"
ffmpeg -i "$FILE" 2>&1 | grep -E "Duration|Stream|bitrate" | head -5

echo ""
echo -e "${GREEN}🎥 Starting stream...${NC}"
echo "📺 View at: http://localhost:8888/live/$STREAM_NAME/"
echo "🔗 RTMP: rtmp://localhost:1935/live/$STREAM_NAME"
echo "🔄 Looping continuously..."
echo "🛑 Press Ctrl+C to stop"
echo ""

# Stream the file (loop indefinitely)
ffmpeg -re -stream_loop -1 -i "$FILE" -c copy -f flv "rtmp://localhost:1935/live/$STREAM_NAME"
EOF

# Make scripts executable
chmod +x start_server.sh stream_webcam.sh stream_file.sh

echo "✅ Setup complete!"
echo ""
echo "🎯 Quick Start:"
echo "   ./start_server.sh     - Start streaming server"
echo "   ./stream_webcam.sh    - Stream webcam"
echo "   ./stream_file.sh video.mp4 - Stream video file"
echo ""
echo "🌐 Access streams at: http://localhost:8888/"