---
AIGC:
    ContentProducer: Minimax Agent AI
    ContentPropagator: Minimax Agent AI
    Label: AIGC
    ProduceID: "00000000000000000000000000000000"
    PropagateID: "00000000000000000000000000000000"
    ReservedCode1: 30460221009a8cf8b141828dac4f2f7b6aceb0676040882e010618764b866166a857fbf14e022100bb9cad9f84e71b78342bec60f44f7c7ee288f8bb86c1a8756c05b0830e3df3ee
    ReservedCode2: 304502201fb74b5429919b983804e3de1dc9c7c528c6e260484738777670b165ad17d989022100a0f60a0ca37dbb90b930375c3b98bcd5a2e3709b03fc60c30a79c92541610fa8
---

# NVIDIA Build + Claude Code 集成指南

本指南帮助你将 NVIDIA Build (build.nvidia.com) 的免费 NIM API 接入 Claude Code，实现免费使用 Claude Code CLI。

## 工作原理

```
Claude Code CLI
      ↓
ANTHROPIC_API 请求
      ↓
cc-nim 代理服务器 (localhost:8082)
      ↓
NVIDIA NIM API (https://integrate.api.nvidia.com/v1)
      ↓
返回 Anthropic 格式响应
      ↓
Claude Code CLI
```

## 前置条件

1. **NVIDIA API Key** - 从 [build.nvidia.com/settings/api-keys](https://build.nvidia.com/settings/api-keys) 免费获取
2. **Node.js 18+** - 安装 Claude Code CLI
3. **Python 3.8+** - 运行代理服务器
4. **uv** - 快速 Python 包管理器

## 快速开始

### 步骤 1: 获取 NVIDIA API Key

1. 访问 [build.nvidia.com/settings/api-keys](https://build.nvidia.com/settings/api-keys)
2. 点击 "Generate Key" 创建新的 API Key
3. 复制生成的 Key（格式: `nvapi-xxxxxxxx`）

### 步骤 2: 克隆并配置 cc-nim

```bash
# 克隆项目
git clone https://github.com/Alishahryar1/cc-nim.git
cd cc-nim

# 复制环境配置文件
cp .env.example .env

# 编辑 .env 文件，填入你的 NVIDIA API Key
nano .env
```

在 `.env` 文件中配置:

```env
NVIDIA_NIM_API_KEY=nvapi-your-key-here
MODEL=moonshotai/kimi-k2-thinking
```

### 步骤 3: 安装 Claude Code

```bash
# 全局安装 Claude Code
npm install -g @anthropic-ai/claude-code

# 验证安装
claude --version
```

### 步骤 4: 启动代理服务器

```bash
# 安装依赖并启动服务器
uv run uvicorn server:app --host 0.0.0.0 --port 8082
```

### 步骤 5: 运行 Claude Code

在新终端窗口中:

```bash
ANTHROPIC_AUTH_TOKEN=ccnim ANTHROPIC_BASE_URL=http://localhost:8082 claude
```

## 可用模型列表

NVIDIA Build 提供多个免费模型，以下是热门选择:

| 模型 | 用途 | 推荐场景 |
|------|------|----------|
| `moonshotai/kimi-k2.5` | 通用对话/编程 | 日常开发 |
| `moonshotai/kimi-k2-thinking` | 推理/思考 | 复杂任务 |
| `minimaxai/minimax-m2.1` | 编程辅助 | 代码生成 |
| `mistralai/devstral-2-123b` | 代码开发 | 专业编程 |
| `stepfun-ai/step-3.5-flash` | 快速响应 | 轻量任务 |
| `z-ai/glm4.7` | 通用对话 | 中文支持 |

浏览更多模型: [build.nvidia.com/explore/discover](https://build.nvidia.com/explore/discover)

## 一键启动脚本

创建 `start.sh`:

```bash
#!/bin/bash

echo "=========================================="
echo "  NVIDIA Build + Claude Code 集成启动"
echo "=========================================="

# 检查 NVIDIA API Key
if [ -z "$NVIDIA_NIM_API_KEY" ]; then
    echo "请设置 NVIDIA_NIM_API_KEY 环境变量"
    echo "export NVIDIA_NIM_API_KEY='nvapi-your-key-here'"
    exit 1
fi

# 启动代理服务器
echo "正在启动 cc-nim 代理服务器..."
cd "$(dirname "$0")"
uv run uvicorn server:app --host 0.0.0.0 --port 8082 &
SERVER_PID=$!

echo "代理服务器已启动 (PID: $SERVER_PID)"
echo "等待服务就绪..."
sleep 3

# 运行 Claude Code
echo "正在启动 Claude Code..."
export ANTHROPIC_AUTH_TOKEN=ccnim
export ANTHROPIC_BASE_URL=http://localhost:8082

claude

# 清理
kill $SERVER_PID 2>/dev/null
```

赋予执行权限并运行:

```bash
chmod +x start.sh
NVIDIA_NIM_API_KEY=nvapi-your-key-here ./start.sh
```

## 配置选项

| 环境变量 | 说明 | 默认值 |
|----------|------|--------|
| `NVIDIA_NIM_API_KEY` | NVIDIA API 密钥 | **必填** |
| `MODEL` | 使用的模型 | `moonshotai/kimi-k2-thinking` |
| `NVIDIA_NIM_BASE_URL` | NIM API 端点 | `https://integrate.api.nvidia.com/v1` |
| `NVIDIA_NIM_TEMPERATURE` | 模型温度 | `1.0` |
| `NVIDIA_NIM_MAX_TOKENS` | 最大生成令牌 | `81920` |
| `NVIDIA_NIM_RATE_LIMIT` | 每分钟请求数 | `40` |

## 速率限制

- NVIDIA NIM 免费版: **40 请求/分钟**
- 无每日总量限制
- 支持的模型均可免费使用

## 常见问题

### Q: 提示 "API request failed" 错误?

检查:
1. NVIDIA API Key 是否正确配置
2. 网络是否能访问 `integrate.api.nvidia.com`
3. 代理服务器是否正常运行在端口 8082

### Q: 如何更换模型?

修改 `.env` 文件中的 `MODEL` 值，然后重启代理服务器。

### Q: Claude Code 跳过地区校验?

如果在中国地区使用，编辑 `~/.claude/settings.json`:

```json
{
  "hasCompletedOnboarding": true
}
```

### Q: 如何验证集成是否工作?

启动代理后，测试 API:

```bash
curl -X POST http://localhost:8082/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: ccnim" \
  -d '{"model":"moonshotai/kimi-k2-thinking","max_tokens":100,"messages":[{"role":"user","content":"Hello"}]}'
```

## 高级: Telegram 远程控制

cc-nim 支持通过 Telegram 远程控制 Claude Code:

1. 联系 [@BotFather](https://t.me/BotFather) 获取 Bot Token
2. 在 `.env` 中配置:

```env
TELEGRAM_BOT_TOKEN=your-bot-token
ALLOWED_TELEGRAM_USER_ID=your-user-id
```

3. 重启服务器后，通过 Telegram 与 Bot 对话即可

## 参考链接

- NVIDIA Build: [build.nvidia.com](https://build.nvidia.com)
- cc-nim 项目: [github.com/Alishahryar1/cc-nim](https://github.com/Alishahryar1/cc-nim)
- Claude Code: [docs.anthropic.com/claude-code](https://docs.anthropic.com/claude-code)
- NVIDIA API 文档: [docs.api.nvidia.com](https://docs.api.nvidia.com)
