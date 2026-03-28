#!/bin/bash

# NVIDIA Build + Claude Code 集成安装脚本
# 用于自动完成 cc-nim 的安装和配置

set -e

echo "============================================"
echo "  NVIDIA Build + Claude Code 安装向导"
echo "============================================"
echo ""

# 检查系统环境
check_system() {
    echo "[1/6] 检查系统环境..."

    # 检查 Node.js
    if ! command -v node &> /dev/null; then
        echo "错误: 未安装 Node.js"
        echo "请先安装 Node.js 18+: https://nodejs.org/"
        exit 1
    fi

    NODE_VERSION=$(node -v | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$NODE_VERSION" -lt 18 ]; then
        echo "错误: Node.js 版本过低 (需要 18+, 当前: $(node -v))"
        exit 1
    fi
    echo "  ✓ Node.js $(node -v)"

    # 检查 Python
    if ! command -v python3 &> /dev/null; then
        echo "错误: 未安装 Python 3"
        echo "请先安装 Python 3.8+: https://www.python.org/"
        exit 1
    fi
    echo "  ✓ Python $(python3 --version)"

    # 检查 uv
    if ! command -v uv &> /dev/null; then
        echo "  安装 uv (Python 包管理器)..."
        curl -LsSf https://astral.sh/uv/install.sh | sh
        source ~/.bashrc 2>/dev/null || true
        export PATH="$HOME/.local/bin:$PATH"
    fi
    echo "  ✓ uv 已安装"
    echo ""
}

# 检查 Claude Code
check_claude_code() {
    echo "[2/6] 检查 Claude Code..."

    if ! command -v claude &> /dev/null; then
        echo "  安装 Claude Code CLI..."
        npm install -g @anthropic-ai/claude-code
    fi
    echo "  ✓ Claude Code $(claude --version 2>/dev/null || echo '已安装')"
    echo ""
}

# 配置 NVIDIA API Key
configure_api_key() {
    echo "[3/6] 配置 NVIDIA API Key..."

    if [ -f ".env" ] && grep -q "NVIDIA_NIM_API_KEY=nvapi-" .env 2>/dev/null; then
        echo "  ✓ 已检测到已配置的 API Key"
    else
        echo ""
        echo "请从以下网址获取 NVIDIA API Key:"
        echo "  https://build.nvidia.com/settings/api-keys"
        echo ""
        read -p "请输入你的 NVIDIA API Key (nvapi-...): " API_KEY

        if [ -z "$API_KEY" ]; then
            echo "错误: API Key 不能为空"
            exit 1
        fi

        echo "NVIDIA_NIM_API_KEY=$API_KEY" >> .env
        echo "MODEL=moonshotai/kimi-k2-thinking" >> .env
        echo "  ✓ API Key 已配置"
    fi
    echo ""
}

# 选择模型
select_model() {
    echo "[4/6] 选择默认模型..."

    echo ""
    echo "可用的热门模型:"
    echo "  1) moonshotai/kimi-k2.5        - 通用对话/编程 (推荐)"
    echo "  2) moonshotai/kimi-k2-thinking - 推理/思考"
    echo "  3) minimaxai/minimax-m2.1      - 编程辅助"
    echo "  4) mistralai/devstral-2-123b  - 专业编程"
    echo "  5) stepfun-ai/step-3.5-flash   - 快速响应"
    echo "  6) z-ai/glm4.7                - 中文支持"
    echo ""
    read -p "请选择模型 [1-6, 默认 1]: " MODEL_CHOICE

    case ${MODEL_CHOICE:-1} in
        1) MODEL="moonshotai/kimi-k2.5" ;;
        2) MODEL="moonshotai/kimi-k2-thinking" ;;
        3) MODEL="minimaxai/minimax-m2.1" ;;
        4) MODEL="mistralai/devstral-2-123b-instruct-2512" ;;
        5) MODEL="stepfun-ai/step-3.5-flash" ;;
        6) MODEL="z-ai/glm4.7" ;;
        *) MODEL="moonshotai/kimi-k2.5" ;;
    esac

    # 更新 .env
    sed -i "s/^MODEL=.*/MODEL=$MODEL/" .env 2>/dev/null || echo "MODEL=$MODEL" >> .env
    echo "  ✓ 默认模型: $MODEL"
    echo ""
}

# 克隆 cc-nim
setup_proxy() {
    echo "[5/6] 设置 cc-nim 代理服务器..."

    if [ ! -d "cc-nim" ]; then
        git clone https://github.com/Alishahryar1/cc-nim.git cc-nim
    fi

    cd cc-nim

    # 确保 .env 存在
    if [ ! -f ".env" ]; then
        cp .env.example .env
    fi

    # 安装依赖
    uv sync

    echo "  ✓ cc-nim 代理服务器已配置"
    cd ..
    echo ""
}

# 完成提示
finish() {
    echo "[6/6] 安装完成!"
    echo ""
    echo "============================================"
    echo "  启动方式"
    echo "============================================"
    echo ""
    echo "在终端 1 启动代理服务器:"
    echo "  cd nvidia-claude-code-integration/cc-nim"
    echo "  uv run uvicorn server:app --host 0.0.0.0 --port 8082"
    echo ""
    echo "在终端 2 启动 Claude Code:"
    echo "  cd nvidia-claude-code-integration"
    echo "  source start-env.sh && claude"
    echo ""
    echo "或者使用一键启动:"
    echo "  ./start.sh"
    echo ""
    echo "============================================"
}

# 主流程
main() {
    cd "$(dirname "$0")"

    check_system
    check_claude_code
    configure_api_key
    select_model
    setup_proxy
    finish
}

main "$@"
