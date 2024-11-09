# Caddy

## 快速入门

### 安装

```bash
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt update -y
sudo apt install -y caddy
```

### 服务配置文件说明

- caddy.service if you configure Caddy with a Caddyfile. If you prefer to use a different config adapter or a JSON config file, you may override the ExecStart and ExecReload commands.
- caddy-api.service if you configure Caddy solely through its API. This service uses the --resume option which will start Caddy using the autosave.json which is persisted by default.
- /etc/caddy/Caddyfile(配置文件)
- /usr/share/caddy(静态文件目录)
- [json格式配置文件]<https://caddyserver.com/docs/json/>
- [caddyfile格式配置文件]<https://caddyserver.com/docs/caddyfile>

```bash
sudo systemctl disable --now caddy
sudo systemctl enable --now caddy-api
```

### 启动服务

```bash
caddy run
caddy start
caddy stop
caddy reload
```

#### 文件服务

```bash
caddy file-server

caddy file-server --listen :2015

# 文件浏览
caddy file-server --browse

# 制定文件目录
caddy file-server --root ~/mysite
```

#### 代理配置

```bash
caddy reverse-proxy --from :2080 --to :9000

caddy reverse-proxy --to :9000

caddy reverse-proxy --from example.com --to :9000
caddy reverse-proxy --from example.com:8443 --to :9000
```

### 排错

```bash
# 检查服务状态
systemctl status caddy
# 查看服务日志
journalctl --no-pager -u caddy

# 检查目录用户权限
ls -la /var/www/html
# 检查目录读写权限
ls -la /var/lib/caddy
```

### 配置管理

#### 查看配置

```bash
curl localhost:2019/config/
```

#### 加载配置

```bash
tee -a caddy.json << EOF
{
 "apps": {
  "http": {
   "servers": {
    "example": {
     "listen": [":2015"],
     "routes": [
      {
       "handle": [{
        "handler": "static_response",
        "body": "Hello, world!"
       }]
      }
     ]
    }
   }
  }
 }
}
EOF

curl localhost:2019/load \
 -H "Content-Type: application/json" \
 -d @caddy.json
```

#### 停止服务

```bash
curl -X POST "http://localhost:2019/stop"
```
