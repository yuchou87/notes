# mint

## 安装

```bash
YOUR_HF_TOKEN_HERE

http://8.218.198.25/link/YOUR_KEY?clash=2

```

## vnc

```bash
#!/bin/bash

## RUN THIS SCRIPT AS SUDO.
## Wait for VNC password prompt and confirmations

echo "$(tput setaf 3)  Welcome to the automated VNC server installer script by axrusar :)."
echo "  This basic script should work on Ubuntu based systems"
echo "  Please wait for the prompts. Your VNC password can only be 8 characters or less,"
echo "  otherwise it will get truncated."
echo "  Select Y (default option) when prompted to store the password"

read -p "Press Enter to continue" </dev/tty

apt update
apt install x11vnc -y

mkdir /etc/x11vnc
x11vnc --storepasswd /etc/x11vnc/vncpwd
touch /lib/systemd/system/x11vnc.service

cat > /lib/systemd/system/x11vnc.service << EOL
[Unit]
Description=Start x11vnc at startup.
After=multi-user.target

[Service]
Type=simple
ExecStart=/usr/bin/x11vnc -auth guess -forever -noxdamage -repeat -rfbauth /etc/x11vnc/vncpwd -rfbport 5900 -shared

[Install]
WantedBy=multi-user.target
EOL

systemctl daemon-reload
systemctl enable x11vnc.service
systemctl start x11vnc
echo ""
echo ""
echo "$(tput setaf 3)VNC installed and running, you can close this window"
```

## proxy

```bash
#!/bin/bash
SOCKS_PROXY_HOST="socks://127.0.0.1:7897/"
HTTP_PROXY_HOST="http://127.0.0.1:7897/"
NO_PROXY_HOST="localhost,127.0.0.1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,172.29.0.0/16,::1"

echo "SOCKS_PROXY_HOST: ${SOCKS_PROXY_HOST}"
echo "HTTP_PROXY_HOST: ${HTTP_PROXY_HOST}"
echo "NO_PROXY_HOST: ${NO_PROXY_HOST}"

export all_proxy=$SOCKS_PROXY_HOST
export http_proxy=$HTTP_PROXY_HOST
export https_proxy=$HTTP_PROXY_HOST
export no_proxy=$NO_PROXY_HOST

export ALL_PROXY=$SOCKS_PROXY_HOST
export HTTPS_PROXY=$HTTP_PROXY_HOST
export HTTP_PROXY=$HTTP_PROXY_HOST
export NO_PROXY=$NO_PROXY_HOST

clickhouse-client --user slawrite --password YOUR_PASSWORD_HERE --database klooksla --query "ALTER TABLE klooksla_metrics_data DROP PARTITION '20230809'"
```
