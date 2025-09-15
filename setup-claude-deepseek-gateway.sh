#!/bin/bash

# Claude Code <-> DeepSeek Gateway Setup Script
echo "🚀 Claude Code <-> DeepSeek Gateway Setup"
echo "========================================"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Check requirements
check_requirements() {
    print_step "Checking requirements..."

    # Check Python
    if ! command -v python3 &> /dev/null; then
        print_error "Python3 not found. Please install Python3 first."
        exit 1
    fi

    # Check Claude CLI
    if ! command -v claude &> /dev/null; then
        print_error "Claude CLI not found. Please install Claude Code first."
        exit 1
    fi

    # Check DeepSeek API key
    if [ -z "$DEEPSEEK_API_KEY" ]; then
        print_warning "DEEPSEEK_API_KEY environment variable not set"
        read -p "Enter your DeepSeek API key: " API_KEY
        if [ -n "$API_KEY" ]; then
            export DEEPSEEK_API_KEY="$API_KEY"
            echo "export DEEPSEEK_API_KEY=\"$API_KEY\"" >> ~/.bashrc
            print_status "API key configured"
        else
            print_error "API key is required"
            exit 1
        fi
    else
        print_status "DeepSeek API key found"
    fi

    print_status "All requirements satisfied"
}

# Install Python dependencies
install_dependencies() {
    print_step "Installing Python dependencies..."

    pip install fastapi uvicorn httpx || {
        print_error "Failed to install dependencies"
        exit 1
    }

    print_status "Dependencies installed"
}

# Setup MCP server for Claude Code
setup_mcp_server() {
    print_step "Setting up MCP server configuration..."

    # Update the config with the actual API key
    sed -i "s/your_deepseek_api_key_here/$DEEPSEEK_API_KEY/g" /data/data/com.termux/files/home/claude-deepseek-config.json

    # Add MCP server to Claude Code
    claude mcp add-json deepseek-proxy "$(cat /data/data/com.termux/files/home/claude-deepseek-config.json)" || {
        print_warning "MCP server might already exist or failed to add"
    }

    print_status "MCP server configured"
}

# Start the proxy server
start_proxy_server() {
    print_step "Starting proxy server..."

    chmod +x /data/data/com.termux/files/home/claude-deepseek-proxy.py

    print_status "Proxy server ready to start"
    print_status "Run: python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py"
}

# Show configuration options
show_configuration_options() {
    print_step "Claude Code Proxy/Gateway Configuration Options"
    echo ""
    echo "🔧 Available Claude Code Options:"
    echo ""

    echo "1. 📡 API Endpoint Configuration:"
    echo "   • Base URL: http://localhost:8000"
    echo "   • Chat Completions: /v1/chat/completions"
    echo "   • Models: /v1/models"
    echo "   • Health Check: /health"
    echo ""

    echo "2. 🤖 Models Available:"
    echo "   • deepseek-coder (standard proxy)"
    echo "   • deepseek-coder-claude-enhanced (with CLI integration)"
    echo ""

    echo "3. ⚙️ Claude Code Configuration Commands:"
    echo "   claude config set apiBaseUrl http://localhost:8000/v1"
    echo "   claude config set model deepseek-coder"
    echo "   claude config set model deepseek-coder-claude-enhanced"
    echo ""

    echo "4. 🔌 MCP Server Options:"
    echo "   claude mcp list                    # List all MCP servers"
    echo "   claude mcp get deepseek-proxy      # Get proxy server details"
    echo "   claude mcp remove deepseek-proxy   # Remove proxy server"
    echo ""

    echo "5. 🚀 Starting Claude with Proxy:"
    echo "   claude --model deepseek-coder"
    echo "   claude --model deepseek-coder-claude-enhanced"
    echo "   claude --mcp-config /data/data/com.termux/files/home/claude-deepseek-config.json"
    echo ""

    echo "6. 🛠️ Proxy Server Control:"
    echo "   # Start proxy server"
    echo "   python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py"
    echo ""
    echo "   # Start in background"
    echo "   nohup python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py &"
    echo ""

    echo "7. 🔧 Environment Variables:"
    echo "   export DEEPSEEK_API_KEY=\"your_key_here\""
    echo "   export CLAUDE_PROXY_HOST=\"0.0.0.0\""
    echo "   export CLAUDE_PROXY_PORT=\"8000\""
    echo ""

    echo "8. 📊 Testing the Setup:"
    echo "   # Test proxy health"
    echo "   curl http://localhost:8000/health"
    echo ""
    echo "   # Test models endpoint"
    echo "   curl http://localhost:8000/v1/models"
    echo ""
    echo "   # Test chat completion"
    echo "   curl -X POST http://localhost:8000/v1/chat/completions \\"
    echo "     -H \"Content-Type: application/json\" \\"
    echo "     -d '{\"model\":\"deepseek-coder\",\"messages\":[{\"role\":\"user\",\"content\":\"Hello\"}]}'"
    echo ""

    echo "9. 🔄 Advanced Proxy Features:"
    echo "   • Automatic format conversion (OpenAI ↔ DeepSeek)"
    echo "   • Streaming support"
    echo "   • Claude Code CLI integration"
    echo "   • CORS enabled for web clients"
    echo "   • Health monitoring"
    echo "   • Request/response logging"
    echo ""

    echo "10. 🎯 Usage Examples:"
    echo "    # Basic usage with proxy model"
    echo "    claude --model deepseek-coder 'Write a Python function'"
    echo ""
    echo "    # Enhanced mode with CLI integration"
    echo "    claude --model deepseek-coder-claude-enhanced 'Review this code'"
    echo ""
    echo "    # Interactive mode"
    echo "    claude --model deepseek-coder --interactive"
    echo ""
}

# Create systemd service (if available)
create_service() {
    print_step "Creating service configuration..."

    cat > /tmp/claude-deepseek-proxy.service << EOF
[Unit]
Description=Claude Code DeepSeek Proxy
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=/data/data/com.termux/files/home
Environment=DEEPSEEK_API_KEY=$DEEPSEEK_API_KEY
ExecStart=/usr/bin/python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

    print_status "Service file created at /tmp/claude-deepseek-proxy.service"
    print_warning "To install: sudo cp /tmp/claude-deepseek-proxy.service /etc/systemd/system/"
    print_warning "Then: sudo systemctl enable claude-deepseek-proxy && sudo systemctl start claude-deepseek-proxy"
}

# Main setup process
main() {
    check_requirements
    install_dependencies
    setup_mcp_server
    start_proxy_server
    create_service

    echo ""
    print_status "🎉 Setup completed!"
    echo ""
    print_status "Next steps:"
    echo "1. Start the proxy: python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py"
    echo "2. Test the proxy: curl http://localhost:8000/health"
    echo "3. Use with Claude: claude --model deepseek-coder 'Hello world'"
    echo ""

    show_configuration_options
}

# Handle command line arguments
case "${1:-setup}" in
    "setup")
        main
        ;;
    "config")
        show_configuration_options
        ;;
    "start")
        print_status "Starting proxy server..."
        python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py
        ;;
    "test")
        print_status "Testing proxy server..."
        curl -s http://localhost:8000/health && echo "✅ Proxy is healthy"
        curl -s http://localhost:8000/v1/models | jq . && echo "✅ Models endpoint working"
        ;;
    *)
        echo "Usage: $0 [setup|config|start|test]"
        echo "  setup  - Full setup process (default)"
        echo "  config - Show configuration options"
        echo "  start  - Start proxy server"
        echo "  test   - Test proxy server"
        ;;
esac