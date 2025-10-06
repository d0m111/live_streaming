#!/bin/bash
echo "🔧 Fixing script permissions..."
chmod +x start_server.sh stream_webcam.sh stream_file.sh
echo "✅ Permissions fixed! Now you can run:"
echo "   ./start_server.sh"
echo "   ./start_webcam.sh" 
echo "   ./stream_file.sh your_video.mp4"