#!/usr/bin/env python3
"""
Setup script for Claude Code ↔ DeepSeek Integration
"""

from setuptools import setup, find_packages
import os
import sys

# Check Python version
if sys.version_info < (3, 8):
    print("ERROR: This package requires Python 3.8 or higher")
    sys.exit(1)

# Read README for long description
def read_file(filename):
    with open(filename, 'r', encoding='utf-8') as f:
        return f.read()

# Read requirements
def read_requirements(filename):
    with open(filename, 'r', encoding='utf-8') as f:
        return [line.strip() for line in f if line.strip() and not line.startswith('#')]

# Get version from environment or default
VERSION = os.environ.get('VERSION', '1.0.0')

# Package metadata
PACKAGE_NAME = "claude-deepseek-integration"
DESCRIPTION = "Complete integration solution bridging Claude Code with DeepSeek API"
LONG_DESCRIPTION = read_file("README-GITHUB.md")
AUTHOR = "Claude Code Community"
AUTHOR_EMAIL = "community@claude-code.com"
URL = "https://github.com/yourusername/claude-deepseek-integration"
LICENSE = "MIT"

# Requirements
INSTALL_REQUIRES = [
    "fastapi>=0.116.0",
    "uvicorn[standard]>=0.35.0",
    "httpx>=0.28.0",
    "requests>=2.32.0",
    "pydantic>=2.11.0",
    "pygments>=2.19.0",
    "click>=8.2.0",
    "python-dateutil>=2.8.0",
    "anyio>=4.9.0",
]

EXTRAS_REQUIRE = {
    "dev": [
        "pytest>=7.0.0",
        "pytest-asyncio>=0.21.0",
        "pytest-cov>=4.0.0",
        "black>=23.0.0",
        "isort>=5.12.0",
        "flake8>=6.0.0",
        "mypy>=1.0.0",
        "bandit>=1.7.0",
    ],
    "rich": [
        "rich>=13.0.0",
    ],
    "security": [
        "cryptography>=42.0.0",
        "PyJWT>=2.8.0",
    ],
    "monitoring": [
        "structlog>=24.0.0",
    ]
}

# All extras combined
EXTRAS_REQUIRE["all"] = list(set(sum(EXTRAS_REQUIRE.values(), [])))

# Classifiers
CLASSIFIERS = [
    "Development Status :: 5 - Production/Stable",
    "Intended Audience :: Developers",
    "License :: OSI Approved :: MIT License",
    "Programming Language :: Python :: 3",
    "Programming Language :: Python :: 3.8",
    "Programming Language :: Python :: 3.9",
    "Programming Language :: Python :: 3.10",
    "Programming Language :: Python :: 3.11",
    "Programming Language :: Python :: 3.12",
    "Topic :: Software Development :: Libraries :: Python Modules",
    "Topic :: Internet :: WWW/HTTP :: HTTP Servers",
    "Topic :: Scientific/Engineering :: Artificial Intelligence",
    "Operating System :: OS Independent",
    "Environment :: Console",
    "Framework :: FastAPI",
]

# Keywords
KEYWORDS = [
    "claude-code", "deepseek", "ai", "api", "proxy", "integration",
    "openai-compatible", "fastapi", "cli", "assistant", "coding"
]

# Entry points for console scripts
ENTRY_POINTS = {
    "console_scripts": [
        "claude-deepseek-proxy=claude_deepseek_proxy:main",
        "deepseek-cli=deepseek_coder:main",
        "claude-with-deepseek=claude_with_deepseek:main",
    ]
}

# Package data
PACKAGE_DATA = {
    "claude_deepseek_integration": [
        "config/*.json",
        "templates/*.sh",
        "services/*.service",
    ]
}

# Data files
DATA_FILES = [
    ("share/claude-deepseek-integration", [
        "claude-deepseek-config.json",
        "claude-auto-deepseek.sh",
        "install-deepseek-cli.sh",
        "setup-claude-deepseek-gateway.sh",
    ]),
    ("share/doc/claude-deepseek-integration", [
        "README-GITHUB.md",
        "CHANGELOG.md",
        "CONTRIBUTING.md",
        "LICENSE",
    ]),
]

# Project URLs
PROJECT_URLS = {
    "Homepage": URL,
    "Repository": URL,
    "Documentation": f"{URL}/wiki",
    "Issue Tracker": f"{URL}/issues",
    "Changelog": f"{URL}/blob/main/CHANGELOG.md",
    "Discussions": f"{URL}/discussions",
}

setup(
    name=PACKAGE_NAME,
    version=VERSION,
    description=DESCRIPTION,
    long_description=LONG_DESCRIPTION,
    long_description_content_type="text/markdown",
    author=AUTHOR,
    author_email=AUTHOR_EMAIL,
    url=URL,
    project_urls=PROJECT_URLS,
    license=LICENSE,

    # Package discovery
    packages=find_packages(exclude=["tests*", "examples*", "docs*"]),
    package_data=PACKAGE_DATA,
    data_files=DATA_FILES,
    include_package_data=True,

    # Dependencies
    install_requires=INSTALL_REQUIRES,
    extras_require=EXTRAS_REQUIRE,
    python_requires=">=3.8",

    # Console scripts
    entry_points=ENTRY_POINTS,

    # Metadata
    classifiers=CLASSIFIERS,
    keywords=" ".join(KEYWORDS),
    platforms=["any"],
    zip_safe=False,

    # Options
    options={
        "bdist_wheel": {
            "universal": False
        }
    }
)

# Post-install message
print("""
🚀 Claude Code ↔ DeepSeek Integration installed successfully!

Next steps:
1. Set your API key: export DEEPSEEK_API_KEY="your_key_here"
2. Run setup: claude-auto-deepseek.sh install
3. Start using: claude-with-deepseek

For help: https://github.com/yourusername/claude-deepseek-integration
""")