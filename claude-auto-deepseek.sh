#!/bin/bash

# Claude Code Auto-Start DeepSeek Integration
# Automatically starts DeepSeek proxy and configures Claude to use it

set -e

# Configuration
DEEPSEEK_API_KEY="${DEEPSEEK_API_KEY:-sk-0e0106a8c3ae42ff9acbb4bef4c34a46}"
PROXY_HOST="localhost"
PROXY_PORT="8000"
PROXY_URL="http://${PROXY_HOST}:${PROXY_PORT}"
DEEPSEEK_PROXY_SCRIPT="/data/data/com.termux/files/home/claude-deepseek-proxy.py"
CLAUDE_CONFIG_DIR="$HOME/.config/claude-code"
PID_FILE="/tmp/deepseek-proxy.pid"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[⚠]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_header() {
    echo -e "${PURPLE}[★]${NC} $1"
}

# Check if proxy is running
check_proxy_status() {
    if curl -s "${PROXY_URL}/health" >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

# Start proxy server
start_proxy() {
    print_info "Starting DeepSeek proxy server..."

    if check_proxy_status; then
        print_warning "Proxy already running"
        return 0
    fi

    # Start proxy in background
    export DEEPSEEK_API_KEY="$DEEPSEEK_API_KEY"
    nohup python3 "$DEEPSEEK_PROXY_SCRIPT" > /tmp/deepseek-proxy.log 2>&1 &
    PROXY_PID=$!
    echo "$PROXY_PID" > "$PID_FILE"

    # Wait for startup
    sleep 3

    if check_proxy_status; then
        print_status "Proxy server started (PID: $PROXY_PID)"
        return 0
    else
        print_error "Failed to start proxy server"
        return 1
    fi
}

# Stop proxy server
stop_proxy() {
    print_info "Stopping DeepSeek proxy server..."

    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if kill -0 "$PID" 2>/dev/null; then
            kill "$PID"
            rm -f "$PID_FILE"
            print_status "Proxy server stopped"
        else
            print_warning "Proxy not running (PID file exists but process not found)"
            rm -f "$PID_FILE"
        fi
    else
        # Fallback: kill by process name
        pkill -f "claude-deepseek-proxy" && print_status "Proxy server stopped" || print_warning "Proxy was not running"
    fi
}

# Setup Claude Code configuration
setup_claude_config() {
    print_info "Configuring Claude Code for DeepSeek integration..."

    # Ensure config directory exists
    mkdir -p "$CLAUDE_CONFIG_DIR"

    # Create or update Claude settings
    cat > "$CLAUDE_CONFIG_DIR/claude-deepseek-settings.json" << EOF
{
  "defaultModel": "claude-3-sonnet-20240229",
  "proxyEnabled": true,
  "proxyUrl": "${PROXY_URL}",
  "deepseekIntegration": {
    "enabled": true,
    "apiKey": "${DEEPSEEK_API_KEY}",
    "baseUrl": "${PROXY_URL}/v1",
    "models": [
      "deepseek-coder",
      "deepseek-coder-claude-enhanced"
    ]
  },
  "autoStartProxy": true
}
EOF

    print_status "Claude configuration updated"
}

# Create startup service for Termux
create_termux_service() {
    print_info "Creating Termux startup service..."

    # Create startup directory
    mkdir -p ~/.termux/boot

    # Create boot script
    cat > ~/.termux/boot/claude-deepseek-autostart << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash

# Auto-start DeepSeek proxy for Claude Code
export DEEPSEEK_API_KEY="sk-0e0106a8c3ae42ff9acbb4bef4c34a46"

# Wait for network
sleep 5

# Start proxy
python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py &

# Log startup
echo "$(date): DeepSeek proxy auto-started" >> ~/deepseek-autostart.log
EOF

    chmod +x ~/.termux/boot/claude-deepseek-autostart
    print_status "Termux boot service created"
}

# Create system service (for non-Termux systems)
create_systemd_service() {
    print_info "Creating systemd service..."

    cat > /tmp/claude-deepseek.service << EOF
[Unit]
Description=Claude Code DeepSeek Proxy
After=network.target
Wants=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=/data/data/com.termux/files/home
Environment=DEEPSEEK_API_KEY=${DEEPSEEK_API_KEY}
ExecStart=/usr/bin/python3 /data/data/com.termux/files/home/claude-deepseek-proxy.py
ExecStop=/bin/kill -TERM \$MAINPID
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

    print_status "Systemd service file created at /tmp/claude-deepseek.service"
    print_info "To install: sudo cp /tmp/claude-deepseek.service /etc/systemd/system/"
    print_info "Then run: sudo systemctl enable claude-deepseek && sudo systemctl start claude-deepseek"
}

# Create Claude wrapper with auto-start
create_claude_wrapper() {
    print_info "Creating Claude wrapper with auto-start..."

    cat > ~/claude-with-deepseek << 'EOF'
#!/bin/bash

# Claude Code with DeepSeek Auto-Start Integration

PROXY_URL="http://localhost:8000"
AUTO_START_SCRIPT="/data/data/com.termux/files/home/claude-auto-deepseek.sh"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

# Check if proxy is running, start if not
ensure_proxy_running() {
    if ! curl -s "${PROXY_URL}/health" >/dev/null 2>&1; then
        print_info "DeepSeek proxy not running, starting automatically..."
        "$AUTO_START_SCRIPT" start
        sleep 2
    fi
}

# Auto-start proxy
ensure_proxy_running

# Show status
if curl -s "${PROXY_URL}/health" >/dev/null 2>&1; then
    print_success "DeepSeek proxy is ready"
    echo "🚀 Available via: $PROXY_URL"
    echo "📋 Models: deepseek-coder, deepseek-coder-claude-enhanced"
    echo ""
fi

# Start Claude Code with all arguments passed through
exec claude "$@"
EOF

    chmod +x ~/claude-with-deepseek
    print_status "Claude wrapper created at ~/claude-with-deepseek"
}

# Create enhanced MCP configuration
create_enhanced_mcp_config() {
    print_info "Creating enhanced MCP configuration..."

    cat > /data/data/com.termux/files/home/claude-deepseek-enhanced-mcp.json << EOF
{
  "mcpServers": {
    "deepseek-proxy": {
      "command": "python3",
      "args": ["/data/data/com.termux/files/home/claude-deepseek-proxy.py"],
      "env": {
        "DEEPSEEK_API_KEY": "${DEEPSEEK_API_KEY}"
      }
    },
    "deepseek-cli": {
      "command": "python3",
      "args": ["/data/data/com.termux/files/home/deepseek-coder", "--mcp-mode"],
      "env": {
        "DEEPSEEK_API_KEY": "${DEEPSEEK_API_KEY}"
      }
    }
  },
  "autoStart": true,
  "healthCheck": {
    "enabled": true,
    "interval": 30,
    "url": "${PROXY_URL}/health"
  }
}
EOF

    # Add MCP server to Claude
    claude mcp add-json deepseek-enhanced "$(cat /data/data/com.termux/files/home/claude-deepseek-enhanced-mcp.json)" 2>/dev/null || true

    print_status "Enhanced MCP configuration created"
}

# Create desktop shortcut (if GUI available)
create_desktop_shortcut() {
    if [ -d "$HOME/Desktop" ] || [ -d "$HOME/.local/share/applications" ]; then
        print_info "Creating desktop shortcut..."

        DESKTOP_DIR="$HOME/.local/share/applications"
        mkdir -p "$DESKTOP_DIR"

        cat > "$DESKTOP_DIR/claude-deepseek.desktop" << EOF
[Desktop Entry]
Name=Claude Code with DeepSeek
Comment=Claude Code with integrated DeepSeek AI
Exec=/data/data/com.termux/files/home/claude-with-deepseek
Icon=applications-development
Terminal=true
Type=Application
Categories=Development;
StartupNotify=true
EOF

        print_status "Desktop shortcut created"
    fi
}

# Setup shell aliases
setup_aliases() {
    print_info "Setting up shell aliases..."

    # Detect shell
    SHELL_CONFIG=""
    if [ -n "$BASH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
    elif [ -n "$ZSH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
    else
        SHELL_CONFIG="$HOME/.bashrc"  # Default fallback
    fi

    # Add aliases if not already present
    if [ -f "$SHELL_CONFIG" ] && ! grep -q "claude-deepseek aliases" "$SHELL_CONFIG"; then
        cat >> "$SHELL_CONFIG" << 'EOF'

# Claude-DeepSeek aliases
alias claude-deepseek='/data/data/com.termux/files/home/claude-with-deepseek'
alias deepseek='/data/data/com.termux/files/home/deepseek'
alias ds='/data/data/com.termux/files/home/deepseek'
alias claude-ds='/data/data/com.termux/files/home/claude-with-deepseek'
alias start-deepseek='/data/data/com.termux/files/home/claude-auto-deepseek.sh start'
alias stop-deepseek='/data/data/com.termux/files/home/claude-auto-deepseek.sh stop'
alias status-deepseek='/data/data/com.termux/files/home/claude-auto-deepseek.sh status'

EOF
        print_status "Shell aliases added to $SHELL_CONFIG"
    fi
}

# Show status
show_status() {
    print_header "Claude-DeepSeek Integration Status"
    echo ""

    # Proxy status
    if check_proxy_status; then
        print_status "Proxy Server: Running (${PROXY_URL})"

        # Get proxy info
        HEALTH=$(curl -s "${PROXY_URL}/health" | jq -r '.status' 2>/dev/null || echo "unknown")
        MODELS=$(curl -s "${PROXY_URL}/v1/models" | jq -r '.data[].id' 2>/dev/null | tr '\n' ', ' | sed 's/,$//')

        echo "  Health: $HEALTH"
        echo "  Models: $MODELS"
    else
        print_error "Proxy Server: Not running"
    fi

    # Claude status
    if command -v claude >/dev/null 2>&1; then
        print_status "Claude Code: Available"
    else
        print_error "Claude Code: Not found"
    fi

    # Configuration files
    echo ""
    echo "Configuration Files:"
    [ -f "$CLAUDE_CONFIG_DIR/claude-deepseek-settings.json" ] && print_status "Claude settings: Configured" || print_warning "Claude settings: Missing"
    [ -f ~/.termux/boot/claude-deepseek-autostart ] && print_status "Termux auto-start: Enabled" || print_warning "Termux auto-start: Disabled"
    [ -f ~/claude-with-deepseek ] && print_status "Claude wrapper: Available" || print_warning "Claude wrapper: Missing"

    # MCP status
    echo ""
    echo "MCP Integration:"
    MCP_LIST=$(claude mcp list 2>/dev/null | grep -q "deepseek" && echo "Configured" || echo "Not configured")
    if [ "$MCP_LIST" = "Configured" ]; then
        print_status "MCP Servers: Configured"
    else
        print_warning "MCP Servers: Not configured"
    fi

    echo ""
    print_header "Quick Start Commands:"
    echo "  claude-deepseek                    # Start Claude with auto-proxy"
    echo "  deepseek 'your prompt'             # Direct DeepSeek usage"
    echo "  start-deepseek                     # Start proxy manually"
    echo "  status-deepseek                    # Show this status"
    echo ""
}

# Full installation
install_full() {
    print_header "Installing Claude-DeepSeek Full Integration"
    echo ""

    start_proxy
    setup_claude_config
    create_termux_service
    create_systemd_service
    create_claude_wrapper
    create_enhanced_mcp_config
    create_desktop_shortcut
    setup_aliases

    echo ""
    print_header "Installation Complete!"
    echo ""
    show_status

    echo ""
    print_header "Next Steps:"
    echo "1. Restart your shell: source ~/.bashrc"
    echo "2. Test integration: claude-deepseek 'Hello DeepSeek'"
    echo "3. Use aliases: deepseek 'Write Python code'"
    echo ""
}

# Main command handling
case "${1:-install}" in
    "install")
        install_full
        ;;
    "start")
        start_proxy
        ;;
    "stop")
        stop_proxy
        ;;
    "restart")
        stop_proxy
        sleep 2
        start_proxy
        ;;
    "status")
        show_status
        ;;
    "config")
        setup_claude_config
        ;;
    "mcp")
        create_enhanced_mcp_config
        ;;
    "aliases")
        setup_aliases
        ;;
    *)
        echo "Usage: $0 [install|start|stop|restart|status|config|mcp|aliases]"
        echo ""
        echo "Commands:"
        echo "  install  - Full installation (default)"
        echo "  start    - Start proxy server"
        echo "  stop     - Stop proxy server"
        echo "  restart  - Restart proxy server"
        echo "  status   - Show status"
        echo "  config   - Setup Claude configuration"
        echo "  mcp      - Setup MCP integration"
        echo "  aliases  - Setup shell aliases"
        ;;
esac