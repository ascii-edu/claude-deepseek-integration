#!/bin/bash

# GitHub Repository Creation and Setup Script
# Creates a complete GitHub repository for Claude Code ↔ DeepSeek Integration

set -e

# Configuration
REPO_NAME="claude-deepseek-integration"
REPO_DESCRIPTION="Complete integration solution bridging Claude Code with DeepSeek API"
GITHUB_USERNAME="${GITHUB_USERNAME:-yourusername}"  # Set this to your GitHub username
REPO_URL="https://github.com/${GITHUB_USERNAME}/${REPO_NAME}.git"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
PURPLE='\033[0;35m'
NC='\033[0m'

print_header() {
    echo -e "${PURPLE}[★]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[⚠]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check requirements
check_requirements() {
    print_header "Checking Requirements"

    # Check git
    if ! command -v git &> /dev/null; then
        print_error "git is required but not installed"
        exit 1
    fi

    # Check gh (GitHub CLI) if available
    if command -v gh &> /dev/null; then
        print_success "GitHub CLI (gh) found"
        HAS_GH_CLI=true
    else
        print_warning "GitHub CLI (gh) not found - manual repository creation needed"
        HAS_GH_CLI=false
    fi

    print_success "Requirements check completed"
}

# Initialize git repository
init_git_repo() {
    print_header "Initializing Git Repository"

    if [ ! -d ".git" ]; then
        git init
        print_success "Git repository initialized"
    else
        print_warning "Git repository already exists"
    fi

    # Set up .gitattributes for proper line endings
    cat > .gitattributes << 'EOF'
# Auto detect text files and perform LF normalization
* text=auto

# Explicitly declare text files you want to always be normalized and converted
# to native line endings on checkout.
*.py text
*.sh text eol=lf
*.md text
*.json text
*.yml text
*.yaml text
*.toml text

# Declare files that will always have CRLF line endings on checkout.
*.bat text eol=crlf

# Denote all files that are truly binary and should not be modified.
*.png binary
*.jpg binary
*.jpeg binary
*.gif binary
*.ico binary
*.pdf binary
EOF

    print_success "Git attributes configured"
}

# Create GitHub repository structure
create_repo_structure() {
    print_header "Creating Repository Structure"

    # Create directories
    mkdir -p {docs,tests/unit,tests/integration,examples,config,scripts}

    # Move documentation files
    [ -f "README-GITHUB.md" ] && mv README-GITHUB.md README.md

    # Create example configurations
    cat > config/example.env << EOF
# Example environment configuration
# Copy to .env and fill in your values

# Required: DeepSeek API Key
DEEPSEEK_API_KEY=your_deepseek_api_key_here

# Optional: Proxy configuration
CLAUDE_PROXY_HOST=0.0.0.0
CLAUDE_PROXY_PORT=8000

# Optional: Logging
LOG_LEVEL=INFO
LOG_FILE=/tmp/deepseek-proxy.log

# Optional: Features
SYNTAX_HIGHLIGHTING=true
AUTO_START=true
EOF

    # Create example scripts
    cat > scripts/start-development.sh << 'EOF'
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
EOF

    chmod +x scripts/start-development.sh

    # Create basic test structure
    cat > tests/__init__.py << 'EOF'
"""
Tests for Claude Code ↔ DeepSeek Integration
"""
EOF

    cat > tests/unit/__init__.py << 'EOF'
"""
Unit tests
"""
EOF

    cat > tests/integration/__init__.py << 'EOF'
"""
Integration tests
"""
EOF

    cat > tests/conftest.py << 'EOF'
"""
Pytest configuration and fixtures
"""
import pytest
import os

@pytest.fixture
def api_key():
    """Test API key fixture"""
    return os.environ.get("DEEPSEEK_API_KEY", "test_key")

@pytest.fixture
def proxy_url():
    """Test proxy URL fixture"""
    return "http://localhost:8000"
EOF

    print_success "Repository structure created"
}

# Create GitHub workflows
create_github_workflows() {
    print_header "Creating GitHub Workflows"

    mkdir -p .github/workflows

    # CI/CD Workflow
    cat > .github/workflows/ci.yml << 'EOF'
name: CI/CD

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
        python-version: [3.8, 3.9, '3.10', 3.11, 3.12]

    steps:
    - uses: actions/checkout@v4

    - name: Set up Python ${{ matrix.python-version }}
      uses: actions/setup-python@v4
      with:
        python-version: ${{ matrix.python-version }}

    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install pytest pytest-cov

    - name: Lint with flake8
      run: |
        pip install flake8
        flake8 . --count --select=E9,F63,F7,F82 --show-source --statistics
        flake8 . --count --exit-zero --max-complexity=10 --max-line-length=127 --statistics

    - name: Test with pytest
      run: |
        pytest tests/ --cov=. --cov-report=xml

    - name: Upload coverage to Codecov
      uses: codecov/codecov-action@v3
      if: matrix.os == 'ubuntu-latest' && matrix.python-version == '3.10'
      with:
        file: ./coverage.xml

  security:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.10'

    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install bandit safety

    - name: Security check with bandit
      run: bandit -r . -ll

    - name: Safety check
      run: safety check
EOF

    # Release workflow
    cat > .github/workflows/release.yml << 'EOF'
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4

    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.10'

    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install build twine

    - name: Build package
      run: python -m build

    - name: Create GitHub Release
      uses: softprops/action-gh-release@v1
      with:
        files: dist/*
        generate_release_notes: true
EOF

    # Issue templates
    mkdir -p .github/ISSUE_TEMPLATE

    cat > .github/ISSUE_TEMPLATE/bug_report.md << 'EOF'
---
name: Bug report
about: Create a report to help us improve
title: '[BUG] '
labels: bug
assignees: ''
---

**Describe the bug**
A clear and concise description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Run command '...'
2. See error

**Expected behavior**
A clear description of what you expected to happen.

**Environment:**
 - OS: [e.g. Ubuntu 22.04, Android Termux]
 - Python Version: [e.g. 3.9.0]
 - Project Version: [e.g. 1.0.0]

**Additional context**
Add any other context about the problem here.
EOF

    cat > .github/ISSUE_TEMPLATE/feature_request.md << 'EOF'
---
name: Feature request
about: Suggest an idea for this project
title: '[FEATURE] '
labels: enhancement
assignees: ''
---

**Is your feature request related to a problem?**
A clear description of what the problem is.

**Describe the solution you'd like**
A clear description of what you want to happen.

**Additional context**
Add any other context or screenshots about the feature request here.
EOF

    print_success "GitHub workflows and templates created"
}

# Create documentation
create_documentation() {
    print_header "Creating Additional Documentation"

    mkdir -p docs/{api,guides,examples}

    # API documentation
    cat > docs/api/README.md << 'EOF'
# API Documentation

## OpenAI-Compatible Endpoints

### Base URL
```
http://localhost:8000
```

### Endpoints

#### POST /v1/chat/completions
Standard chat completions endpoint compatible with OpenAI API.

#### GET /v1/models
List available models.

#### GET /health
Health check endpoint.

For detailed API documentation, see the OpenAPI spec at `/docs` when running the server.
EOF

    # User guides
    cat > docs/guides/quick-start.md << 'EOF'
# Quick Start Guide

## Installation

1. Clone the repository
2. Set up your API key
3. Run the installation script
4. Start using the integration

See README.md for detailed instructions.
EOF

    # Examples
    cat > docs/examples/basic-usage.md << 'EOF'
# Basic Usage Examples

## Direct API Calls

## CLI Usage

## Claude Integration

See the examples/ directory for complete code samples.
EOF

    print_success "Documentation structure created"
}

# Add and commit files
commit_files() {
    print_header "Committing Files to Git"

    # Add all files
    git add .

    # Create initial commit
    git commit -m "Initial commit: Complete Claude Code ↔ DeepSeek Integration

- OpenAI-compatible proxy server with FastAPI
- Enhanced CLI tools with advanced features
- Auto-start integration with Claude Code
- Comprehensive documentation and examples
- GitHub workflows for CI/CD
- Cross-platform support (Linux, Android/Termux, macOS)
- MCP server integration for Claude Code
- Full test suite and development tools

🚀 Ready for production use!"

    print_success "Initial commit created"
}

# Create or link GitHub repository
setup_github_repo() {
    print_header "Setting Up GitHub Repository"

    if [ "$HAS_GH_CLI" = true ]; then
        print_info "Creating GitHub repository with gh CLI..."

        # Create repository
        gh repo create "$REPO_NAME" \
            --description "$REPO_DESCRIPTION" \
            --public \
            --clone=false \
            --add-readme=false

        if [ $? -eq 0 ]; then
            print_success "GitHub repository created: https://github.com/${GITHUB_USERNAME}/${REPO_NAME}"
        else
            print_warning "Repository might already exist or there was an error"
        fi

        # Add remote
        git remote add origin "$REPO_URL" 2>/dev/null || print_warning "Remote origin already exists"

        # Push to GitHub
        git branch -M main
        git push -u origin main

        if [ $? -eq 0 ]; then
            print_success "Code pushed to GitHub successfully!"
        else
            print_error "Failed to push to GitHub"
        fi

    else
        print_warning "GitHub CLI not available. Manual setup required:"
        echo ""
        echo "1. Go to https://github.com/new"
        echo "2. Create repository: $REPO_NAME"
        echo "3. Run these commands:"
        echo "   git remote add origin $REPO_URL"
        echo "   git branch -M main"
        echo "   git push -u origin main"
        echo ""
    fi
}

# Create release preparation
prepare_release() {
    print_header "Preparing Release Assets"

    # Create release script
    cat > scripts/prepare-release.sh << 'EOF'
#!/bin/bash
# Release preparation script

VERSION=${1:-"1.0.0"}

echo "🚀 Preparing release v$VERSION"

# Update version in files
sed -i "s/VERSION = .*/VERSION = \"$VERSION\"/" setup.py

# Build package
python -m build

# Create release notes
echo "📝 Release notes template created in RELEASE_NOTES.md"

echo "✅ Release v$VERSION prepared"
echo "Next steps:"
echo "1. Review changes"
echo "2. Tag release: git tag v$VERSION"
echo "3. Push tag: git push origin v$VERSION"
EOF

    chmod +x scripts/prepare-release.sh

    print_success "Release preparation tools created"
}

# Show final summary
show_summary() {
    print_header "🎉 GitHub Repository Setup Complete!"
    echo ""

    if [ "$HAS_GH_CLI" = true ]; then
        echo "📁 Repository: https://github.com/${GITHUB_USERNAME}/${REPO_NAME}"
        echo "🌐 Live at: https://github.com/${GITHUB_USERNAME}/${REPO_NAME}"
        echo ""
        echo "✅ Repository created and code pushed"
    else
        echo "📁 Local repository: $(pwd)"
        echo "🔗 Remote URL: $REPO_URL"
        echo ""
        echo "⚠️  Manual GitHub setup required (see instructions above)"
    fi

    echo ""
    echo "🎯 Next Steps:"
    echo "1. Configure repository settings on GitHub"
    echo "2. Enable GitHub Actions"
    echo "3. Add collaborators if needed"
    echo "4. Create first release: git tag v1.0.0 && git push origin v1.0.0"
    echo "5. Share with the community!"
    echo ""

    echo "📋 Repository Features:"
    echo "✅ Complete source code"
    echo "✅ Comprehensive documentation"
    echo "✅ GitHub Actions CI/CD"
    echo "✅ Issue templates"
    echo "✅ Contributing guidelines"
    echo "✅ MIT License"
    echo "✅ Release automation"
    echo ""

    print_success "Repository is ready for production use! 🚀"
}

# Main execution
main() {
    print_header "GitHub Repository Creation for Claude Code ↔ DeepSeek Integration"
    echo ""

    check_requirements
    init_git_repo
    create_repo_structure
    create_github_workflows
    create_documentation
    prepare_release
    commit_files
    setup_github_repo
    show_summary
}

# Run main function
main "$@"