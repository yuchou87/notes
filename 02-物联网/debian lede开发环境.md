# 编译环境安装

## debian

```shell
$ apt install -y build-essential libncurses5-dev gawk git subversion libssl-dev gettext zlib1g-dev unzip
$ git clone https://git.lede-project.org/source.git
```

## ubuntu

```shell
$ apt-get install build-essential subversion libncurses5-dev zlib1g-dev gawk gcc-multilib flex git-core gettext libssl-dev
```

# 定制化软件包(使用非 root 用户编译)

```shell
$ vi feeds.conf.default
src-git ss https://github.com/madeye/shadowsocks-libev.git
$ ./scripts/feeds update -a
$ ./scripts/feeds install -a
$ make menuconfig
$ make V=s
```

# 使用 Imagebuilder 编译固件

```shell
# https://downloads.lede-project.org/snapshots/targets/x86/64/
# 以 x86 平台为例
$ tar xvfJ lede-imagebuilder-17.01.4-x86-64.Linux-x86_64.tar.xz
$ cd lede-imagebuilder-17.01.4-x86-64.Linux-x86_64/
$ make info     # 路由器的profile
$ cat .profiles.mk
$ mkdir -p files/etc/config     # 定义配置文件
$ scp root@192.168.251.1:/etc/banner files/etc/
$ scp root@192.168.251.1:/etc/config/network files/etc/config/
$ cp repositories.conf repositories.conf.bak
$ sed -i 's/downloads.lede-project.org/mirrors.ustc.edu.cn\/lede/g' repositories.conf       # 替换源
$ make image PROFILE=Generic PACKAGES="luci luci-i18n-base-zh-cn luci-app-uhttpd luci-app-qos luci-i18n-qos-zh-cn luci-app-upnp luci-i18n-upnp-zh-cn luci-proto-ipv6" FILES=files/    # PACKAGES中-pkg则代表删除该软件包
$ ls bin/targets/x86/64/    # 固件位置
```

# 使用 SDK 编译软件包

```shell
# https://downloads.lede-project.org/snapshots/targets/x86/64/
# 以 x86 平台为例
$ tar xvfJ lede-sdk-17.01.4-x86-64_gcc-5.4.0_musl-1.1.16.Linux-x86_64.tar.xz
$ cd lede-sdk-17.01.4-x86-64_gcc-5.4.0_musl-1.1.16.Linux-x86_64/
# 获取 Makefile
$ git clone https://github.com/aa65535/openwrt-dns-forwarder.git package/dns-forwarder
# 选择要编译的包 Network -> dns-forwarder
$ make menuconfig
# 开始编译
$ make package/dns-forwarder/compile V=99
$ ls bin/packages/x86_64/base/dns-forwarder_1.2.1-1_x86_64.ipk
```

# 使用 SDK 编译 SSR

```shell
$ ./scripts/feeds update
$ ./scripts/feeds install zlib
$ ./scripts/feeds install libpcre libopenssl libopenssl libmbedtls
$ git clone https://github.com/ywb94/openwrt-ssr.git package/openwrt-ssr
$ pushd package/openwrt-ssr/tools/po2lmo
$ make && make install
# 选择要编译的包
#luci ->3. Applications-> luci-app-shadowsocksR         原始版本
#luci ->3. Applications-> luci-app-shadowsocksR-GFW     GFWList版本
$ make menuconfig
$ po2lmo ./package/openwrt-ssr/files/luci/i18n/shadowsocksr.zh-cn.po ./package/openwrt-ssr/files/luci/i18n/shadowsocksr.zh-cn.lmo
$ make package/openwrt-ssr/compile V=s
```

# 参考资料

> 个性化编译 LEDE:http://www.openwrt.pro/post-272.html
>
> 定制 openwrt 固件心得:http://www.openwrt.pro/post-304.html
>
> OpenWrt 系统定制之 base-files 研究:http://www.openwrt.pro/post-261.html
>
> OpenWrt 编译经验谈:http://www.openwrt.pro/post-255.html
>
> 编译 openwrt 的最新分支 LEDE:http://www.openwrt.pro/post-251.html
>
> ssr 编译安装参考：https://github.com/ywb94/openwrt-ssr
>
> ss 源代码：https://github.com/ywb94/shadowsocks-libev
