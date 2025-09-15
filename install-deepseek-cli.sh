#!/bin/bash

# DeepSeek Coder CLI Installation Script
# This script installs the DeepSeek CLI with all dependencies

set -e

echo "🚀 DeepSeek Coder CLI Installation Script"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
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

# Check if running on Termux
check_environment() {
    print_step "Checking environment..."

    if [ -n "$TERMUX_VERSION" ]; then
        print_status "Running on Termux Android"
        PACKAGE_MANAGER="pkg"
        INSTALL_DIR="/data/data/com.termux/files/usr/bin"
    elif command -v apt &> /dev/null; then
        print_status "Running on Debian/Ubuntu"
        PACKAGE_MANAGER="apt"
        INSTALL_DIR="/usr/local/bin"
    elif command -v yum &> /dev/null; then
        print_status "Running on CentOS/RHEL"
        PACKAGE_MANAGER="yum"
        INSTALL_DIR="/usr/local/bin"
    elif command -v pacman &> /dev/null; then
        print_status "Running on Arch Linux"
        PACKAGE_MANAGER="pacman"
        INSTALL_DIR="/usr/local/bin"
    else
        print_warning "Unknown package manager, assuming manual installation"
        PACKAGE_MANAGER="manual"
        INSTALL_DIR="$HOME/.local/bin"
    fi

    print_status "Installation directory: $INSTALL_DIR"
}

# Install Python and pip if not available
install_python() {
    print_step "Checking Python installation..."

    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
        print_status "Python3 is installed: $PYTHON_VERSION"
    else
        print_warning "Python3 not found, installing..."

        case $PACKAGE_MANAGER in
            "pkg")
                pkg update && pkg install python
                ;;
            "apt")
                sudo apt update && sudo apt install -y python3 python3-pip
                ;;
            "yum")
                sudo yum install -y python3 python3-pip
                ;;
            "pacman")
                sudo pacman -S python python-pip
                ;;
            "manual")
                print_error "Please install Python3 manually"
                exit 1
                ;;
        esac
    fi

    # Check pip
    if command -v pip3 &> /dev/null || command -v pip &> /dev/null; then
        print_status "pip is available"
    else
        print_warning "pip not found, installing..."
        if [ "$PACKAGE_MANAGER" = "pkg" ]; then
            pkg install python-pip
        fi
    fi
}

# Install required Python packages
install_dependencies() {
    print_step "Installing Python dependencies..."

    # Determine pip command
    if command -v pip3 &> /dev/null; then
        PIP_CMD="pip3"
    elif command -v pip &> /dev/null; then
        PIP_CMD="pip"
    else
        print_error "pip not found"
        exit 1
    fi

    # Install required packages
    print_status "Installing requests..."
    $PIP_CMD install requests

    print_status "Installing pygments (optional, for syntax highlighting)..."
    $PIP_CMD install pygments || print_warning "pygments installation failed (optional dependency)"

    print_status "Dependencies installed successfully"
}

# Install the CLI script
install_cli() {
    print_step "Installing DeepSeek CLI..."

    # Check if the script exists in current directory
    if [ -f "deepseek-coder" ]; then
        CLI_SOURCE="deepseek-coder"
    elif [ -f "/data/data/com.termux/files/home/deepseek-coder" ]; then
        CLI_SOURCE="/data/data/com.termux/files/home/deepseek-coder"
    else
        print_error "deepseek-coder script not found"
        exit 1
    fi

    # Create installation directory if it doesn't exist
    if [ ! -d "$INSTALL_DIR" ]; then
        if [ "$INSTALL_DIR" = "/usr/local/bin" ]; then
            sudo mkdir -p "$INSTALL_DIR"
        else
            mkdir -p "$INSTALL_DIR"
        fi
    fi

    # Copy the script
    if [ "$INSTALL_DIR" = "/usr/local/bin" ]; then
        sudo cp "$CLI_SOURCE" "$INSTALL_DIR/deepseek-coder"
        sudo chmod +x "$INSTALL_DIR/deepseek-coder"
    else
        cp "$CLI_SOURCE" "$INSTALL_DIR/deepseek-coder"
        chmod +x "$INSTALL_DIR/deepseek-coder"
    fi

    print_status "CLI installed to $INSTALL_DIR/deepseek-coder"
}

# Setup PATH if needed
setup_path() {
    print_step "Setting up PATH..."

    # Check if install directory is in PATH
    if echo "$PATH" | grep -q "$INSTALL_DIR"; then
        print_status "Installation directory is already in PATH"
        return
    fi

    # Add to PATH in shell config files
    SHELL_CONFIG=""
    if [ -n "$BASH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
    elif [ -n "$ZSH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
    else
        SHELL_CONFIG="$HOME/.bashrc"  # Default fallback
    fi

    if [ -f "$SHELL_CONFIG" ]; then
        if ! grep -q "$INSTALL_DIR" "$SHELL_CONFIG"; then
            echo "export PATH=\"$INSTALL_DIR:\$PATH\"" >> "$SHELL_CONFIG"
            print_status "Added $INSTALL_DIR to PATH in $SHELL_CONFIG"
            print_warning "Please restart your shell or run: source $SHELL_CONFIG"
        else
            print_status "PATH already configured in $SHELL_CONFIG"
        fi
    fi
}

# Create alias for convenience
create_alias() {
    print_step "Creating convenient aliases..."

    SHELL_CONFIG=""
    if [ -n "$BASH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
    elif [ -n "$ZSH_VERSION" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
    else
        SHELL_CONFIG="$HOME/.bashrc"
    fi

    if [ -f "$SHELL_CONFIG" ]; then
        # Add useful aliases
        if ! grep -q "alias dsc=" "$SHELL_CONFIG"; then
            echo "alias dsc='deepseek-coder'" >> "$SHELL_CONFIG"
            echo "alias deepseek='deepseek-coder --interactive'" >> "$SHELL_CONFIG"
            echo "alias code-review='deepseek-coder --review'" >> "$SHELL_CONFIG"
            print_status "Added convenient aliases to $SHELL_CONFIG"
        fi
    fi
}

# Test installation
test_installation() {
    print_step "Testing installation..."

    if command -v deepseek-coder &> /dev/null; then
        print_status "✅ deepseek-coder command is available"

        # Test basic functionality (without API key)
        if deepseek-coder --help &> /dev/null; then
            print_status "✅ Help command works"
        else
            print_warning "Help command failed"
        fi
    else
        print_error "❌ deepseek-coder command not found"
        print_warning "You may need to restart your shell or add $INSTALL_DIR to your PATH manually"
    fi
}

# Setup API key
setup_api_key() {
    print_step "Setting up API key..."

    echo ""
    echo "To use the DeepSeek CLI, you need to set your API key."
    echo "You can get one from: https://platform.deepseek.com/"
    echo ""
    echo "Ways to set your API key:"
    echo "1. Export as environment variable:"
    echo "   export DEEPSEEK_API_KEY='your_api_key_here'"
    echo ""
    echo "2. Add to your shell config file (~/.bashrc or ~/.zshrc):"
    echo "   echo 'export DEEPSEEK_API_KEY=\"your_api_key_here\"' >> ~/.bashrc"
    echo ""
    echo "3. Use the --api-key parameter:"
    echo "   deepseek-coder --api-key 'your_key' --interactive"
    echo ""

    read -p "Do you want to set your API key now? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        read -p "Enter your DeepSeek API key: " API_KEY
        if [ -n "$API_KEY" ]; then
            SHELL_CONFIG=""
            if [ -n "$BASH_VERSION" ]; then
                SHELL_CONFIG="$HOME/.bashrc"
            elif [ -n "$ZSH_VERSION" ]; then
                SHELL_CONFIG="$HOME/.zshrc"
            else
                SHELL_CONFIG="$HOME/.bashrc"
            fi

            echo "export DEEPSEEK_API_KEY=\"$API_KEY\"" >> "$SHELL_CONFIG"
            export DEEPSEEK_API_KEY="$API_KEY"
            print_status "API key added to $SHELL_CONFIG"
        fi
    fi
}

# Show usage examples
show_examples() {
    print_step "Usage Examples"

    echo ""
    echo "🚀 Quick Start Examples:"
    echo ""
    echo "1. Interactive mode:"
    echo "   deepseek-coder --interactive"
    echo "   # or use the alias:"
    echo "   deepseek"
    echo ""
    echo "2. Generate code:"
    echo "   deepseek-coder -p \"Create a Python Flask API with authentication\""
    echo ""
    echo "3. Review code:"
    echo "   deepseek-coder --file mycode.py --review"
    echo "   # or use the alias:"
    echo "   code-review mycode.py"
    echo ""
    echo "4. Debug code:"
    echo "   deepseek-coder --file buggy.py --debug"
    echo ""
    echo "5. Create a project:"
    echo "   deepseek-coder --project web:myapp --language python"
    echo ""
    echo "6. Interactive commands:"
    echo "   /help           - Show all commands"
    echo "   /review file.py - Review code"
    echo "   /run python     - Execute generated code"
    echo "   /write          - Save code to files"
    echo ""
    echo "📚 For more information, run: deepseek-coder --help"
}

# Main installation process
main() {
    echo ""
    check_environment
    install_python
    install_dependencies
    install_cli
    setup_path
    create_alias
    test_installation
    setup_api_key
    show_examples

    echo ""
    echo "🎉 Installation completed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. Restart your shell or run: source ~/.bashrc"
    echo "2. Set your API key if you haven't already"
    echo "3. Start using: deepseek-coder --interactive"
    echo ""
    echo "Happy coding! 🚀"
}

# Run main function
main "$@"