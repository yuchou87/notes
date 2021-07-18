# wireguard 使用笔记

## 1. 安装

```bash
sudo apt install wireguard
```

## 2. 使用

|                          | PeerA       | PeerB       |
| ------------------------ | ----------- | ----------- |
| External IP Address      | 10.0.0.5/16 | 10.0.0.4/16 |
| Internal IP Address      | 10.1.0.1/24 | 10.1.0.2/24 |
| wireguard listening port | UDP/48574   | UDP/39814   |

### 2.1 生成公私钥

```bash
# PeerA
wg genkey | tee privatekey | wg pubkey > publickey

# PeerB
wg genkey | tee privatekey | wg pubkey > publickey
```

### 2.2 PeerA 配置

> ```
> # ip link add dev wg0 type wireguard
> # ip addr add 10.0.0.1/24 dev wg0
> # wg set wg0 listen-port 48574 private-key ./privatekey
> # wg set wg0 peer [Peer B public key] persistent-keepalive 25 allowed-ips 10.0.0.2/32 endpoint 10.10.10.2:39814
> # ip link set wg0 up
> ```

```bash
sudo ip link add dev wg0 type wireguard
sudo ip addr add 10.1.0.1/24 dev wg0
sudo wg set wg0 listen-port 48574 private-key ./privatekey
sudo wg set wg0 peer tNJF3uv7GbYcP2hzW7t0es+Mi5NkHPUwsE0VT2RDIlo= persistent-keepalive 25 allowed-ips 10.1.0.2/32 endpoint 10.0.0.4:39814
sudo ip link set wg0 up
```

> `[Peer B public key]` 的格式应当如同 `EsnHH9m6RthHSs+sd9uM6eCHe/mMVFaRh93GYadDDnM=`。`allowed-ips` 是 peer A 能够向之发送流量的地址列表。`allowed-ips 0.0.0.0/0` 将允许向任意地址发送流量。

### 2.3 PeerB 配置

> ```
> # ip link add dev wg0 type wireguard
> # ip addr add 10.0.0.2/24 dev wg0
> # wg set wg0 listen-port 39814 private-key ./privatekey
> # wg set wg0 peer [Peer A public key] persistent-keepalive 25 allowed-ips 10.0.0.1/32 endpoint 10.10.10.1:48574
> # ip link set wg0 up
> ```

```bash
sudo ip link add dev wg0 type wireguard
sudo ip addr add 10.1.0.2/24 dev wg0
sudo wg set wg0 listen-port 39814 private-key ./privatekey
sudo wg set wg0 peer PD+jZj6SLHT/oTjCyPTkKA6vtB2mR0dDJV+jwD4zKDI= persistent-keepalive 25 allowed-ips 10.1.0.1/32 endpoint 10.0.0.5:48574
sudo ip link set wg0 up
```

### 2.4 检查配置

```bas
sudo wg
```

### 2.5 持久化配置

> ```
> /etc/wireguard/wg0.conf
> [Interface]
> PrivateKey = [CLIENT PRIVATE KEY]
>
> [Peer]
> PublicKey = [SERVER PUBLICKEY]
> AllowedIPs = 10.0.0.0/24, 10.123.45.0/24, 1234:4567:89ab::/48
> Endpoint = [SERVER ENDPOINT]:51820
> PersistentKeepalive = 25
> ```

```bash
wg showconf wg0 > /etc/wireguard/wg0.conf
wg setconf wg0 /etc/wireguard/wg0.conf
```

### 2.6 配置汇总

#### 2.6.1 PeerA

```bash
cat /etc/wireguard/wg0.conf
[Interface]
ListenPort = 48574
PrivateKey = oAsXjEUBYYpMwu1mZiC6gzIkshwyCpGPE/UtId3u+lk=

[Peer]
PublicKey = tNJF3uv7GbYcP2hzW7t0es+Mi5NkHPUwsE0VT2RDIlo=
AllowedIPs = 10.1.0.2/32
Endpoint = 10.0.0.4:39814
PersistentKeepalive = 25
```

#### 2.6.2 PeerB

```bash
cat /etc/wireguard/wg0.conf
[Interface]
ListenPort = 39814
PrivateKey = SL9BUWYJ7fJKGh/TOvX/fp/BpPP+LdA31XcAFg+gGlk=

[Peer]
PublicKey = PD+jZj6SLHT/oTjCyPTkKA6vtB2mR0dDJV+jwD4zKDI=
AllowedIPs = 10.1.0.1/32
Endpoint = 10.0.0.5:48574
PersistentKeepalive = 25
```

## 3. 配置一个 VPN 服务器

```bash
wg-quick down wg0
wg-quick up wg0
wg syncconf wg0 <(wg-quick strip wg0)
```

## 4. 配置一个 VPN服务用于代理上网示例

### 4.1 安装

```bash
apt-get install wireguard

cd /etc/wireguard/
umask 077
wg genkey | tee server_private.key | wg pubkey>server_public.key
wg genkey | tee client_private.key | wg pubkey > client_public.key
```

### 4.2 配置wg0.conf

```bash
[Interface]
Address = 192.168.251.1/24
PrivateKey = server_private_key
ListenPort = 12365

PostUp   = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
SaveConfig = true

[Peer]
PublicKey = client_public_key
AllowedIPs = 192.168.251.100/32
```

### 4.3 开启IP转发

```bash
cat<< EOF >> /etc/sysctl.conf
net.ipv4.ip_forward=1
EOF
sysctl -p
```

### 4.4 启动服务

```bash
chown -v root:root /etc/wireguard/wg0.conf
chmod -v 600 /etc/wireguard/wg0.conf
wg-quick up wg0
systemctl enable wg-quick@wg0.service
```

### 4.5 客户端配置

```bash`
[Interface]
PrivateKey = client_private_key
Address = 192.168.251.100/32
DNS = 8.8.8.8

[Peer]
PublicKey = server_public_key
AllowedIPs = 0.0.0.0/0
Endpoint = 13.125.210.67:12365
``

### 4.6 客户端扫描二维码

```bash
apt install qrencode curl
qrencode -t ansiutf8 < myios.conf
```

## 5. 参考资料

[WireGuard\_(简体中文)](<https://wiki.archlinux.org/index.php/WireGuard_(%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87)>)
