# SS服务器

```shell
$ wget --no-check-certificate -O shadowsocks-libev.sh https://raw.githubusercontent.com/teddysun/shadowsocks_install/master/shadowsocks-libev.sh
$ chmod +x shadowsocks-libev.sh 
$ ./shadowsocks-libev.sh 2>&1 | tee shadowsocks-libev.log
Your Server IP        :  45.63.0.169 
Your Server Port      :  16234 
Your Password         :  @BDkj#1666@ 
Your Encryption Method:  chacha20 
```

# KCP服务器

```shell
$ wget --no-check-certificate https://github.com/kuoruan/shell-scripts/raw/master/kcptun/kcptun.sh
$ chmod +x ./kcptun.sh
$ ./kcptun.sh
```

# Openwrt透明代理自动翻墙

>1. ss-redir
>   shadowsocks-libev 提供的socks5 透明代理工具，也就是今天这篇文章的主题 - 实现透明代理！
>
>   正向代理，即平常我们所说的代理，比如 http 代理、socks5 代理等，都属于正向代理。
>   正向代理的特点就是：如果需要使用正向代理访问互联网，就必须在客户端进行相应的代理设置。
>
>   透明代理和正向代理的作用是一样的，都是为了突破某些网络限制，访问网络资源。
>   但是透明代理对于客户端是透明的，客户端不需要进行相应的代理设置，就能使用透明代理访问互联网。
>
>   反向代理是针对服务端来说的，它的目的不是为了让我们突破互联网限制，而是为了实现负载均衡。
>
>   举个栗子：
>   ss-local，提供 socks5 正向代理，我们必须通过专业的代理软件来配置，才能使用它，不然是不会经过代理的；
>   ss-redir，提供 socks5 透明代理，我们只要配置了适当的 iptables 规则，就可以不修改任何软件设置使用它。
>
>2. ss-tunnel
>
>   shadowsocks-libev 提供的本地端口转发工具，通常用于解决 dns 污染问题。
>
>   假设 ss-tunnel 监听本地端口 5353，转发的远程目的地为 8.8.8.8:53；系统 dnsmasq 为 127.0.0.1。
>   去程：上层应用请求 dns 解析 -> dnsmasq 53 -> ss-tunnel 5353 接收 -> ss 隧道 -> ss-server 接收 -> 8.8.8.8:53；
>   回程：8.8.8.8:53 响应 dns 请求 -> ss-server 接收 -> ss 隧道 -> ss-tunnel 接收5353 -> dnsmasq 53 -> 上层应用。

## 安装ss

```shell
$ vi /etc/opkg.conf
src/gz openwrt_dist http://openwrt-dist.sourceforge.net/packages/base/mips_24kc
src/gz openwrt_dist_luci http://openwrt-dist.sourceforge.net/packages/luci

$ opkg update
$ opkg install iptables-mod-nat-extra iptables-mod-tproxy ipset
$ opkg install shadowsocks-libev
$ opkg remove dnsmasq && opkg install dnsmasq-full

# netgear
$ vi /etc/opkg.conf
dest root /
dest ram /tmp
lists_dir ext /var/opkg-lists
option overlay_root /overlay
option check_signature 1
src/gz openwrt_dist http://openwrt-dist.sourceforge.net/packages/base/mips_24kc
src/gz openwrt_dist_luci http://openwrt-dist.sourceforge.net/packages/luci

$ opkg update
$ opkg install iptables-mod-nat-extra iptables-mod-tproxy ipset
$ wget http://openwrt-dist.sourceforge.net/packages/base/mips_24kc/shadowsocks-libev_3.2.0-1_mips_24kc.ipk
$ wget http://openwrt-dist.sourceforge.net/packages/base/mips_24kc/shadowsocks-libev-server_3.2.0-1_mips_24kc.ipk
$ opkg install shadowsocks-libev_3.2.0-1_mips_24kc.ipk
$ opkg remove dnsmasq && opkg install dnsmasq-full
```

## 安装kcptun客户端

```shell
$ mkdir -p /etc/shadowsocks-libev
$ cat /etc/kcptun/kcptun.json 
{
  "localaddr": ":16234",
  "remoteaddr": "45.63.0.169:29000",
  "key": "ylkj@666",
  "crypt": "aes-128",
  "mode": "fast2",
  "mtu": 1350,
  "sndwnd": 512,
  "rcvwnd": 512,
  "datashard": 10,
  "parityshard": 3,
  "dscp": 0,
  "nocomp": false,
  "quiet": false
}
```

## 配置ss

```shell
$ vi /etc/shadowsocks-libev/config.json
{
      "server": "127.0.0.1",
      "server_port": 16234,
      "password": "@BDkj#1666@",
      "local_port": "1080",
      "method": "chacha20"
}

$ vi /etc/init.d/shadowsocks
#!/bin/sh /etc/rc.common
START=95
STOP=15
SERVICE_USE_PID=1
SERVICE_WRITE_PID=1
SERVICE_DAEMONIZE=1
SERVICE_PID_FILE=/var/run/shadowsocks.pid
TUNNEL_PID_FILE=/var/run/ss-tunnel.pid
CONFIG=/etc/shadowsocks-libev/config.json
KCP_CONFIG=/etc/kcptun/kcptun.json
DNS=8.8.4.4:53
TUNNEL_PORT=5353
start() {
	/usr/sbin/ipset -N gfwlist iphash
	/usr/sbin/iptables -t nat -A PREROUTING -p tcp -m set --match-set gfwlist dst -j REDIRECT --to-port 1080
	# Kcptun start
	service_start /usr/bin/kcptun -c $KCP_CONFIG
	# Proxy Mode
	service_start /usr/bin/ss-redir -c $CONFIG -b 0.0.0.0 -u -f $SERVICE_PID_FILE
	# Tunnel
	service_start /usr/bin/ss-tunnel -c $CONFIG -b 0.0.0.0 -u -l $TUNNEL_PORT -L $DNS -f $TUNNEL_PID_FILE
}
stop() {
	# Proxy Mode
	service_stop /usr/bin/ss-redir
	# Tunnel
	service_stop /usr/bin/ss-tunnel
	# Kcptun
	service_stop /usr/bin/kcptun
	killall ss-redir
	killall ss-tunnel
	killall kcptun
}
$ chmod 755 /etc/init.d/shadowsocks 
$ /etc/init.d/shadowsocks enable
```

## 配置dnsmasq和ipset(关键配置)

```shell
$ ipset -N gfwlist iphash
$ iptables -t nat -A PREROUTING -p tcp -m set --match-set gfwlist dst -j REDIRECT --to-port 1080
```

## 配置dnsmasq

```shell
$ cp /etc/dnsmasq.conf /etc/dnsmasq.conf.bak
$ cat /dev/null > /etc/dnsmasq.conf
# openwrt
$ vi /etc/dnsmasq.conf
all-servers
server=119.29.29.29
server=114.114.114.114
cache-size=2500
min-cache-ttl=300
conf-dir=/etc/dnsmasq.d
$ mkdir -p /etc/dnsmasq.d
$ cd /etc/dnsmasq.d/		# 放入dnsmasq_gfwlist_ipset.conf
$ sed -i 's/127.0.0.1#5353/208.67.222.222#443/g' dnsmasq_gfwlist_ipset.conf
# lede
$ uci add_list dhcp.@dnsmasq[0].confdir=/etc/dnsmasq.d
$ uci commit dhcp
```

## 域名测试

```shell
$ dig @192.168.251.222 www.twitter.com
$ dig @192.168.251.222 -p 5353 youtube.com
```

# 参考资料

shadowsocks-libev官方：https://github.com/shadowsocks/shadowsocks-libev

Shadowsocks + GfwList 实现 OpenWRT / LEDE 路由器自动翻墙：https://cokebar.info/archives/962

gfwlist2dnsmasq：https://github.com/cokebar/gfwlist2dnsmasq

luci-app-kcptun：https://github.com/kuoruan/luci-app-kcptun

openwrt-kcptun：https://github.com/bettermanbao/openwrt-kcptun

一步一步教你用Kcptun给Shadowsocks加速：http://www.gblm.net/209.html

在OpenWRT上配置Shadowsocks，并通过Dnsmasq+ipset按域名翻墙 ：http://novawl.blogspot.com/2015/06/openwrtshadowsocksdnsmasqipset.html

使用ipset让openwrt上的shadowsocks更智能的重定向流量：https://hong.im/2014/07/08/use-ipset-with-shadowsocks-on-openwrt/

DNS Servers：http://dnsrec.meo.ws/

利用Dnsmasq部署DNS服务：http://www.yunweipai.com/archives/8664.html