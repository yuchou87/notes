# Openwrt基础使用

## img转换

```shell
$ VBoxManage convertfromraw --format VDI openwrt-18.06.0-x86-64-combined-ext4.img openwrt-18.06.0-x86-64-combined-ext4.vdi
$ VBoxManage modifymedium openwrt-18.06.0-x86-64-combined-ext4.vdi --resize 512 
```



## 常用配置

| 文件说明         | 文件路径                     | UCI操作             | 脚本                                       |
| ------------ | ------------------------ | ----------------- | ---------------------------------------- |
| 系统/NTP/LED配置 | /etc/config/system       | uci show system   | /etc/init.d/sysntpd<br />/etc/init.d/system |
| 网络配置         | /etc/config/network      | uci show network  | /etc/init.d/network                      |
| 防火墙规则        | /etc/config/firewall     | uci show firewall | /etc/init.d/firewall                     |
| DHCP/DNS配置   | /etc/config/dhcp         | uci show dhcp     | /etc/init.d/dnsmasq<br />/etc/init.d/odhcpd |
| 无线配置         | /etc/config/wireless     | uci show wireless | /etc/init.d/network                      |
| SSH配置        | /etc/config/dropbear     | uci show dropbear | /etc/init.d/dropbear                     |
| 软件仓库         | /etc/opkg/distfeeds.conf |                   |                                          |
| openvpn配置    | /etc/config/openvpn      | uci show openvpn  | /etc/init.d/openvpn                      |
|              |                          |                   |                                          |

## UCI基本操作

### 单操作
```shell
uci set network.lan.ipaddr='192.168.56.2'
uci commit
reboot
```

### 批量操作
#### 添加LAN网口
```shell
uci batch <<EOF 
set network.lan=interface
set network.lan.ifname='eth2'
set network.lan.proto='dhcp'
EOF
uci commit
```
#### 配置WAN网口
```shell
uci batch <<EOF
set network.wan=interface
set network.wan.ifname='eth2'
set network.wan.proto='static'
set network.wan.ipaddr='10.10.68.77'
set network.wan.netmask='255.255.0.0'
set network.wan.gateway='10.10.0.1'
set network.wan.dns='114.114.114.114 8.8.4.4'
EOF
uci commit
reload_config
```
### 显示UCI interface列表

```shell
ubus list network.interface.*
```

## LEDE软件安装

### LEDE软件源修改

```shell
cd /etc/opkg
cp distfeeds.conf distfeeds.conf.bak
sed -i 's/downloads.lede-project.org/mirrors.ustc.edu.cn\/lede/g' distfeeds.conf
sed -i 's/downloads.openwrt.org/mirrors.ustc.edu.cn\/lede/g' distfeeds.conf
```
### Luci安装
```shell
opkg update && opkg install luci
opkg install luci-ssl
opkg install luci-i18n-base-zh-cn
opkg install luci-theme-material
opkg install luci-theme-freifunk-generic
opkg install luci-theme-openwrt
opkg list | grep zh-cn
```
### 安装网络工具包

```shell
opkg install netifd
service network reload
```

### 查看安装包

```shell
echo `opkg list_installed | awk '{ print $1 }'` 
```

## 常用命令

### 设备相关信息
```shell
cat /proc/version
cat /proc/meminfo
cat /proc/cpuinfo
cat /proc/mtd
cat /proc/partitions
cat /proc/net/nf_conntrack
cat /proc/cmdline
cat /proc/modules
```

## OpenVPN客户端配置

### 安装OpenVPN

```shell
opkg install openvpn-openssl
opkg install luci-app-openvpn
opkg install luci-i18n-openvpn-zh-cn
/etc/init.d/openvpn enable
```

### 添加OpenVPN客户端实例

```shell
$ cat /etc/config/openvpn

config openvpn '16youlu'
	option _description '16YOULU VPN'
	option _role 'client'
	option client '1'
	option dev 'tun'
	option verb '3'
	option persist_key '1'
	option persist_tun '1'
	option nobind '1'
	option remote_cert_tls 'server'
	option remote '10.10.68.70'
	option port '1194'
	option proto 'udp'
	option ca '/etc/openvpn/ca.crt'
	option cert '/etc/openvpn/client.crt'
	option key '/etc/openvpn/client.key'
	option cipher 'AES-256-GCM'
	option resolv_retry 'infinite'
	option enabled '1'
	option tls_auth '/etc/openvpn/ta.key 1'
$ uci show openvpn
openvpn.16youlu=openvpn
openvpn.16youlu._description='16YOULU VPN'
openvpn.16youlu._role='client'
openvpn.16youlu.client='1'
openvpn.16youlu.dev='tun'
openvpn.16youlu.verb='3'
openvpn.16youlu.persist_key='1'
openvpn.16youlu.persist_tun='1'
openvpn.16youlu.nobind='1'
openvpn.16youlu.remote_cert_tls='server'
openvpn.16youlu.remote='10.10.68.70'
openvpn.16youlu.port='1194'
openvpn.16youlu.proto='udp'
openvpn.16youlu.ca='/etc/openvpn/ca.crt'
openvpn.16youlu.cert='/etc/openvpn/client.crt'
openvpn.16youlu.key='/etc/openvpn/client.key'
openvpn.16youlu.cipher='AES-256-GCM'
openvpn.16youlu.resolv_retry='infinite'
openvpn.16youlu.enabled='1'
openvpn.16youlu.tls_auth='/etc/openvpn/ta.key 1'
```

### 添加OpenVPN 网络接口

```shell
uci set network.16youluvpn=interface
uci set network.16youluvpn.proto='none' #dhcp #none
uci set network.16youluvpn.ifname='tun0'
uci commit
$ uci show network | grep 16youlu
network.16youluvpn=interface
network.16youluvpn.proto='none'
network.16youluvpn.ifname='tun0'

$ cat /etc/config/network
config interface '16youluvpn'
	option proto 'none'
	option ifname 'tun0'
```

### 添加vpn区域到防火墙

```shell
uci add firewall zone
uci set firewall.@zone[-1].name='vpn'
uci set firewall.@zone[-1].input='REJECT'
uci set firewall.@zone[-1].output='ACCEPT'
uci set firewall.@zone[-1].forward='REJECT'
uci set firewall.@zone[-1].masq='1'
uci set firewall.@zone[-1].mtu_fix='1'
uci add_list firewall.@zone[-1].network='16youluvpn'
uci commit
$ uci show firewall
firewall.@zone[2]=zone
firewall.@zone[2].name='vpn'
firewall.@zone[2].input='REJECT'
firewall.@zone[2].output='ACCEPT'
firewall.@zone[2].forward='REJECT'
firewall.@zone[2].masq='1'
firewall.@zone[2].mtu_fix='1'
firewall.@zone[2].network='16youluvpn'
$ cat /etc/network/firewall
config zone
	option name 'vpn'
	option input 'REJECT'
	option output 'ACCEPT'
	option forward 'REJECT'
	option masq '1'
	option mtu_fix '1'
	list network '16youluvpn'
```

### 添加LAN到vpn区域的转发功能

```shell
uci add firewall forwarding
uci set firewall.@forwarding[-1].src='lan'
uci set firewall.@forwarding[-1].dest='vpn'
uci commit
$ uci show firewall
firewall.@forwarding[1]=forwarding
firewall.@forwarding[1].src='lan'
firewall.@forwarding[1].dest='vpn'
$ cat /etc/config/firewall
config forwarding
	option src 'lan'
	option dest 'vpn
```

## Mesh配置

```shell
$ opkg remove wpad-mini
$ opkg install wpad
```



## Ubus命令参考

```shell
# 显示ubus当前支持的服务
$ ubus list
dhcp
hostapd.wlan0
log
network
network.device
network.interface
network.interface.16youluvpn
network.interface.lan
network.interface.loopback
network.interface.wan
network.interface.wan6
network.wireless
service
session
system
uci

# 显示制定服务支持的方法
$ ubus -v list system
'system' @9629eda2
	"board":{}
	"info":{}
	"upgrade":{}
	"reboot":{}
	"watchdog":{"frequency":"Integer","timeout":"Integer","magicclose":"Boolean","stop":"Boolean"}
	"signal":{"pid":"Integer","signum":"Integer"}
	"nandupgrade":{"path":"String"}

# 调用服务的远程方法
$ ubus call system board
{
	"kernel": "4.4.92",
	"hostname": "yuchou",
	"system": "MediaTek MT7620N ver:2 eco:6",
	"model": "Zbtlink ZBT-WR8305RT",
	"board_name": "zbt-wr8305rt",
	"release": {
		"distribution": "LEDE",
		"version": "17.01.4",
		"revision": "r3560-79f57e422d",
		"codename": "reboot",
		"target": "ramips\/mt7620",
		"description": "LEDE Reboot 17.01.4 r3560-79f57e422d"
	}
}

# 调用服务的方法传参
$ ubus call system signal '{ "pid": 123, "signum": 9 }'
$ echo $?
0
```



## 参考资料

> 主题安装：https://lede-project.org/docs/user-guide/luci.themes
>
> 界面开发：http://www.openwrt.pro/post-349.html
>
> 下载地址：https://downloads.lede-project.org/snapshots/targets/x86/64/lede-x86-64-combined-ext4.img.gz
>
> 无线配置：https://lede-project.org/docs/user-guide/wifi_configuration
>
> 无线设备：https://lede-project.org/toh/views/toh_standard_all
>
> 快速导引：https://lede-project.org/toh/views/start
>
> OpenVPN:https://lede-project.org/docs/user-guide/openvpn.client