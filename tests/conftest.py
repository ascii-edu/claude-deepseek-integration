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
