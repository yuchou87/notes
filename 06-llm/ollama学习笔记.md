# ollama学习笔记

## ollama

### 安装

```bash
curl -fsSL https://ollama.com/install.sh | sh

# only for docker
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
    | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
    | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
    | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
```

### 修改端口

```bash
sudo vim /etc/systemd/system/ollama.service
[Unit]
Description=Ollama Service
After=network-online.target

[Service]
ExecStart=/usr/local/bin/ollama serve
User=ollama
Group=ollama
Restart=always
RestartSec=3
Environment="PATH=/home/yuchou/.sdkman/candidates/maven/current/bin:/home/yuchou/.sdkman/candidates/kotlin/current/bin:/home/yuchou/.sdkman/candidates/java/current/bin:/home/yuchou/.sdkman/candidates/gradle/current/bin:/home/yuchou/.local/bin:/home/yuchou/zig:/home/yuchou/.nvm/versions/node/v22.14.0/bin:/home/yuchou/.bun/bin:/home/yuchou/.cargo/bin:/home/yuchou/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/games:/usr/local/games:/snap/bin"
Environment="OLLAMA_HOST=0.0.0.0:11434"

[Install]
WantedBy=default.target

sudo systemctl daemon-reload
sudo systemctl restart ollama

sudo ufw allow 8080
sudo ufw allow 80
```

### 模型下载

```bash
ollama pull deepseek-r1
ollama pull phi4
ollama pull llama3.2

# 嵌入模型
ollama pull nomic-embed-text
```

### 测试

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "llama3.2",
  "prompt":"Why is the sky blue?"
}'

curl http://10.0.0.5:11434/api/chat -d '{
  "model": "llama3.2",
  "messages": [
    { "role": "user", "content": "why is the sky blue?" }
  ]
}'
```

## open-webui

### docker-compose.yaml

```yaml
services:
  open-webui:
    image: ghcr.nju.edu.cn/open-webui/open-webui:ollama
    container_name: open-webui
    restart: unless-stopped
    environment:
      - 'OLLAMA_BASE_URL=http://10.0.0.5:11434'
      - 'WEBUI_SECRET_KEY='
    ports:
      - '8080:8080'
    volumes:
      - ./ollama-data:/root/.ollama
      - ./data:/app/backend/data
```

### 启动

```bash
docker pull ghcr.nju.edu.cn/open-webui/open-webui:ollama
docker compose up -d
```
