# Docker安装及使用

## 关闭防火墙

```shell
$ systemctl disable firewalld.service
```

## 关闭selinux

```shell
$ sed -i 's/=enforcing/=disabled/g' /etc/selinux/config
```

## 关闭NetworkManager

```shell
$ systemctl disable NetworkManager.service
```

## 安装网络软件

```shell
$ yum install net-tools
```

## 安装第三方源

```shell
$ yum install epel-release
```

## 安装docker

```shell
$ yum -y install docker docker-registry
$ systemctl start docker.service
$ systemctl enable docker.service
```

## 终端模式

```shell
$ systemctl set-default multi-user.target
```

## 安装pipework

```shell
$ git clone https://github.com/jpetazzo/pipework
$ cd pipework/
$ cp pipework /usr/bin/
$ chmod +x /usr/bin/pipework
```

## 配置网络

```shell
$ cat /etc/sysconfig/network-scripts/ifcfg-eno33554952
TYPE=Ethernet
NAME=eno33554952
DEVICE=eno33554952
ONBOOT=yes
BRIDGE=docker0
$ cat /etc/sysconfig/network-scripts/ifcfg-docker0
DEVICE=docker0
STP=no
TYPE=Bridge
NAME=docker0
ONBOOT=yes
```

## 运行docker

```shell
$ curl -sSL https://get.daocloud.io/daotools/set_mirror.sh | sh -s http://d53e5314.m.daocloud.io
$ docker run --name=master --net=none -it docker.io/centos:6.6 /bin/bash
$ pipework docker0 -i eth0 master 10.10.68.100/16@10.10.0.1
$ docker run -it --name=db_zouyu --net=none docker.io/centos:6.6 /bin/bash
$ pipework docker0 -i eth0 db_zouyu 10.10.68.10/16@10.10.0.1
$ docker run -it --name=buildbot_master --net=none -v /master:/master purism/buildbot-master /bin/bash -c /run.sh
```

# kvm安装

```shell
$ yum install -y qemu-kvm libvirt libvirt-python libguestfs-tools virt-install
$ yum install -y virt*
$ yum install -y acpid
$ systemctl enable libvirtd && systemctl start libvirtd
```

## kvm网络配置

```shell
$ cat /etc/sysconfig/network-scripts/ifcfg-br0 
DEVICE=br0
BOOTPROTO=none
IPV6INIT=yes
IPV6_AUTOCONF=yes
IPADDR=172.19.0.9
NETMASK=255.255.0.0
GATEWAY=172.19.0.253
ONBOOT=yes
TYPE=Bridge
NAME=br0
STP=no
DELAY=0

$ cat /etc/sysconfig/network-scripts/ifcfg-enp22s0f0 
TYPE=Ethernet
BOOTPROTO=none
NAME=enp22s0f0
DEVICE=enp22s0f0
ONBOOT=yes
BRIDGE=br0

$ cat /etc/sysconfig/network-scripts/ifcfg-br1 
DEVICE=br1
BOOTPROTO=none
IPV6INIT=yes
IPV6_AUTOCONF=yes
IPADDR=172.18.0.9
NETMASK=255.255.0.0
ONBOOT=yes
TYPE=Bridge
NAME=br1
STP=no
DELAY=0

$ cat /etc/sysconfig/network-scripts/ifcfg-enp22s0f1 
TYPE=Ethernet
BOOTPROTO=none
NAME=enp22s0f1
DEVICE=enp22s0f1
ONBOOT=yes
BRIDGE=br1
```

## 创建虚拟磁盘及虚拟机(/etc/libvirt/qemu/master.xml)

```shell
$ qemu-img create -f qcow2 master.qcow2 240G
$ virt-install --name master --ram 20480 --vcpus 8 \
-f /data/kvm/master.qcow2 --os-type linux --os-variant rhel7 \
--network bridge=br0 \
--graphics vnc,listen=0.0.0.0,port=5920 \
--cdrom /data/CentOS-7-x86_64-Everything-1611.iso
```

## 创建快照(/var/lib/libvirt/qemu/snapshot)

```shell
$ virsh snapshot-create master
$ virsh snapshot-list master
```

## 克隆master为public

```shell
$ virt-clone --original master --name public -f /data/kvm/public.qcow2
$ virt-clone -o master -n public -f /data/kvm/public.qcow2
```

## 修改vnc端口

```shell
$ virtsh edit master		#把autoport修改为no
<graphics type='vnc' port='5921' autoport='no' listen='0.0.0.0'>
  <listen type='address' address='0.0.0.0'/>
</graphics>
```

## 添加网卡

```shell
$ virsh attach-interface master --type bridge --source br1
$ virsh dumpxml master > /etc/libvirt/qemu/master.xml
$ virsh define /etc/libvirt/qemu/master.xml
```

## 删除网卡

```shell
$ virsh detach-interface master --type bridge --mac 52:54:00:5a:53:d8
```

## 迁移虚拟机

```shell
# A:复制虚拟机相关文件过去
$ virt-clone -o master -n master1 -f /data/kvm/master1.qcow2
$ scp master1.qcow2 root@172.18.0.5:/data/kvm/
$ scp /etc/libvirt/qemu/master1.xml root@172.18.0.5:/etc/libvirt/qemu/
# B:激活虚拟机
$ virsh define /etc/libvirt/qemu/master1.xml
```

## 问题汇总

```shell
$ virsh start master
error: Failed to start domain master
error: unsupported configuration: Unable to find security driver for model selinux

解决方法：
a.删除如下字段
  <seclabel type='dynamic' model='selinux' relabel='yes'/>
  <seclabel type='dynamic' model='dac' relabel='yes'/>
b.激活虚拟机
  virsh define /etc/libvirt/qemu/master.xml
```
