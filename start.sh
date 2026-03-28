#!/bin/bash

# NVIDIA Build + Claude Code 一键启动脚本
# 自动启动代理服务器和 Claude Code

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "============================================"
echo "  NVIDIA Build + Claude Code 启动器"
echo "============================================"
echo ""

# 检查 NVIDIA API Key
if [ -z "$NVIDIA_NIM_API_KEY" ]; then
    echo "[提示] NVIDIA_NIM_API_KEY 环境变量未设置"
    echo ""

    # 检查 .env 文件
    if [ -f "cc-nim/.env" ]; then
        echo "[提示] 从 cc-nim/.env 加载配置..."
        export $(grep -v '^#' cc-nim/.env | xargs)
    fi
fi

# 再次检查
if [ -z "$NVIDIA_NIM_API_KEY" ]; then
    echo "[错误] 请先设置 NVIDIA API Key"
    echo ""
    echo "方式 1: 运行安装向导"
    echo "  ./setup.sh"
    echo ""
    echo "方式 2: 手动设置"
    echo "  export NVIDIA_NIM_API_KEY='nvapi-your-key-here'"
    echo "  然后重新运行此脚本"
    echo ""
    exit 1
fi

echo "配置信息:"
echo "  模型: ${MODEL:-moonshotai/kimi-k2-thinking}"
echo "  API Key: ${NVIDIA_NIM_API_KEY:0:20}..."
echo ""

# 检查 Claude Code 是否安装
if ! command -v claude &> /dev/null; then
    echo "[安装] Claude Code CLI 未安装，正在安装..."
    npm install -g @anthropic-ai/claude-code
fi

# 启动代理服务器
echo "[启动] 正在启动 cc-nim 代理服务器..."
cd "$SCRIPT_DIR/cc-nim"

# 在后台启动服务器
uv run uvicorn server:app --host 0.0.0.0 --port 8082 &
SERVER_PID=$!

echo "  代理服务器 PID: $SERVER_PID"
echo "  等待服务就绪..."

# 等待服务器启动
for i in {1..10}; do
    if curl -s -o /dev/null http://localhost:8082/health 2>/dev/null; then
        break
    fi
    sleep 1
done

# 验证服务器状态
if curl -s -o /dev/null http://localhost:8082/health 2>/dev/null; then
    echo "  ✓ 代理服务器已就绪"
else
    echo "  ✗ 代理服务器启动失败"
    kill $SERVER_PID 2>/dev/null || true
    exit 1
fi

cd "$SCRIPT_DIR"

echo ""
echo "============================================"
echo "  准备启动 Claude Code..."
echo "============================================"
echo ""
echo "按 Ctrl+C 停止所有服务"
echo ""

# 捕获退出信号
trap "echo ''; echo '[停止] 关闭代理服务器...'; kill $SERVER_PID 2>/dev/null || true; exit 0" SIGINT SIGTERM

# 设置环境变量并启动 Claude Code
export ANTHROPIC_AUTH_TOKEN=ccnim
export ANTHROPIC_BASE_URL=http://localhost:8082

claude

# 清理
kill $SERVER_PID 2>/dev/null || true
