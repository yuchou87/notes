# OpenClaw学习笔记

## 架构

[参考文档](https://docs.openclaw.ai/zh-CN/concepts/architecture)

## 安装

```bash
# 一键安装
curl -fsSL https://openclaw.ai/install.sh | bash

# 手动全局安装
npm install -g openclaw@latest
openclaw onboard --install-daemon

# open the browser UI
openclaw dashboard
```

## 目录及文件说明

### 目录结构及配置文件

- 配置：~/.openclaw/openclaw.json
- 凭证：~/.openclaw/credentials/
- 工作区：~/.openclaw/workspace

### 引导文件

1. AGENTS.md — 操作指令 + “记忆”
2. SOUL.md — 人设、边界、语气
3. TOOLS.md — 用户维护的工具说明（例如 imsg、sag、约定）
4. BOOTSTRAP.md — 一次性首次运行仪式（完成后删除）
5. IDENTITY.md — 智能体名称/风格/表情
6. USER.md — 用户档案 + 偏好称呼

### skills

1. 内置（随安装包提供）
2. 托管/本地：~/.openclaw/skills
3. 工作区：<workspace>/skills

## 插件安装

### 飞书插件

#### 安装

```bash
rm -rf ~/.openclaw/extensions/feishu/
openclaw plugins list
npm install -g @larksuiteoapi/node-sdk
openclaw plugins info feishu
openclaw plugins enable feishu
```

#### lark权限配置

```json
{
  "scopes": {
    "tenant": [
      "aily:file:read",
      "aily:file:write",
      "application:application.app_message_stats.overview:readonly",
      "application:application:self_manage",
      "application:bot.menu:write",
      "calendar:calendar",
      "calendar:calendar:readonly",
      "calendar:timeoff",
      "cardkit:card:write",
      "contact:contact.base:readonly",
      "contact:user.base:readonly",
      "contact:user.email:readonly",
      "contact:user.employee_id:readonly",
      "corehr:file:download",
      "docs:document.content:read",
      "event:ip_list",
      "im:chat",
      "im:chat.access_event.bot_p2p_chat:read",
      "im:chat.members:bot_access",
      "im:message",
      "im:message.group_at_msg:readonly",
      "im:message.group_msg",
      "im:message.p2p_msg:readonly",
      "im:message:readonly",
      "im:message:send_as_bot",
      "im:resource",
      "mail:user_mailbox",
      "mail:user_mailbox:readonly",
      "sheets:spreadsheet",
      "wiki:wiki:readonly"
    ],
    "user": [
      "aily:file:read",
      "aily:file:write",
      "calendar:calendar",
      "calendar:calendar:readonly",
      "contact:contact.base:readonly",
      "contact:user.base:readonly",
      "contact:user.email:readonly",
      "im:chat.access_event.bot_p2p_chat:read"
    ]
  }
}
```

#### 配置

[配置参考](https://docs.openclaw.ai/zh-CN/channels/feishu)

```bash
openclaw channels add

# 授权
openclaw pairing approve feishu xxx
```

## 常用接口

### OpenAI接口使用

[参考文档](https://docs.openclaw.ai/gateway/openai-http-api)

> 需要配置文件启用, `gateway.http.endpoints.chatCompletions.enabled` 设置为 `true`

```json
  "gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "loopback",
    "http": {
      "endpoints": {
        "chatCompletions": {
          "enabled": true
        }
      }
    }
  },
```

#### 非流式接口

```bash
curl -sS http://127.0.0.1:18789/v1/chat/completions \
  -H 'Authorization: Bearer ${OPENCLAW_GATEWAY_TOKEN}' \
  -H 'Content-Type: application/json' \
  -H 'x-openclaw-agent-id: main' \
  -d '{
    "model": "openclaw",
    "messages": [{"role":"user","content":"hi"}]
  }'
```

#### 流式接口

```bash
curl -N http://127.0.0.1:18789/v1/chat/completions \
  -H 'Authorization: Bearer ${OPENCLAW_GATEWAY_TOKEN}' \
  -H 'Content-Type: application/json' \
  -H 'x-openclaw-agent-id: main' \
  -d '{
    "model": "openclaw",
    "stream": true,
    "messages": [{"role":"user","content":"hi"}]
  }'
```

### invoke接口使用

[参考文档](https://docs.openclaw.ai/gateway/tools-invoke-http-api)

#### sessions工具调用示例

[参考文档](https://docs.openclaw.ai/zh-CN/concepts/session-tool#sessions_list)

```bash
curl -sS http://127.0.0.1:18789/tools/invoke \
  -H 'Authorization: Bearer ${OPENCLAW_GATEWAY_TOKEN}' \
  -H 'Content-Type: application/json' \
  -d '{
    "tool": "sessions_list",
    "action": "json",
    "args": {}
  }'
```

### webhook接口使用

[参考文档](https://docs.openclaw.ai/gateway/webhooks)

#### 配置

```json
"hooks": {
    "enabled": true,
    "token": "webhook_token_123",
    "path": "/hooks"
  }
```

#### 测试

```bash
curl -X POST http://127.0.0.1:18789/hooks/wake \
  -H 'Authorization: Bearer ${WEBHOOK_TOKEN}' \
  -H 'Content-Type: application/json' \
  -d '{"text":"New email received","mode":"now"}'
```

## 定时任务

```bash
openclaw cron add \
  --name "Reminder" \
  --at "2026-02-24T16:00:00Z" \
  --session main \
  --system-event "Reminder: check the cron docs draft" \
  --wake now \
  --delete-after-run
```

## Tools

[工具列表](https://docs.openclaw.ai/nodes/talk)

## Remote

[远程访问](https://docs.openclaw.ai/zh-CN/gateway/remote)
[远程Gateway](https://docs.openclaw.ai/zh-CN/gateway/remote-gateway-readme)

```bash
# 生成SSH密钥对
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa_remote

# 将公钥添加到远程服务器的 authorized_keys
ssh-copy-id -i ~/.ssh/id_rsa_remote.pub user@remote-gateway-host

# 配置SSH客户端，设置隧道转发
cat > ~/.ssh/config << EOF
Host macmini
    HostName 10.0.0.210
    User yuchou
    IdentityFile ~/.ssh/id_rsa_remote
    ServerAliveInterval 60

Host remote-gateway
    HostName 10.0.0.210
    User yuchou
    IdentityFile ~/.ssh/id_rsa_remote
    ServerAliveInterval 60
    LocalForward 18789 127.0.0.1:18789
EOF

# 使用 autossh 保持隧道稳定
sudo tee /etc/systemd/system/ssh-tunnel.service > /dev/null << 'EOF'
[Unit]
Description=Persistent SSH Tunnel
After=network-online.target
Wants=network-online.target

[Service]
User=yuchou
Environment="AUTOSSH_GATETIME=0"
ExecStart=/usr/bin/autossh -M 0 -N -T \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -F /home/yuchou/.ssh/config \
  remote-gateway
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 启动服务
sudo systemctl daemon-reload
sudo systemctl enable ssh-tunnel
sudo systemctl start ssh-tunnel
sudo systemctl status ssh-tunnel

# 查看日志
journalctl -u ssh-tunnel -f
```

## Nodes

[Nodes](https://docs.openclaw.ai/zh-CN/nodes)

### linux节点

```bash
# 终端 A（保持运行）：转发本地 18790 -> Gateway 网关 127.0.0.1:18789
ssh -N -L 18790:127.0.0.1:18789 user@gateway-host

# 终端 B：导出 Gateway 网关令牌并通过隧道连接
export OPENCLAW_GATEWAY_TOKEN="<gateway-token>"
openclaw node run --host 127.0.0.1 --port 18790 --display-name "Build Node"

# 或者直接安装节点
openclaw node install --host 127.0.0.1 --port 18789 --display-name "Ubuntu Node"
openclaw node restart

# 查看节点状态
openclaw nodes status
```

#### 脚本操作

```bash
sudo tee /home/yuchou/.config/systemd/user/openclaw-node.service > /dev/null << 'EOF'
[Unit]
Description=OpenClaw Node Host (v2026.2.26)
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=/home/yuchou/.nvm/versions/node/v22.22.0/bin/node /home/yuchou/.nvm/versions/node/v22.22.0/lib/node_modules/openclaw/dist/index.js node run --host 127.0.0.1 --port 18789 --display-name "Ubuntu Node"
Restart=always
RestartSec=5
KillMode=process
Environment=HOME=/home/yuchou
Environment=TMPDIR=/tmp
Environment=PATH=/home/yuchou/.local/share/pnpm:/home/yuchou/.bun/bin:/home/yuchou/.nvm/current/bin:/home/yuchou/.local/bin:/home/yuchou/.npm-global/bin:/home/yuchou/bin:/home/yuchou/.volta/bin:/home/yuchou/.asdf/shims:/home/yuchou/.fnm/current/bin:/usr/local/bin:/usr/bin:/bin
Environment=OPENCLAW_LAUNCHD_LABEL=ai.openclaw.node
Environment=OPENCLAW_SYSTEMD_UNIT=openclaw-node
Environment="OPENCLAW_WINDOWS_TASK_NAME=OpenClaw Node"
Environment=OPENCLAW_TASK_SCRIPT_NAME=node.cmd
Environment=OPENCLAW_LOG_PREFIX=node
Environment=OPENCLAW_SERVICE_MARKER=openclaw
Environment=OPENCLAW_SERVICE_KIND=node
Environment=OPENCLAW_SERVICE_VERSION=2026.2.26
Environment=OPENCLAW_GATEWAY_TOKEN=$OPENCLAW_GATEWAY_TOKEN

[Install]
WantedBy=default.target
EOF

systemctl --user start openclaw-node.service
systemctl --user enable openclaw-node.service
systemctl --user status openclaw-node.service
```

#### MacOS节点

- 安装OpenClaw客户单在MacOS上
- Gateway上批准设备连接请求

```bash
# Gateway 查看设备
openclaw devices list

# 授权请求
openclaw devices approve <requestId>
```

### 节点测试

```bash
openclaw nodes run --node <idOrNameOrIp> -- echo "Hello from mac node"
openclaw nodes notify --node <idOrNameOrIp> --title "Ping" --body "Gateway ready"
```

### 授权命令

#### 允许节点执行特定命令

- 批准存储在节点主机的 ~/.openclaw/exec-approvals.json 中

```bash
openclaw approvals allowlist add --node <id|name|ip> "/usr/bin/uname"
openclaw approvals allowlist add --node <id|name|ip> "/usr/bin/sw_vers"
```

#### 默认授权

[参考文档](https://docs.openclaw.ai/tools/exec-approvals)

```bash
sudo tee ~/.openclaw/exec-approvals.json > /dev/null << 'EOF'
{
  "version": 1,
  "socket": {
    "path": "/home/yuchou/.openclaw/exec-approvals.sock",
    "token": "9bV8i5KlSYUt9MieiXKFhx_qSSTb1JX5"
  },
  "defaults": {},
  "agents": {
    "main": {
      "allowlist": [
        {
          "id": "6246b404-0bff-42db-a12a-6ffc7df31926",
          "pattern": "/usr/bin/echo",
          "lastUsedAt": 1772264866496,
          "lastUsedCommand": "echo Hello",
          "lastResolvedPath": "/usr/bin/echo"
        }
      ]
    },
    "*": {
      "allowlist": [
        {
          "pattern": "/usr/bin/uname",
          "lastUsedAt": 1772267327823,
          "id": "ca7a4ffd-8a89-49e1-b1b8-a8cef3439231"
        }
      ]
    }
  }
}
EOF
```

## Gateway控制台

[命令列表](https://docs.openclaw.ai/zh-CN/tools/slash-commands)

```bash
openclaw tui
```

## 问题排查

[参考文档](https://docs.openclaw.ai/gateway/configuration-reference#multi-account-all-channels)

```bash
# check for config issues
openclaw doctor

# 查看网关运行状态
openclaw gateway status
openclaw status --all

# 重启网关以应用新配置
openclaw gateway restart

# 查看实时日志
openclaw logs --follow

# 查看所有渠道状态
openclaw channels status --probe

# 更新OpenClaw
openclaw update

# 卸载OpenClaw
openclaw uninstall
```
