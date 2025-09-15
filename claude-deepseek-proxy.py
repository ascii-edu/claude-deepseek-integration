#!/usr/bin/env python3
"""
Claude Code <-> DeepSeek API Proxy/Gateway
Provides OpenAI-compatible API endpoint that proxies to DeepSeek
"""

import json
import asyncio
import logging
from typing import Dict, Any, Optional, AsyncGenerator
from datetime import datetime
import os
import subprocess
import uuid

try:
    from fastapi import FastAPI, Request, HTTPException, Response
    from fastapi.responses import StreamingResponse, HTMLResponse
    from fastapi.staticfiles import StaticFiles
    from fastapi.templating import Jinja2Templates
    from fastapi.middleware.cors import CORSMiddleware
    import uvicorn
    import httpx
except ImportError:
    print("Installing required packages...")
    subprocess.run(["pip", "install", "fastapi", "uvicorn", "httpx", "jinja2"], check=True)
    from fastapi import FastAPI, Request, HTTPException, Response
    from fastapi.responses import StreamingResponse, HTMLResponse
    from fastapi.staticfiles import StaticFiles
    from fastapi.templating import Jinja2Templates
    from fastapi.middleware.cors import CORSMiddleware
    import uvicorn
    import httpx

# Configuration
DEEPSEEK_API_KEY = os.getenv("DEEPSEEK_API_KEY")
DEEPSEEK_BASE_URL = "https://api.deepseek.com/v1"
PROXY_HOST = "0.0.0.0"
PROXY_PORT = 8000
CLAUDE_CODE_CLI_PATH = "/data/data/com.termux/files/home/deepseek-coder"

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title="Claude Code <-> DeepSeek Proxy",
    description="OpenAI-compatible API proxy for DeepSeek via Claude Code",
    version="1.0.0"
)

# Setup templates and static files
templates = Jinja2Templates(directory="templates")
app.mount("/static", StaticFiles(directory="static"), name="static")

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class DeepSeekProxy:
    def __init__(self):
        self.client = httpx.AsyncClient(timeout=120.0)

    async def chat_completion(self, request_data: Dict[str, Any], stream: bool = False):
        """Convert OpenAI format to DeepSeek format and proxy the request"""

        # Convert OpenAI format to DeepSeek format
        deepseek_request = {
            "model": request_data.get("model", "deepseek-coder"),
            "messages": request_data.get("messages", []),
            "temperature": request_data.get("temperature", 0.7),
            "max_tokens": request_data.get("max_tokens", 4000),
            "stream": stream
        }

        headers = {
            "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
            "Content-Type": "application/json"
        }

        url = f"{DEEPSEEK_BASE_URL}/chat/completions"

        try:
            if stream:
                return await self._stream_response(url, deepseek_request, headers)
            else:
                response = await self.client.post(url, json=deepseek_request, headers=headers)
                response.raise_for_status()

                deepseek_response = response.json()

                # Convert DeepSeek response to OpenAI format
                openai_response = self._convert_to_openai_format(deepseek_response)
                return openai_response

        except httpx.HTTPError as e:
            logger.error(f"HTTP error: {e}")
            raise HTTPException(status_code=500, detail=f"API request failed: {e}")
        except Exception as e:
            logger.error(f"Error: {e}")
            raise HTTPException(status_code=500, detail=str(e))

    async def _stream_response(self, url: str, data: Dict, headers: Dict) -> AsyncGenerator[str, None]:
        """Handle streaming responses"""
        async with self.client.stream("POST", url, json=data, headers=headers) as response:
            response.raise_for_status()

            async for line in response.aiter_lines():
                if line.startswith("data: "):
                    json_str = line[6:]
                    if json_str.strip() == "[DONE]":
                        yield "data: [DONE]\n\n"
                        break

                    try:
                        deepseek_chunk = json.loads(json_str)
                        openai_chunk = self._convert_chunk_to_openai_format(deepseek_chunk)
                        yield f"data: {json.dumps(openai_chunk)}\n\n"
                    except json.JSONDecodeError:
                        continue

    def _convert_to_openai_format(self, deepseek_response: Dict) -> Dict:
        """Convert DeepSeek response format to OpenAI format"""
        return {
            "id": f"chatcmpl-{uuid.uuid4().hex[:8]}",
            "object": "chat.completion",
            "created": int(datetime.now().timestamp()),
            "model": deepseek_response.get("model", "deepseek-coder"),
            "choices": [
                {
                    "index": 0,
                    "message": {
                        "role": "assistant",
                        "content": deepseek_response["choices"][0]["message"]["content"]
                    },
                    "finish_reason": deepseek_response["choices"][0].get("finish_reason", "stop")
                }
            ],
            "usage": deepseek_response.get("usage", {
                "prompt_tokens": 0,
                "completion_tokens": 0,
                "total_tokens": 0
            })
        }

    def _convert_chunk_to_openai_format(self, deepseek_chunk: Dict) -> Dict:
        """Convert DeepSeek streaming chunk to OpenAI format"""
        return {
            "id": f"chatcmpl-{uuid.uuid4().hex[:8]}",
            "object": "chat.completion.chunk",
            "created": int(datetime.now().timestamp()),
            "model": deepseek_chunk.get("model", "deepseek-coder"),
            "choices": [
                {
                    "index": 0,
                    "delta": deepseek_chunk["choices"][0].get("delta", {}),
                    "finish_reason": deepseek_chunk["choices"][0].get("finish_reason")
                }
            ]
        }

    async def claude_code_integration(self, request_data: Dict[str, Any]) -> Dict[str, Any]:
        """Use Claude Code CLI for enhanced processing"""
        try:
            messages = request_data.get("messages", [])
            last_message = messages[-1]["content"] if messages else ""

            # Determine the type of request and use appropriate CLI command
            if any(keyword in last_message.lower() for keyword in ["review", "analyze", "check"]):
                mode = "--review"
            elif any(keyword in last_message.lower() for keyword in ["explain", "understand", "how"]):
                mode = "--explain"
            elif any(keyword in last_message.lower() for keyword in ["debug", "fix", "error", "bug"]):
                mode = "--debug"
            elif any(keyword in last_message.lower() for keyword in ["refactor", "improve", "optimize"]):
                mode = "--refactor"
            elif any(keyword in last_message.lower() for keyword in ["test", "testing", "unit test"]):
                mode = "--tests"
            else:
                mode = "--prompt"

            # Build command
            cmd = [
                "python3", CLAUDE_CODE_CLI_PATH,
                mode, last_message,
                "--api-key", DEEPSEEK_API_KEY,
                "--temperature", str(request_data.get("temperature", 0.7)),
                "--max-tokens", str(request_data.get("max_tokens", 4000))
            ]

            # Execute command
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=120)

            if result.returncode == 0:
                # Create OpenAI-compatible response
                return {
                    "id": f"chatcmpl-{uuid.uuid4().hex[:8]}",
                    "object": "chat.completion",
                    "created": int(datetime.now().timestamp()),
                    "model": "deepseek-coder-claude-enhanced",
                    "choices": [
                        {
                            "index": 0,
                            "message": {
                                "role": "assistant",
                                "content": result.stdout
                            },
                            "finish_reason": "stop"
                        }
                    ],
                    "usage": {
                        "prompt_tokens": len(last_message) // 4,
                        "completion_tokens": len(result.stdout) // 4,
                        "total_tokens": (len(last_message) + len(result.stdout)) // 4
                    }
                }
            else:
                # Fallback to regular proxy
                return await self.chat_completion(request_data, stream=False)

        except Exception as e:
            logger.warning(f"Claude Code integration failed, falling back to proxy: {e}")
            return await self.chat_completion(request_data, stream=False)

# Initialize proxy
proxy = DeepSeekProxy()

@app.get("/", response_class=HTMLResponse)
async def root(request: Request):
    """Beautiful web interface with icons"""
    return templates.TemplateResponse("index.html", {"request": request})

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

@app.get("/v1/models")
async def list_models():
    """List available models (OpenAI-compatible)"""
    return {
        "object": "list",
        "data": [
            {
                "id": "deepseek-coder",
                "object": "model",
                "created": int(datetime.now().timestamp()),
                "owned_by": "deepseek"
            },
            {
                "id": "deepseek-coder-claude-enhanced",
                "object": "model",
                "created": int(datetime.now().timestamp()),
                "owned_by": "deepseek-claude-proxy"
            }
        ]
    }

@app.post("/v1/chat/completions")
async def chat_completions(request: Request):
    """Main chat completions endpoint (OpenAI-compatible)"""

    if not DEEPSEEK_API_KEY:
        raise HTTPException(status_code=401, detail="DEEPSEEK_API_KEY not configured")

    try:
        request_data = await request.json()
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Invalid JSON: {e}")

    # Check if streaming is requested
    stream = request_data.get("stream", False)

    # Check if Claude Code enhanced model is requested
    model = request_data.get("model", "deepseek-coder")
    use_claude_enhanced = model == "deepseek-coder-claude-enhanced"

    try:
        if stream and not use_claude_enhanced:
            # Streaming response
            return StreamingResponse(
                proxy._stream_response(
                    f"{DEEPSEEK_BASE_URL}/chat/completions",
                    {
                        "model": model,
                        "messages": request_data.get("messages", []),
                        "temperature": request_data.get("temperature", 0.7),
                        "max_tokens": request_data.get("max_tokens", 4000),
                        "stream": True
                    },
                    {
                        "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
                        "Content-Type": "application/json"
                    }
                ),
                media_type="text/plain",
                headers={"Cache-Control": "no-cache"}
            )
        elif use_claude_enhanced:
            # Use Claude Code CLI integration
            response = await proxy.claude_code_integration(request_data)
            return response
        else:
            # Regular proxy
            response = await proxy.chat_completion(request_data, stream=False)
            return response

    except Exception as e:
        logger.error(f"Error in chat completions: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/v1/completions")
async def completions(request: Request):
    """Legacy completions endpoint"""
    request_data = await request.json()

    # Convert to chat format
    prompt = request_data.get("prompt", "")
    chat_request = {
        "model": request_data.get("model", "deepseek-coder"),
        "messages": [{"role": "user", "content": prompt}],
        "temperature": request_data.get("temperature", 0.7),
        "max_tokens": request_data.get("max_tokens", 4000)
    }

    response = await proxy.chat_completion(chat_request)

    # Convert back to completions format
    return {
        "id": response["id"],
        "object": "text_completion",
        "created": response["created"],
        "model": response["model"],
        "choices": [
            {
                "text": response["choices"][0]["message"]["content"],
                "index": 0,
                "finish_reason": response["choices"][0]["finish_reason"]
            }
        ],
        "usage": response["usage"]
    }

if __name__ == "__main__":
    print(f"🚀 Starting Claude Code <-> DeepSeek Proxy")
    print(f"📡 Server: http://{PROXY_HOST}:{PROXY_PORT}")
    print(f"🔑 API Key: {'✅ Configured' if DEEPSEEK_API_KEY else '❌ Missing'}")
    print(f"🛠️  Claude CLI: {'✅ Found' if os.path.exists(CLAUDE_CODE_CLI_PATH) else '❌ Missing'}")
    print()
    print("📋 Available endpoints:")
    print(f"  • Chat Completions: http://{PROXY_HOST}:{PROXY_PORT}/v1/chat/completions")
    print(f"  • Models: http://{PROXY_HOST}:{PROXY_PORT}/v1/models")
    print(f"  • Health: http://{PROXY_HOST}:{PROXY_PORT}/health")
    print()
    print("🎯 Models available:")
    print("  • deepseek-coder (standard proxy)")
    print("  • deepseek-coder-claude-enhanced (with CLI integration)")
    print()

    uvicorn.run(
        app,
        host=PROXY_HOST,
        port=PROXY_PORT,
        log_level="info"
    )