#!/bin/bash

# 设置 Claude Code 使用 NVIDIA NIM 代理的环境变量
# 使用方式: source start-env.sh

export ANTHROPIC_AUTH_TOKEN=ccnim
export ANTHROPIC_BASE_URL=http://localhost:8082

echo "=========================================="
echo "  Claude Code 环境变量已配置"
echo "=========================================="
echo ""
echo "已设置:"
echo "  ANTHROPIC_AUTH_TOKEN=ccnim"
echo "  ANTHROPIC_BASE_URL=http://localhost:8082"
echo ""
echo "现在可以运行: claude"
echo ""
echo "注意: 需要先启动 cc-nim 代理服务器"
echo "  uv run uvicorn server:app --host 0.0.0.0 --port 8082"
