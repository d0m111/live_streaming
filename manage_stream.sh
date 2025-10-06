#!/bin/bash

# Script para gestionar múltiples streams de teléfonos

case "$1" in
    start-all)
        echo "🎬 Starting all phone stream monitoring..."
        # Aquí podrías iniciar procesos de monitoreo
        ;;
    
    status)
        echo "📊 Stream Status:"
        curl -s http://localhost:8888/v2/stats | jq '.'
        ;;
    
    list)
        echo "📱 Active Phone Streams:"
        curl -s http://localhost:8888/v2/streams/list | jq -r '.items[] | select(startswith("phone_"))' | sort
        ;;
    
    info)
        if [ -z "$2" ]; then
            echo "Usage: $0 info <phone_number>"
            exit 1
        fi
        STREAM_NAME="phone_$2"
        echo "🔍 Info for $STREAM_NAME:"
        curl -s http://localhost:8888/v2/paths/get/$STREAM_NAME | jq '.'
        ;;
    
    bandwidth)
        echo "🌐 Bandwidth Usage:"
        # Monitorear uso de ancho de banda
        if command -v nethogs &> /dev/null; then
            sudo nethogs -t -c 2
        else
            echo "Install nethogs for bandwidth monitoring: brew install nethogs"
        fi
        ;;
    
    *)
        echo "Usage: $0 {start-all|status|list|info <phone>|bandwidth}"
        echo ""
        echo "Examples:"
        echo "  $0 status          # Show server status"
        echo "  $0 list            # List active phone streams"
        echo "  $0 info 5          # Show info for phone_5"
        echo "  $0 bandwidth       # Monitor bandwidth usage"
        ;;
esac