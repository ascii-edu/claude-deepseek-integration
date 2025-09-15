# 🚀 Claude Code ↔ DeepSeek Integration

A complete integration solution that bridges Claude Code with DeepSeek API, providing seamless AI-powered coding assistance with auto-start capabilities and professional tooling.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Python 3.8+](https://img.shields.io/badge/python-3.8+-blue.svg)](https://www.python.org/downloads/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.68+-green.svg)](https://fastapi.tiangolo.com/)

## ✨ Features

- 🔄 **Auto-Start Integration** - Automatic proxy startup with Claude Code
- 🌐 **OpenAI-Compatible API** - Seamless integration with existing tools
- 🚀 **Multiple Access Methods** - CLI, Interactive Mode, Claude Integration
- 🔧 **Advanced Tooling** - Code review, explanation, debugging, refactoring
- 📱 **Android/Termux Support** - Full mobile development environment
- 🛠️ **MCP Server Integration** - Native Claude Code MCP support
- ⚡ **Streaming Responses** - Real-time AI responses
- 🔒 **Secure Configuration** - Environment-based API key management

## 🎨 Professional Design

Beautiful, modern interface with carefully crafted icons and branding:

### 🖼️ Icon Showcase

<div align="center">
  <img src="out/png/icon_128x128.png" alt="Main Icon" width="128" height="128"/>
  <img src="out_fusion/png/icon_128x128.png" alt="Fusion Icon" width="128" height="128"/>
</div>

**Available Formats:**
- 📱 **PNG Icons** - 16×16 to 1024×1024 pixels for all platforms
- 🖥️ **ICNS Icons** - Native macOS application icons
- 🎨 **SVG Masters** - Scalable vector graphics for any resolution

**Icon Variants:**
- **Master Design** (`claude_deepseek_icon_master.svg`) - Classic Claude-DeepSeek fusion
- **Fusion Design** (`claude_deepseek_fusion.svg`) - Advanced integration aesthetic

### 🌐 Web Interface

Experience our beautiful web interface at `http://localhost:8000/` featuring:

- ✨ **Animated Logo** - Smooth floating animations
- 🎨 **Gradient Backgrounds** - Professional purple-blue gradients
- 📊 **Live Statistics** - Real-time API usage metrics
- 📱 **Responsive Design** - Works on all devices
- 🔌 **API Explorer** - Interactive endpoint documentation

## 🎯 Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/ascii-edu/claude-deepseek-integration.git
cd claude-deepseek-integration
```

### 2. Set API Key
```bash
export DEEPSEEK_API_KEY="your_deepseek_api_key_here"
```

### 3. Install & Run
```bash
# Full auto-installation
./claude-auto-deepseek.sh install

# Or manual installation
pip install fastapi uvicorn httpx pygments requests
chmod +x *.sh deepseek-coder deepseek
```

### 4. Start Using
```bash
# Claude with auto-DeepSeek integration
claude-with-deepseek

# Direct DeepSeek access
deepseek "Write a Python web scraper"

# Interactive mode
deepseek --interactive
```

## 🛠️ Components

### Core Files
- **`claude-deepseek-proxy.py`** - Main proxy server (OpenAI-compatible API)
- **`deepseek-coder`** - Enhanced CLI with advanced features
- **`deepseek`** - Simple wrapper for direct access
- **`claude-with-deepseek`** - Claude Code integration wrapper
- **`claude-auto-deepseek.sh`** - Auto-start and management script

### Configuration
- **`claude-deepseek-config.json`** - MCP server configuration
- **`install-deepseek-cli.sh`** - Automated installer
- **`setup-claude-deepseek-gateway.sh`** - Gateway setup script

## 📖 Usage Examples

### Code Generation
```bash
# Create a complete web application
deepseek "Create a Flask REST API with JWT authentication, SQLAlchemy ORM, and proper error handling"

# Generate React components
deepseek "Create a responsive React dashboard component with charts and user management"
```

### Code Analysis
```bash
# Review code from file
deepseek --review "$(cat mycode.py)"

# Explain complex algorithms
deepseek --explain "$(cat algorithm.js)"

# Debug problematic code
deepseek --debug "$(cat buggy_script.py)"
```

### Interactive Development
```bash
# Start interactive session
deepseek --interactive

# Available commands in interactive mode:
# > help                    - Show commands
# > model deepseek-coder    - Switch model
# > temp 0.8               - Set temperature
# > clear                  - Clear screen
# > quit                   - Exit
```

### Claude Code Integration
```bash
# Start Claude with DeepSeek auto-integration
claude-with-deepseek

# Silent mode (no banner)
claude-with-deepseek --quiet

# Direct prompts through Claude
claude-with-deepseek -p "Write a machine learning script"
```

## 🔧 API Endpoints

The proxy server provides OpenAI-compatible endpoints:

### Base URL: `http://localhost:8000`

- **`POST /v1/chat/completions`** - Chat completions (OpenAI compatible)
- **`GET /v1/models`** - List available models
- **`GET /health`** - Health check
- **`POST /v1/completions`** - Legacy completions endpoint

### Available Models
- **`deepseek-coder`** - Standard DeepSeek Coder model
- **`deepseek-coder-claude-enhanced`** - Enhanced with CLI integration

### Example API Usage
```bash
curl -X POST http://localhost:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek-coder",
    "messages": [{"role": "user", "content": "Write a Python function"}],
    "temperature": 0.7,
    "stream": false
  }'
```

## ⚙️ Configuration

### Environment Variables
```bash
# Required
export DEEPSEEK_API_KEY="your_api_key_here"

# Optional
export CLAUDE_PROXY_HOST="0.0.0.0"      # Default: 0.0.0.0
export CLAUDE_PROXY_PORT="8000"          # Default: 8000
```

### MCP Configuration
The system automatically configures Claude Code MCP servers:

```json
{
  "name": "deepseek-proxy",
  "command": "python3",
  "args": ["/path/to/claude-deepseek-proxy.py"],
  "env": {
    "DEEPSEEK_API_KEY": "your_key_here"
  }
}
```

## 🚀 Advanced Features

### Auto-Start System
```bash
# Check integration status
./claude-auto-deepseek.sh status

# Manual proxy control
./claude-auto-deepseek.sh start|stop|restart

# Setup auto-start for Termux/Android
./claude-auto-deepseek.sh install
```

### Shell Aliases
After installation, these aliases are available:
```bash
claude-deepseek    # Full Claude integration
deepseek          # Direct DeepSeek access
ds                # Short alias for deepseek
start-deepseek    # Start proxy manually
stop-deepseek     # Stop proxy
status-deepseek   # Show status
```

### Enhanced CLI Features
```bash
# Project generation
deepseek-coder --project web:myapp --language python

# Code execution
deepseek-coder --file script.py --review --language python

# Test generation
deepseek-coder --file module.py --tests

# Interactive with history
deepseek-coder --session my-project --interactive
```

## 📱 Android/Termux Support

Full support for Android development via Termux:

### Auto-Start Boot Service
```bash
# Automatic setup
./claude-auto-deepseek.sh install

# Manual boot service setup
mkdir -p ~/.termux/boot
cp termux-boot-service ~/.termux/boot/claude-deepseek
chmod +x ~/.termux/boot/claude-deepseek
```

### Termux-Specific Features
- **Background service management**
- **Boot integration**
- **Mobile-optimized interface**
- **Resource-efficient operation**

## 🔍 Troubleshooting

### Common Issues

#### Proxy Won't Start
```bash
# Check API key
echo $DEEPSEEK_API_KEY

# Check port availability
lsof -i :8000

# Manual start with logs
python3 claude-deepseek-proxy.py
```

#### Claude Integration Problems
```bash
# Check MCP status
claude mcp list

# Reconfigure MCP
./claude-auto-deepseek.sh mcp

# Test proxy directly
curl http://localhost:8000/health
```

#### Performance Issues
```bash
# Check proxy logs
tail -f /tmp/deepseek-proxy.log

# Monitor resource usage
top -p $(pgrep -f deepseek-proxy)

# Restart proxy
./claude-auto-deepseek.sh restart
```

## 🏗️ Development

### Local Development Setup
```bash
# Clone repository
git clone https://github.com/ascii-edu/claude-deepseek-integration.git
cd claude-deepseek-integration

# Create virtual environment
python -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run in development mode
python claude-deepseek-proxy.py
```

### Testing
```bash
# Test proxy health
curl http://localhost:8000/health

# Test models endpoint
curl http://localhost:8000/v1/models

# Run integration tests
./test-integration.sh
```

## 📋 Requirements

### System Requirements
- **Python 3.8+**
- **Internet connection** for DeepSeek API
- **curl** (for testing)
- **jq** (optional, for JSON parsing)

### Python Dependencies
```
fastapi>=0.68.0
uvicorn[standard]>=0.15.0
httpx>=0.24.0
requests>=2.25.0
pygments>=2.0.0
```

### Optional Dependencies
- **Claude Code CLI** (for full integration)
- **git** (for version control)
- **systemd** (for service management on Linux)

## 🤝 Contributing

1. **Fork the repository**
2. **Create feature branch**: `git checkout -b feature/amazing-feature`
3. **Commit changes**: `git commit -m 'Add amazing feature'`
4. **Push to branch**: `git push origin feature/amazing-feature`
5. **Open Pull Request**

### Development Guidelines
- Follow **PEP 8** for Python code
- Add **type hints** for new functions
- Include **docstrings** for public APIs
- Write **tests** for new features
- Update **documentation** for changes

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **DeepSeek** for providing the excellent AI API
- **Anthropic** for Claude Code
- **FastAPI** for the excellent web framework
- **Community contributors** who helped improve this project

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/claude-deepseek-integration/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/claude-deepseek-integration/discussions)
- **Documentation**: [Wiki](https://github.com/yourusername/claude-deepseek-integration/wiki)

## 🔗 Links

- [DeepSeek API Documentation](https://platform.deepseek.com/api-docs)
- [Claude Code Documentation](https://claude.ai/code)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [OpenAI API Specification](https://platform.openai.com/docs/api-reference)

---

**⭐ If this project helped you, please give it a star! ⭐**