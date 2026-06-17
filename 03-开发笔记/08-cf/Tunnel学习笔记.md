# Tunnel 学习笔记

## 安装

1. 在 VPC 中部署 Cloudflare Tunnel 客户端（cloudflared）

安装方式（以 Linux 为例）：

```bash
curl -L https://developers.cloudflare.com/cloudflared/install.sh | sudo bash
```

2. 登录并创建 tunnel：
   会跳转到浏览器，登录 Cloudflare 账号并授权。

```bash
cloudflared login
```

3. 创建 tunnel 并设置服务端口

```bash
cloudflared tunnel create my-vpc-tunnel
```

然后创建一个配置文件 ~/.cloudflared/config.yml：

```yaml
tunnel: <YOUR_TUNNEL_ID>
credentials-file: /root/.cloudflared/<YOUR_TUNNEL_ID>.json

ingress:
  - hostname: api.example.com
    service: http://localhost:7700
  - service: http_status:404
```

这表示：把访问 api.example.com 的请求转发到本地 7070 端口。

4. 启动 tunnel

```bash
cloudflared tunnel run my-vpc-tunnel
```

你可以用 systemd 或 Docker 来常驻运行。

5. 配置 systemd

```bash
# 这会自动创建：/etc/systemd/system/cloudflared.service
sudo cloudflared service install
sudo systemctl enable cloudflared
sudo systemctl start cloudflared
sudo systemctl status cloudflared
```

6. 在 Cloudflare Dashboard 设置 DNS

登录 Cloudflare 控制台 -> DNS -> 添加一条：

- 类型：CNAME
- 名称：api（即 api.example.com）
- 内容：<TUNNEL_ID>.cfargotunnel.com（Cloudflared 会提示）
- Proxy：必须开启（橙色云朵）
