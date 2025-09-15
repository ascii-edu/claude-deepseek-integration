# Contributing to Claude Code ↔ DeepSeek Integration

Thank you for your interest in contributing to this project! This document provides guidelines and information for contributors.

## 🤝 How to Contribute

### Ways to Contribute
- 🐛 **Bug Reports** - Report issues and bugs
- 💡 **Feature Requests** - Suggest new features
- 🔧 **Code Contributions** - Submit code improvements
- 📚 **Documentation** - Improve documentation
- 🧪 **Testing** - Help test new features
- 🎨 **Design** - UI/UX improvements
- 📱 **Platform Support** - Add support for new platforms

## 🚀 Getting Started

### Prerequisites
- **Python 3.8+** installed
- **Git** for version control
- **Claude Code** (optional, for full testing)
- **DeepSeek API Key** for testing

### Development Setup
1. **Fork the repository**
   ```bash
   # Fork on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/claude-deepseek-integration.git
   cd claude-deepseek-integration
   ```

2. **Set up development environment**
   ```bash
   # Create virtual environment
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate

   # Install dependencies
   pip install -r requirements.txt
   pip install -r requirements-dev.txt  # Development dependencies
   ```

3. **Configure environment**
   ```bash
   # Copy example environment file
   cp .env.example .env

   # Edit .env with your API keys
   export DEEPSEEK_API_KEY="your_key_here"
   ```

4. **Run tests**
   ```bash
   # Run unit tests
   pytest tests/

   # Run integration tests
   ./test-integration.sh
   ```

## 📋 Development Guidelines

### Code Style
- **Follow PEP 8** for Python code formatting
- **Use type hints** for all function parameters and return values
- **Write docstrings** for all public functions and classes
- **Maximum line length**: 88 characters (Black formatter)
- **Use descriptive variable names**

### Code Quality Tools
```bash
# Format code with Black
black .

# Sort imports with isort
isort .

# Lint with flake8
flake8 .

# Type checking with mypy
mypy .

# Security check with bandit
bandit -r .
```

### Documentation Standards
- **Add docstrings** to all public APIs
- **Update README** for new features
- **Include usage examples** for new functionality
- **Update CHANGELOG** for all changes
- **Comment complex logic** inline

### Testing Requirements
- **Write tests** for all new features
- **Maintain test coverage** above 80%
- **Include integration tests** for major features
- **Test on multiple platforms** when possible
- **Add edge case tests** for error handling

## 🔧 Architecture Overview

### Core Components
```
claude-deepseek-integration/
├── claude-deepseek-proxy.py      # Main proxy server
├── deepseek-coder               # Enhanced CLI
├── deepseek                     # Simple wrapper
├── claude-with-deepseek         # Claude integration
├── claude-auto-deepseek.sh      # Management script
├── config/                      # Configuration files
├── tests/                       # Test suite
└── docs/                        # Documentation
```

### Key Classes and Functions
- **`DeepSeekCoderCLI`** - Main CLI class with all features
- **`DeepSeekProxy`** - FastAPI proxy server
- **API conversion functions** - OpenAI ↔ DeepSeek format conversion
- **Configuration management** - Settings and environment handling
- **Auto-start system** - Service and startup management

## 🐛 Bug Reports

### Before Reporting
1. **Search existing issues** to avoid duplicates
2. **Test with latest version** to ensure bug still exists
3. **Reproduce the issue** with minimal steps
4. **Check logs** for error messages

### Bug Report Template
```markdown
**Bug Description**
A clear description of the bug.

**Steps to Reproduce**
1. Start the proxy server
2. Run command: `deepseek "test prompt"`
3. Observe error...

**Expected Behavior**
What should happen.

**Actual Behavior**
What actually happens.

**Environment**
- OS: [Ubuntu 22.04 / Android Termux / etc.]
- Python Version: [3.9.0]
- Project Version: [1.0.0]
- DeepSeek API Status: [Working / Error]

**Logs**
```
Paste relevant log output here
```

**Additional Context**
Any other context about the problem.
```

## 💡 Feature Requests

### Feature Request Template
```markdown
**Feature Description**
A clear description of the proposed feature.

**Problem Statement**
What problem does this solve?

**Proposed Solution**
How should this feature work?

**Alternative Solutions**
What other approaches could work?

**Additional Context**
Screenshots, mockups, examples, etc.
```

## 🔄 Pull Request Process

### Before Submitting
1. **Create issue** to discuss major changes
2. **Fork the repository** and create feature branch
3. **Write tests** for your changes
4. **Update documentation** as needed
5. **Run all tests** and ensure they pass
6. **Follow code style** guidelines

### Pull Request Template
```markdown
**Description**
Brief description of changes.

**Type of Change**
- [ ] Bug fix (non-breaking change)
- [ ] New feature (non-breaking change)
- [ ] Breaking change (fix or feature that would cause existing functionality to change)
- [ ] Documentation update

**Testing**
- [ ] Tests pass locally
- [ ] Added tests for new functionality
- [ ] Manual testing completed

**Checklist**
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] CHANGELOG.md updated
```

### Review Process
1. **Automated checks** must pass (CI/CD)
2. **Code review** by maintainers
3. **Testing** on multiple platforms
4. **Documentation review**
5. **Merge** when approved

## 📚 Documentation

### Documentation Types
- **API Documentation** - Inline docstrings and OpenAPI specs
- **User Guides** - Step-by-step tutorials
- **Developer Guides** - Architecture and development info
- **Reference** - Complete API and configuration reference

### Writing Guidelines
- **Use clear, simple language**
- **Include practical examples**
- **Keep content up-to-date**
- **Cross-reference related topics**
- **Test all code examples**

## 🧪 Testing

### Test Structure
```
tests/
├── unit/                    # Unit tests
│   ├── test_proxy.py
│   ├── test_cli.py
│   └── test_config.py
├── integration/             # Integration tests
│   ├── test_api_endpoints.py
│   ├── test_claude_integration.py
│   └── test_auto_start.py
├── fixtures/               # Test data and fixtures
└── conftest.py            # Pytest configuration
```

### Test Categories
- **Unit Tests** - Test individual functions and classes
- **Integration Tests** - Test component interactions
- **API Tests** - Test all API endpoints
- **CLI Tests** - Test command-line interfaces
- **Platform Tests** - Test on different operating systems

### Running Tests
```bash
# All tests
pytest

# Specific test file
pytest tests/unit/test_proxy.py

# With coverage
pytest --cov=. --cov-report=html

# Integration tests only
pytest tests/integration/

# Verbose output
pytest -v

# Stop on first failure
pytest -x
```

## 🎯 Priority Areas

### High Priority
- 🐛 **Bug fixes** - Stability improvements
- 📱 **Mobile support** - Android/Termux enhancements
- 🔧 **Configuration** - Better config management
- 🚀 **Performance** - Speed and efficiency improvements

### Medium Priority
- 💡 **New features** - Additional AI model support
- 🎨 **UI improvements** - Better user experience
- 📚 **Documentation** - More comprehensive guides
- 🧪 **Testing** - Expanded test coverage

### Future Ideas
- 🌐 **Web interface** - Browser-based configuration
- 📊 **Analytics** - Usage tracking and insights
- 🔌 **Plugin system** - Extensible architecture
- 🐳 **Docker support** - Containerized deployment

## 🏷️ Issue Labels

### Type Labels
- `bug` - Something isn't working
- `enhancement` - New feature or improvement
- `documentation` - Documentation needs
- `testing` - Testing related
- `refactoring` - Code cleanup

### Priority Labels
- `priority-high` - Urgent issues
- `priority-medium` - Normal priority
- `priority-low` - Nice to have

### Platform Labels
- `android` - Android/Termux specific
- `linux` - Linux specific
- `windows` - Windows specific
- `macos` - macOS specific

### Status Labels
- `help-wanted` - Community help needed
- `good-first-issue` - Good for newcomers
- `work-in-progress` - Currently being worked on

## 📞 Communication

### Where to Get Help
- **GitHub Issues** - Bug reports and feature requests
- **GitHub Discussions** - Questions and general discussion
- **Pull Request Comments** - Code review discussions

### Response Times
- **Bug reports**: Within 48 hours
- **Feature requests**: Within 1 week
- **Pull requests**: Within 1 week
- **Questions**: Within 24-48 hours

## 📝 License

By contributing to this project, you agree that your contributions will be licensed under the same MIT License that covers the project.

## 🙏 Recognition

Contributors will be recognized in:
- **CONTRIBUTORS.md** file
- **GitHub contributor list**
- **Release notes** for significant contributions
- **Special thanks** section in documentation

---

Thank you for contributing to making Claude Code ↔ DeepSeek Integration better for everyone! 🚀