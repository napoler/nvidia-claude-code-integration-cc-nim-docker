#!/bin/bash

# 测试 NVIDIA NIM API 集成
# 用于验证配置是否正确

echo "============================================"
echo "  NVIDIA NIM API 连接测试"
echo "============================================"
echo ""

# 检查环境变量
if [ -z "$NVIDIA_NIM_API_KEY" ]; then
    echo "[错误] NVIDIA_NIM_API_KEY 未设置"
    echo ""
    echo "请先设置环境变量:"
    echo "  export NVIDIA_NIM_API_KEY='nvapi-your-key-here'"
    echo ""
    exit 1
fi

echo "[1/4] 测试 NVIDIA NIM API 直连..."
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "https://integrate.api.nvidia.com/v1/chat/completions" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $NVIDIA_NIM_API_KEY" \
    -d '{
        "model": "moonshotai/kimi-k2.5",
        "messages": [{"role": "user", "content": "Hi, reply with just OK"}],
        "max_tokens": 10
    }')

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✓ NVIDIA NIM API 连接成功"
else
    echo "  ✗ API 请求失败 (HTTP $HTTP_CODE)"
    echo "  响应: $BODY"
    exit 1
fi

echo ""
echo "[2/4] 检查 cc-nim 代理服务器..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8082/health | grep -q "200"; then
    echo "  ✓ cc-nim 代理服务器运行正常"
else
    echo "  ✗ cc-nim 代理服务器未运行"
    echo ""
    echo "请先启动代理服务器:"
    echo "  cd cc-nim && uv run uvicorn server:app --host 0.0.0.0 --port 8082"
    exit 1
fi

echo ""
echo "[3/4] 测试 cc-nim 代理 (Anthropic 格式)..."
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "http://localhost:8082/v1/messages" \
    -H "Content-Type: application/json" \
    -H "x-api-key: ccnim" \
    -H "anthropic-version: 2023-06-01" \
    -d '{
        "model": "moonshotai/kimi-k2.5",
        "max_tokens": 100,
        "messages": [{"role": "user", "content": "Hi, reply with just OK"}]
    }')

HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]; then
    echo "  ✓ cc-nim 代理转换成功"
else
    echo "  ✗ 代理请求失败 (HTTP $HTTP_CODE)"
    echo "  响应: $BODY"
    exit 1
fi

echo ""
echo "[4/4] 测试 Claude Code 配置..."
if [ "$ANTHROPIC_BASE_URL" = "http://localhost:8082" ]; then
    echo "  ✓ Claude Code 环境变量已正确配置"
else
    echo "  ! Claude Code 环境变量可能未设置"
    echo "  当前 ANTHROPIC_BASE_URL: ${ANTHROPIC_BASE_URL:-未设置}"
fi

echo ""
echo "============================================"
echo "  所有测试通过!"
echo "============================================"
echo ""
echo "现在可以启动 Claude Code:"
echo "  source start-env.sh && claude"
echo ""
