#!/bin/bash
# Development startup script

echo "🚀 Starting Claude-DeepSeek Development Environment"

# Load environment
if [ -f ".env" ]; then
    source .env
else
    echo "⚠️  .env file not found. Copy config/example.env to .env"
    exit 1
fi

# Start proxy in development mode
echo "Starting proxy server..."
python3 claude-deepseek-proxy.py &

echo "✅ Development environment ready!"
echo "Proxy: http://localhost:8000"
echo "Health: http://localhost:8000/health"
