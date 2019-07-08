# Docker安装

## 基础环境配置

```shell
$ systemctl disable firewalld.service
$ sed -i 's/=enforcing/=disabled/g' /etc/selinux/config
$ systemctl disable NetworkManager.service
$ yum remove -y NetworkManager
$ systemctl set-default multi-user.target
```

## 安装docker

```shell
$ yum install epel-release
$ yum install net-tools
$ yum -y update
$ yum -y install docker docker-registry
$ systemctl start docker.service
$ systemctl enable docker.service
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
$cat /etc/sysconfig/network-scripts/ifcfg-eno33554952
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

## 安装python3.x

```shell
$ sudo yum install -y https://centos7.iuscommunity.org/ius-release.rpm
$ sudo yum install -y python36u python36u-libs python36u-devel python36u-pip
```



# K8S集群配置

> Master   10.10.68.200
>
> Minion1 10.10.68.201
>
> Minion2 10.10.68.202
>
> 1. Infrastructure Private subnet IP range: 172.16.0.0/16
> 2. Flannel subnet IP range: 172.30.0.0/16 (You can choose any IP range just make sure it does not overlap with any other IP range)
> 3. Service Cluster IP range for Kubernetes: 10.254.0.0/16 (You can choose any IP range just make sure it does not overlap with any other IP range)
> 4. Kubernetes Service IP: 10.254.0.1 (First IP from service cluster IP range is always allocated to Kubernetes Service)
> 5. DNS service IP: 10.254.3.100 (You can use any IP from the service cluster IP range just make sure that the IP is not allocated to any other service)

## Kubernetes,etcd和flannel安装(所有主机)

```shell
$ vim /etc/yum.repos.d/virt7-docker-common-release.repo
[virt7-docker-common-release]
name=virt7-docker-common-release
baseurl=http://cbs.centos.org/repos/virt7-docker-common-release/x86_64/os/
gpgcheck=0
$ yum -y install --enablerepo=virt7-docker-common-release kubernetes etcd flannel
$ echo "10.10.68.200   centos-master
10.10.68.201    centos-minion-1
10.10.68.202  centos-minion-2" >> /etc/hosts
$ vim /etc/kubernetes/config
KUBE_LOGTOSTDERR="--logtostderr=true"
KUBE_LOG_LEVEL="--v=0"
KUBE_ALLOW_PRIV="--allow-privileged=false"
KUBE_MASTER="--master=http://centos-master:8080"
```

## Master主机配置

```shell
$ vim /etc/etcd/etcd.conf
# [member]
ETCD_NAME=default
ETCD_DATA_DIR="/var/lib/etcd/default.etcd"
ETCD_LISTEN_CLIENT_URLS="http://0.0.0.0:2379"

#[cluster]
ETCD_ADVERTISE_CLIENT_URLS="http://0.0.0.0:2379"

$ vim /etc/kubernetes/apiserver
# The address on the local server to listen to.
KUBE_API_ADDRESS="--address=0.0.0.0"

# The port on the local server to listen on.
KUBE_API_PORT="--port=8080"

# Port kubelets listen on
KUBELET_PORT="--kubelet-port=10250"

# Comma separated list of nodes in the etcd cluster
KUBE_ETCD_SERVERS="--etcd-servers=http://centos-master:2379"

# Address range to use for services
KUBE_SERVICE_ADDRESSES="--service-cluster-ip-range=10.254.0.0/16"

# Add your own!
KUBE_API_ARGS=""

$ systemctl start etcd
$ etcdctl mkdir /kube-centos/network
$ etcdctl mk /kube-centos/network/config "{ \"Network\": \"172.30.0.0/16\", \"SubnetLen\": 24, \"Backend\": { \"Type\": \"vxlan\" } }"

$ vim /etc/sysconfig/flanneld
# Flanneld configuration options

# etcd url location.  Point this to the server where etcd runs
FLANNEL_ETCD_ENDPOINTS="http://centos-master:2379"

# etcd config key.  This is the configuration key that flannel queries
# For address range assignment
FLANNEL_ETCD_PREFIX="/kube-centos/network"

# Any additional options that you want to pass
#FLANNEL_OPTIONS=""

$ for SERVICES in etcd kube-apiserver kube-controller-manager kube-scheduler flanneld; do
    systemctl restart $SERVICES
    systemctl enable $SERVICES
    systemctl status $SERVICES
done
```

## Nodes主机配置

> minion-1主机配置

```shell
$ vi /etc/kubernetes/kubelet
# The address for the info server to serve on (set to 0.0.0.0 or "" for all interfaces)
KUBELET_ADDRESS="--address=0.0.0.0"

# The port for the info server to serve on
KUBELET_PORT="--port=10250"

# You may leave this blank to use the actual hostname
KUBELET_HOSTNAME="--hostname-override=centos-minion-1"

# location of the api-server
KUBELET_API_SERVER="--api-servers=http://centos-master:8080"

# Add your own!
KUBELET_ARGS=""

$ vim /etc/sysconfig/flanneld
# Flanneld configuration options  

# etcd url location.  Point this to the server where etcd runs
FLANNEL_ETCD_ENDPOINTS="http://centos-master:2379"

# etcd config key.  This is the configuration key that flannel queries
# For address range assignment
FLANNEL_ETCD_PREFIX="/kube-centos/network"

# Any additional options that you want to pass
#FLANNEL_OPTIONS=""

$ for SERVICES in kube-proxy kubelet flanneld docker; do
    systemctl restart $SERVICES
    systemctl enable $SERVICES
    systemctl status $SERVICES
done
```

> minion-2主机配置

```shell
$ vi /etc/kubernetes/kubelet
# The address for the info server to serve on (set to 0.0.0.0 or "" for all interfaces)
KUBELET_ADDRESS="--address=0.0.0.0"

# The port for the info server to serve on
KUBELET_PORT="--port=10250"

# You may leave this blank to use the actual hostname
KUBELET_HOSTNAME="--hostname-override=centos-minion-2"

# location of the api-server
KUBELET_API_SERVER="--api-servers=http://centos-master:8080"

# Add your own!
KUBELET_ARGS=""

$ vim /etc/sysconfig/flanneld
# Flanneld configuration options  

# etcd url location.  Point this to the server where etcd runs
FLANNEL_ETCD_ENDPOINTS="http://centos-master:2379"

# etcd config key.  This is the configuration key that flannel queries
# For address range assignment
FLANNEL_ETCD_PREFIX="/kube-centos/network"

# Any additional options that you want to pass
#FLANNEL_OPTIONS=""

$ for SERVICES in kube-proxy kubelet flanneld docker; do
    systemctl restart $SERVICES
    systemctl enable $SERVICES
    systemctl status $SERVICES
done
```

## Master启动

```shell
$ kubectl config set-cluster default-cluster --server=http://centos-master:8080
Cluster "default-cluster" set.
$ kubectl config set-context default-context --cluster=default-cluster --user=default-admin
Context "default-context" set.
$ kubectl config use-context default-context
Switched to context "default-context".

$ kubectl get nodes
NAME              STATUS    AGE
centos-minion-1   Ready     3m
centos-minion-2   Ready     3m
```

# DC/OS云

| ComputerName | IP Addess  | Computer Spec             | Description         |
| ------------ | ---------- | ------------------------- | ------------------- |
| bootstrap    | 10.10.0.49 | 2 core, 8GB, 100 GB Disk  | Bootstrap Computer  |
| master       | 10.10.0.50 | 2 core, 16GB, 100 GB Disk | Agent1-Master       |
| public       | 10.10.0.51 | 2 core, 16GB, 100 GB Disk | Agent2-Agent Public |
| agent1       | 10.10.0.52 | 2 core, 16GB, 100 GB Disk | Agent3-Private1     |
| agent2       | 10.10.0.53 | 2 core, 16GB, 100 GB Disk | Agent4-Private2     |

## 基础配置

```shell
# just Bootstrap
$ vi /etc/yum.repos.d/docker.repo 
[dockerrepo]
name=Docker Repository
baseurl=https://yum.dockerproject.org/repo/main/centos/7
enabled=1
gpgcheck=1
gpgkey=https://yum.dockerproject.org/gpg
$ yum install -y docker-engine-1.13.1 docker-engine-selinux-1.13.1
$ systemctl start docker.service && systemctl enable docker.service

# for all
$ uname -r					# 至少3.1.0内核
$ sudoedit /etc/sudoers		# 关闭sudo密码提示
%wheel ALL=(ALL) NOPASSWD: ALL
$ yum -y remove dnsmasq		# 卸载默认的dnsmasq
$ yum -y install bridge-utils
$ yum -y install ntp
$ systemctl stop firewalld && systemctl disable firewalld	# 关闭防火墙
$ systemctl start ntpd && systemctl enable ntpd				# 启用ntp
$ timedatectl
$ sudo tee /etc/modules-load.d/overlay.conf <<-'EOF'
overlay
EOF
$ lsmod | grep overlay
overlay
$ yum -y remove docker docker-common container-selinux

$ rm -rf /opt/dcos-prereqs.installed		# 重复安装需要删除
$ http://10.10.0.50/exhibitor/exhibitor/v1/ui/index.html	# 重装需要删除calico和etcd数据
```

## DC/OS安装

```shell
# Agent1-Master
$ ssh-keygen -t RSA
$ ssh-copy-id 10.10.0.50
$ ssh-copy-id 10.10.0.51
$ ssh-copy-id 10.10.0.52
$ ssh-copy-id 10.10.0.53
$ ssh 10.10.0.50
$ ssh 10.10.0.51
$ ssh 10.10.0.52
$ ssh 10.10.0.53
$ scp .ssh/id_rsa .ssh/id_rsa.pub root@10.10.0.50:/root/.ssh/

# 所有主机的修改主机名

# Bootstrap Computer
$ curl -O https://downloads.dcos.io/dcos/stable/dcos_generate_config.sh
$ bash dcos_generate_config.sh --web -v
```

> 参考资料：http://alexjoh.blogspot.com/2017/04/install-dcos-on-centos-7.html
>
> 官方资料：

## Calico安装及使用

> 1. 先安装etcd
> 2. 然后安装Calico

### 下载Calico配置工具
```shell
# for all agents
$ wget -O /usr/local/bin/calicoctl https://www.projectcalico.org/builds/calicoctl
$ chmod +x /usr/local/bin/calicoctl
```

### 检查Calico/Node

```shell
# for all agents
$ docker ps -a
CONTAINER ID        IMAGE                         COMMAND                  CREATED             STATUS              PORTS               NAMES
34f0ea3b0463        calico/node:v1.0.0            "start_runit"            7 hours ago         Up 7 hours                              calico-node
50cd1c47e096        mesosphere/etcd-mesos:0.1.3   "/bin/sh -c 'sh -x..."   8 hours ago         Up 8 hours                              mesos-d27eca86-6b18-4b7b-a98f-259489563d28-S3.26e78e64-a77a-4100-9c97-53165e65c879
f8e72891c4ad        calico/calico-dcos:v0.4.0     "python /framework.py"   8 hours ago         Up 8 hours                              mesos-d27eca86-6b18-4b7b-a98f-259489563d28-S3.0d616ac2-a48b-442e-a6f7-c48122277c05
$ calicoctl node status
[root@agent2 ~]# calicoctl node status
Calico process is running.

IPv4 BGP status
+--------------+-------------------+-------+----------+-------------+
| PEER ADDRESS |     PEER TYPE     | STATE |  SINCE   |    INFO     |
+--------------+-------------------+-------+----------+-------------+
| 10.10.0.52   | node-to-node mesh | up    | 11:54:17 | Established |
| 10.10.0.51   | node-to-node mesh | up    | 12:19:54 | Established |
+--------------+-------------------+-------+----------+-------------+

IPv6 BGP status
No IPv6 peers found.
```

### 检查etcd是否运行中

```shell
# for all agents
$ curl http://localhost:2379/version
{"etcdserver":"2.2.1","etcdcluster":"2.2.0"}
```

### 检查docker是否配置cluster store

```shell
# for all agents
$ docker info | grep -i "cluster store"
Cluster Store: etcd://localhost:2379
```

## 容器网络上网分析

### Host主机网络配置

#### agent2(10.10.0.53)的路由配置

```shell
# for agent2(10.10.0.53)的路由配置
$ brctl show								# 检查主机网桥信息，未绑定具体物理网卡
bridge name	bridge id		STP enabled	interfaces
d-dcos		8000.0242fd744dda	no		
docker0		8000.02426c817dc0	no	
$ cat /proc/sys/net/ipv4/ip_forward			# 检查主机开启了路由转发功能
1
$ iptables -t nat -xvnL			# POSTROUTING存在一条用于endpoint的MASQUERADE转换规则(felix-POSTROUTING)
Chain PREROUTING (policy ACCEPT 4 packets, 240 bytes)
    pkts      bytes target     prot opt in     out     source               destination         
       4      240 felix-PREROUTING  all  --  *      *       0.0.0.0/0            0.0.0.0/0           
   15225   913460 DOCKER     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ADDRTYPE match dst-type LOCAL

Chain INPUT (policy ACCEPT 4 packets, 240 bytes)
    pkts      bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 27 packets, 1780 bytes)
    pkts      bytes target     prot opt in     out     source               destination         
      27     1780 felix-OUTPUT  all  --  *      *       0.0.0.0/0            0.0.0.0/0           
   33536  2206096 DOCKER     all  --  *      *       0.0.0.0/0           !127.0.0.0/8          ADDRTYPE match dst-type LOCAL

Chain POSTROUTING (policy ACCEPT 27 packets, 1780 bytes)
    pkts      bytes target     prot opt in     out     source               destination         
      27     1780 felix-POSTROUTING  all  --  *      *       0.0.0.0/0            0.0.0.0/0           
       0        0 MASQUERADE  all  --  *      !docker0  172.17.0.0/16        0.0.0.0/0           
       0        0 MASQUERADE  all  --  *      *       0.0.0.0/0            0.0.0.0/0            vdir ORIGINAL vmethod MASQ /* Minuteman-IPVS-IPTables-masquerade-rule */
       0        0 MASQUERADE  all  --  *      *       9.0.0.0/8            0.0.0.0/0            match-set overlay dst

Chain DOCKER (2 references)
    pkts      bytes target     prot opt in     out     source               destination         
       0        0 RETURN     all  --  docker0 *       0.0.0.0/0            0.0.0.0/0           

Chain felix-FIP-DNAT (2 references)
    pkts      bytes target     prot opt in     out     source               destination         

Chain felix-FIP-SNAT (1 references)
    pkts      bytes target     prot opt in     out     source               destination         

Chain felix-OUTPUT (1 references)
    pkts      bytes target     prot opt in     out     source               destination         
      27     1780 felix-FIP-DNAT  all  --  *      *       0.0.0.0/0            0.0.0.0/0           

Chain felix-POSTROUTING (1 references)
    pkts      bytes target     prot opt in     out     source               destination         
      27     1780 felix-FIP-SNAT  all  --  *      *       0.0.0.0/0            0.0.0.0/0           

Chain felix-PREROUTING (1 references)
    pkts      bytes target     prot opt in     out     source               destination         
       4      240 felix-FIP-DNAT  all  --  *      *       0.0.0.0/0            0.0.0.0/0          

$ calicoctl get workloadEndpoints -o wide		# 查看任意容器Endpoint网络信息
NODE     ORCHESTRATOR   WORKLOAD     NAME                                                               NETWORKS             NATS   INTERFACE         PROFILES          
agent1   libnetwork     libnetwork   8c8f280268bbd824b5ce6cd261202a1461d1555fec27fb44610d2464714f53c8   192.168.103.67/32           cali8c8f280268b   frontend      
agent2   libnetwork     libnetwork   d38bf8cde470587e3d4db09a4dad97f1897284f211abf7787c8ce05e58cb867d   192.168.230.136/32          calid38bf8cde47   database   

$ ip route show
default via 10.10.0.1 dev ens32 
9.0.0.0/24 via 44.128.0.1 dev vtep1024 
9.0.1.128/25 dev d-dcos  proto kernel  scope link  src 9.0.1.129 
9.0.2.0/24 via 44.128.0.3 dev vtep1024 
9.0.3.0/24 via 44.128.0.4 dev vtep1024 
10.10.0.0/16 dev ens32  proto kernel  scope link  src 10.10.0.53 
44.128.0.0/20 dev vtep1024  proto kernel  scope link  src 44.128.0.2 
169.254.0.0/16 dev ens32  scope link  metric 1002 
172.17.0.0/16 dev docker0  proto kernel  scope link  src 172.17.0.1 
192.168.103.64/26 via 10.10.0.52 dev ens32  proto bird 
192.168.230.128 dev cali82204020f77  scope link 
blackhole 192.168.230.128/26  proto bird 
192.168.230.129 dev calib755e01c895  scope link 
192.168.230.130 dev calib776624c1ff  scope link 
192.168.230.135 dev cali6f6bbb3dbe3  scope link 
192.168.230.136 dev calid38bf8cde47  scope link 
$ ifconfig calid38bf8cde47
calid38bf8cde47: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet6 fe80::d:13ff:fea6:baed  prefixlen 64  scopeid 0x20<link>
        ether 02:0d:13:a6:ba:ed  txqueuelen 0  (Ethernet)
        RX packets 0  bytes 0 (0.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 0  bytes 0 (0.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

#### agent1(10.10.0.52)的路由配置

```shell
$ ip route show
default via 10.10.0.1 dev ens32 
9.0.0.128/25 dev d-dcos  proto kernel  scope link  src 9.0.0.129 
9.0.1.0/24 via 44.128.0.2 dev vtep1024 
9.0.2.0/24 via 44.128.0.3 dev vtep1024 
9.0.3.0/24 via 44.128.0.4 dev vtep1024 
10.10.0.0/16 dev ens32  proto kernel  scope link  src 10.10.0.52 
44.128.0.0/20 dev vtep1024  proto kernel  scope link  src 44.128.0.1 
169.254.0.0/16 dev ens32  scope link  metric 1002 
172.17.0.0/16 dev docker0  proto kernel  scope link  src 172.17.0.1 
192.168.103.64 dev cali2204c714bf1  scope link 
blackhole 192.168.103.64/26  proto bird 
192.168.103.65 dev calid9b53da2254  scope link 
192.168.103.67 dev cali8c8f280268b  scope link 
192.168.230.128/26 via 10.10.0.53 dev ens32  proto bird 
$ ifconfig cali8c8f280268b
cali8c8f280268b: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet6 fe80::dcf5:c9ff:fe3e:c4ba  prefixlen 64  scopeid 0x20<link>
        ether de:f5:c9:3e:c4:ba  txqueuelen 0  (Ethernet)
        RX packets 0  bytes 0 (0.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 0  bytes 0 (0.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

### 容器主机网络配置

#### agent1(10.10.0.52)的容器网络配置

```shell
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.168.103.67  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 15  bytes 1112 (1.0 KiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 21  bytes 1587 (1.5 KiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
$ ip route show
default via 169.254.1.1 dev cali0 
169.254.1.1 dev cali0  scope link
```

#### agent2(10.10.0.53)的容器网络配置

```shell
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.168.230.136  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 35  bytes 2536 (2.4 KiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 30  bytes 2120 (2.0 KiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
$ ip route show
default via 169.254.1.1 dev cali0 
169.254.1.1 dev cali0  scope link 
```

### Calico/node容器路由信息

#### Calico/node(10.10.0.53)路由信息

```shell
# for agent2
$ docker exec -it calico-node /bin/sh
# for agent2(calico/node容器)
$ birdcl -s /var/run/calico/bird.ctl show protocols		# 查看配置的协议
BIRD 1.5.0 ready.
name     proto    table    state  since       info
kernel1  Kernel   master   up     2017-08-21  
device1  Device   master   up     2017-08-21  
direct1  Direct   master   up     2017-08-21  
Mesh_10_10_0_52 BGP      master   up     2017-08-21  Established   
Mesh_10_10_0_51 BGP      master   up     2017-08-21  Established   
static1  Static   master   up     01:44:44 
$ birdcl -s /var/run/calico/bird.ctl show route			# 查看所有的路由
BIRD 1.5.0 ready.
0.0.0.0/0          via 10.10.0.1 on ens32 [kernel1 2017-08-21] * (10)
192.168.103.64/26  via 10.10.0.52 on ens32 [Mesh_10_10_0_52 01:45:40] * (100/0) [i]
9.0.1.128/25       dev d-dcos [direct1 2017-08-21] * (240)
9.0.0.0/24         via 44.128.0.1 on vtep1024 [kernel1 2017-08-21] * (10)
9.0.3.0/24         via 44.128.0.4 on vtep1024 [kernel1 2017-08-21] * (10)
9.0.2.0/24         via 44.128.0.3 on vtep1024 [kernel1 2017-08-21] * (10)
10.10.0.0/16       dev ens32 [direct1 2017-08-21] * (240)
44.128.0.0/20      dev vtep1024 [direct1 2017-08-21] * (240)
169.254.0.0/16     dev ens32 [kernel1 2017-08-21] * (10)
198.51.100.3/32    dev spartan [direct1 2017-08-21] * (240)
198.51.100.2/32    dev spartan [direct1 2017-08-21] * (240)
198.51.100.1/32    dev spartan [direct1 2017-08-21] * (240)
192.168.230.129/32 dev calib755e01c895 [kernel1 01:44:44] * (10)
192.168.230.128/26 blackhole [static1 01:44:44] * (200)
192.168.230.128/32 dev cali82204020f77 [kernel1 01:44:44] * (10)
192.168.230.130/32 dev calib776624c1ff [kernel1 01:44:46] * (10)
192.168.230.135/32 dev cali6f6bbb3dbe3 [kernel1 07:18:03] * (10)
192.168.230.137/32 dev cali3a8210d3181 [kernel1 08:46:48] * (10)
192.168.230.136/32 dev calid38bf8cde47 [kernel1 07:18:18] * (10)
192.168.230.138/32 dev cali6d8f7a262d1 [kernel1 08:47:06] * (10)
172.17.0.0/16      dev docker0 [direct1 2017-08-21] * (240)
```

#### Calico/node(10.10.0.52)路由信息

```shell
# for agent1
$ docker exec -it calico-node /bin/sh
# for agent1(calico/node容器)
$ birdcl -s /var/run/calico/bird.ctl show protocols
BIRD 1.5.0 ready.
name     proto    table    state  since       info
kernel1  Kernel   master   up     2017-08-21  
device1  Device   master   up     2017-08-21  
direct1  Direct   master   up     2017-08-21  
Mesh_10_10_0_53 BGP      master   up     2017-08-21  Established   
Mesh_10_10_0_51 BGP      master   up     2017-08-21  Established   
static1  Static   master   up     01:45:41    
$ birdcl -s /var/run/calico/bird.ctl show route
BIRD 1.5.0 ready.
0.0.0.0/0          via 10.10.0.1 on ens32 [kernel1 2017-08-21] * (10)
192.168.103.65/32  dev calid9b53da2254 [kernel1 01:48:04] * (10)
192.168.103.64/26  blackhole [static1 01:45:40] * (200)
192.168.103.64/32  dev cali2204c714bf1 [kernel1 01:45:40] * (10)
9.0.1.0/24         via 44.128.0.2 on vtep1024 [kernel1 2017-08-21] * (10)
9.0.0.128/25       dev d-dcos [direct1 2017-08-21] * (240)
9.0.3.0/24         via 44.128.0.4 on vtep1024 [kernel1 2017-08-21] * (10)
9.0.2.0/24         via 44.128.0.3 on vtep1024 [kernel1 2017-08-21] * (10)
192.168.103.67/32  dev cali8c8f280268b [kernel1 07:18:31] * (10)
10.10.0.0/16       dev ens32 [direct1 2017-08-21] * (240)
44.128.0.0/20      dev vtep1024 [direct1 2017-08-21] * (240)
169.254.0.0/16     dev ens32 [kernel1 2017-08-21] * (10)
198.51.100.3/32    dev spartan [direct1 2017-08-21] * (240)
198.51.100.2/32    dev spartan [direct1 2017-08-21] * (240)
198.51.100.1/32    dev spartan [direct1 2017-08-21] * (240)
192.168.230.128/26 via 10.10.0.53 on ens32 [Mesh_10_10_0_53 01:44:42] * (100/0) [i]
172.17.0.0/16      dev docker0 [direct1 2017-08-21] * (240)
```

## 使用Calico Profiles测试网络

> 默认的profile只允许相同网络间的访问，不允许不同网络间的访问

### 创建网络

```shell
# for agent1
$ docker network create --driver calico --ipam-driver calico-ipam net1
$ docker network create --driver calico --ipam-driver calico-ipam net2
$ docker network create --driver calico --ipam-driver calico-ipam net3
# 创建网络时，可使用--subnet a.b.c.d/xx指定地址池
$ docker network ls
NETWORK ID          NAME                DRIVER              SCOPE
c9e5add46f67        bridge              bridge              local
c2c74a705e32        dcos                bridge              local
08e312c88fca        host                host                local
3ecb7b58f51e        net1                calico              global
6643ae65fe17        net2                calico              global
7d4b9f7a897a        net3                calico              global
9bb0312db8b4        none                null                local
```

### 创建测试容器

```shell
# for agent1
$ docker run --net net1 --name workload-A -tid busybox
$ docker run --net net2 --name workload-B -tid busybox
$ docker run --net net1 --name workload-C -tid busybox

# for agent2
$ docker run --net net3 --name workload-D -tid busybox
$ docker run --net net1 --name workload-E -tid busybox
```

### 测试网络连通性

```shell
# 相同网络可使用容器名方式
$ docker exec workload-A ping -c 4 workload-C.net1
$ docker exec workload-A ping -c 4 workload-E.net1

# 不同网络同agent使用IP地址方式
$ docker exec workload-A ping -c 2  `docker inspect --format "{{ .NetworkSettings.Networks.net2.IPAddress }}" workload-B`

# 不同agent使用IP地址方式
# for agent2
$ docker exec workload-A ping -c 2  `docker inspect --format "{{ .NetworkSettings.Networks.net3.IPAddress }}" workload-D`
# for agent1
$ docker exec workload-A ping -c 2 <IP address of D>
```

## 使用Calico Profiles和Policy测试网络

> 默认的profile只允许相同网络间的访问，不允许不同网络间的访问。有两个方式修改网络策略。
>
> 1. 修改profile策略规则，但会影响全局容器网络
>
> 2. 为profile指定标签，基于策略做全局选择，网络创建时指定标签
>
> 演示示例：
>
> 1. Frontend容器只能访问Database容器的TCP(3306)端口
> 2. Database容器与Database容器群之间，不受限制

### 直接使用profile的策略方式

#### 创建Docker网络

```shell
$ docker network create --driver calico --ipam-driver calico-ipam database
$ docker network create --driver calico --ipam-driver calico-ipam frontend
$ docker network ls
NETWORK ID          NAME                DRIVER              SCOPE
c9e5add46f67        bridge              bridge              local
07c350bb8054        database            calico              global
c2c74a705e32        dcos                bridge              local
eef422c38c32        frontend            calico              global
```

#### 创建profiles

> database网络指定profile为database;frontend网络指定profile为frontend
>
> 所有database网络的容器，共用role = database的profile;所有frontend容器共用role = frontend的profile
>
> database的profile作用于ingress和egrees两端策略
>
> 1. ingress方向，只允许从所有frontend容器过来的tcp端口为3306流量
> 2. ingress和egress方向，运行所有database容器的出入流量
>
> frontend的profile只应用于egress方向，允许所有到database所有容器的3306端口的tcp流量

```shell
# 创建profile
$ cat << EOF | calicoctl apply -f -
- apiVersion: v1
  kind: profile
  metadata:
    name: database
    labels:
      role: database
  spec:
    ingress:
    - action: allow
      protocol: tcp
      source:
        selector: role == 'frontend'
      destination:
        ports:
        -  3306
    - action: allow
      source:
        selector: role == 'database'
    egress:
    - action: allow
      destination:
        selector: role == 'database'
- apiVersion: v1
  kind: profile
  metadata:
    name: frontend
    labels:
      role: frontend
  spec:
    egress:
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'database'
        ports:
        -  3306
EOF
$ calicoctl get profile -o yaml
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: database
    name: database
  spec:
    egress:
    - action: allow
      destination:
        selector: role == 'database'
      source: {}
    ingress:
    - action: allow
      destination:
        ports:
        - 3306
      protocol: tcp
      source:
        selector: role == 'frontend'
    - action: allow
      destination: {}
      source:
        selector: role == 'database'
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: frontend
    name: frontend
  spec:
    egress:
    - action: allow
      destination:
        ports:
        - 3306
        selector: role == 'database'
      protocol: tcp
      source: {}
```

#### 创建测试Dockerfile

```shell
# for agent1
$ vi Dockerfile
FROM centos:latest
RUN yum -y update && yum -y install telnet nmap-ncat net-tools iproute
$ docker build -t frontend:0.1 .
$ docker images
$ docker run -it --name=frontend1 --net=frontend frontend:0.1 /bin/bash

# for agent2
$ vi Dockerfile
FROM centos:latest
RUN yum -y update && yum -y install telnet nmap-ncat net-tools iproute
$ docker build -t database:0.1 .
$ docker images
$ docker run -it --name=database1 --net=database database:0.1 /bin/bash
```

#### 测试网络连通性

> database1监听3306端口，frontend1连接database1的3306端口，并输入dd，database1能正常看到回显
>
> database1监听3307端口，frontend1连接database1的3307端口，并输入dd，frontend1显示连接超时

```shell
# for database1
$ nc -l 3306
dd
dd
dd
$ nc -l 3307
database2

# for frontend1
$ nc 192.168.230.133 3306
dd
dd
dd
$ nc 192.168.230.133 3307
dd
Ncat: Connection timed out.

# for database2
$ nc 192.168.230.133 3307
tddd
dafasdf
adfasdfasd
database2
```

### 通过标签选择的策略方式

#### 创建dockers网络

```shell
$ docker network create --driver calico --ipam-driver calico-ipam database
$ docker network create --driver calico --ipam-driver calico-ipam frontend
$ docker network ls
NETWORK ID          NAME                DRIVER              SCOPE
b0c9a894816b        bridge              bridge              local
07c350bb8054        database            calico              global
c89cc8cae9f1        dcos                bridge              local
eef422c38c32        frontend            calico              global
```

#### 创建profiles

```shell
$ cat << EOF | calicoctl apply -f -
- apiVersion: v1
  kind: profile
  metadata:
    name: database
    labels:
      role: database
- apiVersion: v1
  kind: profile
  metadata:
    name: frontend
    labels:
      role: frontend
EOF
$ calicoctl get profile -o yaml
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: database
    name: database
  spec: {}
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: frontend
    name: frontend
  spec: {}
```

#### 创建policy

```shell
$ cat << EOF | calicoctl create -f -
- apiVersion: v1
  kind: policy
  metadata:
    name: database
  spec:
    order: 0
    selector: role == 'database'
    ingress:
    - action: allow
      protocol: tcp
      source:
        selector: role == 'frontend'
      destination:
        ports:
        -  3306
    - action: allow
      source:
        selector: role == 'database'
    egress:
    - action: allow
      destination:
        selector: role == 'database'
- apiVersion: v1
  kind: policy
  metadata:
    name: frontend
  spec:
    order: 0
    selector: role == 'frontend'
    egress:
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'database'
        ports:
        -  3306
EOF
$ calicoctl get policy -o yaml
- apiVersion: v1
  kind: policy
  metadata:
    name: database
  spec:
    egress:
    - action: allow
      destination:
        selector: role == 'database'
      source: {}
    ingress:
    - action: allow
      destination:
        ports:
        - 3306
      protocol: tcp
      source:
        selector: role == 'frontend'
    - action: allow
      destination: {}
      source:
        selector: role == 'database'
    order: 0
    selector: role == 'database'
- apiVersion: v1
  kind: policy
  metadata:
    name: frontend
  spec:
    egress:
    - action: allow
      destination:
        ports:
        - 3306
        selector: role == 'database'
      protocol: tcp
      source: {}
    order: 0
    selector: role == 'frontend'
```

#### 测试网络连通性

```shell
# for database2
$ nc -l 3306
frontend1
database2
# for frontend1
$ nc 192.168.230.136 3306
frontend1
# for database1
$ nc 192.168.230.136 3306
database2
```

## 使用Docker Labels和Calico Policy测试网络

>需要在calicoctl node run时，指定--use-docker-networking-container-labels参数
>
>演示示例：
>
>1. Frontend容器只能访问Database容器的TCP(3306)端口
>2. Database容器与Database容器群之间，不受限制

#### 创建docker网络

```shell
$ docker network create --driver calico --ipam-driver calico-ipam net1
```

#### 创建Labels

```shell
$ docker run --label org.projectcalico.label.role=frontend --net net1 --name frontend-A -tid busybox
$ docker run --label org.projectcalico.label.role=database --net net1 --name database-A -tid busybox
```

#### 创建policy

```shell
$ cat << EOF | calicoctl create -f -
- apiVersion: v1
  kind: policy
  metadata:
    name: database
  spec:
    order: 0
    selector: role == 'database'
    ingress:
    - action: allow
      protocol: tcp
      source:
        selector: role == 'frontend'
      destination:
        ports:
        -  3306
    - action: allow
      source:
        selector: role == 'database'
    egress:
    - action: allow
      destination:
        selector: role == 'database'
- apiVersion: v1
  kind: policy
  metadata:
    name: frontend
  spec:
    order: 0
    selector: role == 'frontend'
    egress:
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'database'
        ports:
        -  3306
EOF
```

## 容器上网及隔离方案实践

> 方案需求：
>
> web: 暴露 80 和 443 端口，允许访问外网及办公网络(10.10.0.x)
>
> app: 允许 web 访问，允许访问内网(10.10.0.x)
>
> mysqldb: 允许 app访问 3306 端口，允许访问内网(10.10.0.x)
>
> 除此之外，禁止所有跨服务访问

### 创建地址池(agent2)

```shell
$ cat << EOF | calicoctl create -f -
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.11.0.0/16
  spec:
    nat-outgoing: true		# 默认使用host主机的IP地址上网
    disabled: false
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.12.0.0/16
  spec:
    nat-outgoing: true
    disabled: false
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.13.0.0/16
  spec:
    nat-outgoing: true
    disabled: false
EOF
$ calicoctl get ipPool -o yaml
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.11.0.0/16
  spec:
    nat-outgoing: true
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.12.0.0/16
  spec:
    nat-outgoing: true
- apiVersion: v1
  kind: ipPool
  metadata:
    cidr: 172.13.0.0/16
  spec:
    nat-outgoing: true
```

### 创建docker网络(agent2)

```shell
$ docker network create --driver calico --ipam-driver calico-ipam --subnet=172.11.0.0/16 web
$ docker network create --driver calico --ipam-driver calico-ipam --subnet=172.12.0.0/16 mysqldb
$ docker network create --driver calico --ipam-driver calico-ipam --subnet=172.13.0.0/16 app

$ docker network ls | grep -E "app|web|mysqldb"
c566b313c81d        app                 calico              global
5a14e6223e0b        mysqldb             calico              global
c2bce9543786        web                 calico              global
```

### 创建web和app容器(agent1)

> 目前web1只能有web网络内的容器通讯，app1也是。

```shell
$ vi Dockerfile
FROM centos:latest
RUN yum -y update && yum -y install telnet nmap-ncat net-tools iproute
$ docker build -t web:0.1 .
$ docker build -t app:0.1 .
$ docker images
$ docker run -it --name=web1 --net=web web:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.11.103.64  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 8  bytes 648 (648.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 8  bytes 648 (648.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
$ ping www.baidu.com
PING www.a.shifen.com (14.215.177.37) 56(84) bytes of data.
64 bytes from 14.215.177.37 (14.215.177.37): icmp_seq=1 ttl=53 time=28.0 ms
64 bytes from 14.215.177.37 (14.215.177.37): icmp_seq=2 ttl=53 time=27.8 ms
^C
--- www.a.shifen.com ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 27.802/27.936/28.070/0.134 ms
$ ping 10.10.0.1
PING 10.10.0.1 (10.10.0.1) 56(84) bytes of data.
64 bytes from 10.10.0.1: icmp_seq=1 ttl=63 time=0.534 ms

$ docker run -it --name=web2 --net=web web:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.11.103.65  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 8  bytes 648 (648.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 8  bytes 648 (648.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
$ docker run -it --name=app1 --net=app app:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.13.103.64  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 6  bytes 508 (508.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 6  bytes 508 (508.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
$ ping www.baidu.com
PING www.a.shifen.com (14.215.177.38) 56(84) bytes of data.
64 bytes from 14.215.177.38 (14.215.177.38): icmp_seq=1 ttl=53 time=22.3 ms
^C
--- www.a.shifen.com ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 22.332/22.332/22.332/0.000 ms
$ ping 10.10.0.1
PING 10.10.0.1 (10.10.0.1) 56(84) bytes of data.
64 bytes from 10.10.0.1: icmp_seq=1 ttl=63 time=0.325 ms
^C
--- 10.10.0.1 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
$ docker run -it --name=app2 --net=app app:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.13.103.65  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 6  bytes 508 (508.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 6  bytes 508 (508.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

### 创建mysqldb容器(agent2)

> 目前mysqldb1容器，只能与mysqldb网络内的容器通讯

```shell
$ vi Dockerfile
FROM centos:latest
RUN yum -y update && yum -y install telnet nmap-ncat net-tools iproute
$ docker build -t mysqldb:0.1 .
$ docker images
$ docker run -it --name=mysql1 --net=mysqldb mysqldb:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.12.230.128  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 8  bytes 648 (648.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 8  bytes 648 (648.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

$ docker run -it --name=mysql2 --net=mysqldb mysqldb:0.1 /bin/bash
$ ifconfig
cali0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 172.12.230.129  netmask 255.255.255.255  broadcast 0.0.0.0
        inet6 fe80::ecee:eeff:feee:eeee  prefixlen 64  scopeid 0x20<link>
        ether ee:ee:ee:ee:ee:ee  txqueuelen 0  (Ethernet)
        RX packets 8  bytes 648 (648.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 8  bytes 648 (648.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
```

### 创建profiles

```shell
$ cat << EOF | calicoctl apply -f -
- apiVersion: v1
  kind: profile
  metadata:
    name: web
    labels:
      role: web
- apiVersion: v1
  kind: profile
  metadata:
    name: app
    labels:
      role: app
- apiVersion: v1
  kind: profile
  metadata:
    name: mysqldb
    labels:
      role: mysqldb
EOF
$ calicoctl get profile web -o yaml 
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: web
    name: web
  spec: {}
$ calicoctl get profile app -o yaml 
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: app
    name: app
  spec: {}
$ calicoctl get profile mysqldb -o yaml 
- apiVersion: v1
  kind: profile
  metadata:
    labels:
      role: mysqldb
    name: mysqldb
  spec: {}
```

### 创建policys

```shell
$ cat << EOF | calicoctl create -f -
- apiVersion: v1
  kind: policy
  metadata:
    name: mysqldb
  spec:
    order: 0
    selector: role == 'mysqldb'
    ingress:
    - action: allow
      protocol: tcp
      source:
        selector: role == 'app'
      destination:
        ports:
        - 3306
    - action: allow
      protocol: icmp
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      source:
        selector: role == 'mysqldb'
    egress:
    - action: allow
      destination:
        selector: role == 'mysqldb'
    - action: allow
      destination:
        nets:
        - 10.10.0.0/16
    - action: allow
      protocol: icmp
      destination: 
        selector: role in { 'web', 'app' }
    - action: deny    
- apiVersion: v1
  kind: policy
  metadata:
    name: app
  spec:
    order: 0
    selector: role == 'app'
    ingress:
    - action: allow
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    egress:
    - action: allow
      destination:
        selector: role in { 'app', 'web' }
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'mysqldb'
        ports:
        -  3306
    - action: allow
      destination:
        nets:
        - 10.10.0.0/16
    - action: allow
      protocol: icmp
      destination:
        selector: role == 'mysqldb'
    - action: deny
- apiVersion: v1
  kind: policy
  metadata:
    name: web
  spec:
    order: 0
    selector: role == 'web'
    ingress:
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'web'
        ports:
        - 80
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'web'
        ports:
        - 443
    - action: allow
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    - action: allow
      source: 
        selector: role in { 'web', 'app' }
    egress:
    - action: allow
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      protocol: icmp
      destination:
        selector: role == 'mysqldb'
    - action: allow
EOF
$ calicoctl get policy app -o yaml
- apiVersion: v1
  kind: policy
  metadata:
    name: app
  spec:
    egress:
    - action: allow
      destination:
        selector: role in { 'app', 'web' }
      source: {}
    - action: allow
      destination:
        ports:
        - 3306
        selector: role == 'mysqldb'
      protocol: tcp
      source: {}
    - action: allow
      destination:
        nets:
        - 10.10.0.0/16
      source: {}
    - action: allow
      destination:
        selector: role == 'mysqldb'
      protocol: icmp
      source: {}
    ingress:
    - action: allow
      destination: {}
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      destination: {}
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    order: 0
    selector: role == 'app'
$ calicoctl get policy web -o yaml
- apiVersion: v1
  kind: policy
  metadata:
    name: web
  spec:
    egress:
    - action: allow
      destination: {}
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      destination:
        selector: role == 'mysqldb'
      protocol: icmp
      source: {}
    - action: allow
      destination: {}
      source: {}
    ingress:
    - action: allow
      destination:
        ports:
        - 80
        selector: role == 'web'
      protocol: tcp
      source: {}
    - action: allow
      destination:
        ports:
        - 443
        selector: role == 'web'
      protocol: tcp
      source: {}
    - action: allow
      destination: {}
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    - action: allow
      destination: {}
      source:
        selector: role in { 'web', 'app' }
    order: 0
    selector: role == 'web'
$ calicoctl get policy mysqldb -o yaml
- apiVersion: v1
  kind: policy
  metadata:
    name: mysqldb
  spec:
    egress:
    - action: allow
      destination:
        selector: role == 'mysqldb'
      source: {}
    - action: allow
      destination:
        nets:
        - 10.10.0.0/16
      source: {}
    - action: allow
      destination:
        selector: role in { 'web', 'app' }
      protocol: icmp
      source: {}
    ingress:
    - action: allow
      destination:
        ports:
        - 3306
      protocol: tcp
      source:
        selector: role == 'app'
    - action: allow
      destination: {}
      protocol: icmp
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      destination: {}
      source:
        selector: role == 'mysqldb'
    order: 0
    selector: role == 'mysqldb'
```

### 优化policys

```shell
$ cat << EOF | calicoctl replace -f -
- apiVersion: v1
  kind: policy
  metadata:
    name: mysqldb
  spec:
    order: 0
    selector: role == 'mysqldb'
    ingress:
    - action: allow
      protocol: tcp
      source:
        selector: role == 'app'
      destination:
        ports:
        - 3306
    - action: allow
      protocol: icmp
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      source:
        selector: role == 'mysqldb'
    - action: deny
    egress:
    - action: allow
- apiVersion: v1
  kind: policy
  metadata:
    name: app
  spec:
    order: 0
    selector: role == 'app'
    ingress:
    - action: allow
      source:
        selector: role in { 'web', 'app' }
    - action: allow
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    - action: deny
    egress:
    - action: allow
- apiVersion: v1
  kind: policy
  metadata:
    name: web
  spec:
    order: 0
    selector: role == 'web'
    ingress:
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'web'
        ports:
        - 80
    - action: allow
      protocol: tcp
      destination:
        selector: role == 'web'
        ports:
        - 443
    - action: allow
      protocol: icmp
      source:
        selector: role == 'mysqldb'
    - action: allow
      source: 
        selector: role in { 'web', 'app' }
    - action: deny
    egress:
    - action: allow
EOF
```

### 测试网络连通性

```shell
# for web1
$ nc -l 80
# for web2
$ nc -l 443

# for mysqldb1
$ nc -l 3306
```

## Calicoctl常用命令

```shell
# 查看bgp全网互联状态
$ calicoctl config get nodeTonodeMesh
on

# 查看日志级别状态
$ calicoctl config get logLevel
info

# 查看bgp自治区号
$ calicoctl config get asNumber
64511

# 查看ipip状态
$ calicoctl config get ipip
off

# 查看bgpPeer
$ calicoctl get bgpPeer
SCOPE   PEERIP   NODE   ASN   

# 查看ipPool池
$ calicoctl get ipPool
CIDR                       
192.168.0.0/16             
fd80:24e2:f998:72d6::/64   

# 查看workloadEndpoint
$ calicoctl get workloadEndpoint
NODE     ORCHESTRATOR   WORKLOAD     NAME                                                               
agent1   libnetwork     libnetwork   2204c714bf1c238fa59b700ed35a114aaaec70debf50e9e6fbad325cf930bb4f   
agent1   libnetwork     libnetwork   d9b53da225402b88bf461d11fc6d53b13c4aa3fe10f0be12011885139cf5394e   
agent2   libnetwork     libnetwork   82204020f7710f58d91271b5681b142fd56d336a14590df528a6c9d6c4dce984   
agent2   libnetwork     libnetwork   b755e01c895ae5599279f698033d9ddf2d6284e9cb3df76ae938cacdd9168d7f   
agent2   libnetwork     libnetwork   b776624c1ff86e9f7f2aac427e3cd1aad73d6ad5332725a07d5c4d1c50208f0d 

# 查看workloadEndpoints的所有信息
$ calicoctl get workloadEndpoints -o wide
NODE     ORCHESTRATOR   WORKLOAD     NAME                                                               NETWORKS             NATS   INTERFACE         PROFILES   
agent1   libnetwork     libnetwork   2204c714bf1c238fa59b700ed35a114aaaec70debf50e9e6fbad325cf930bb4f   192.168.103.64/32           cali2204c714bf1   net3       
agent1   libnetwork     libnetwork   d9b53da225402b88bf461d11fc6d53b13c4aa3fe10f0be12011885139cf5394e   192.168.103.65/32           calid9b53da2254   net1       
agent2   libnetwork     libnetwork   82204020f7710f58d91271b5681b142fd56d336a14590df528a6c9d6c4dce984   192.168.230.128/32          cali82204020f77   net1       
agent2   libnetwork     libnetwork   b755e01c895ae5599279f698033d9ddf2d6284e9cb3df76ae938cacdd9168d7f   192.168.230.129/32          calib755e01c895   net2       
agent2   libnetwork     libnetwork   b776624c1ff86e9f7f2aac427e3cd1aad73d6ad5332725a07d5c4d1c50208f0d   192.168.230.130/32          calib776624c1ff   net1 

# 查看profile配置信息
$ calicoctl get profile --output yaml
- apiVersion: v1
  kind: profile
  metadata:
    name: net1
    tags:
    - net1
  spec:
    egress:
    - action: allow
      destination: {}
      source: {}
    ingress:
    - action: allow
      destination: {}
      source:
        tag: net1
```



## DCOS相关知识

### 名称解释

| 名词                  | 解释说明                                     |
| ------------------- | ---------------------------------------- |
| endpoint            | 接入到calico网络中的网卡称为endpoint                |
| workloadEndpoint    | 虚拟机、容器使用的endpoint                        |
| hostEndpoints       | 物理机(node)的地址                             |
| felix               | 部署在每个node上的agent，负责更新dataplane，设置路由、IPtables等 |
| plugin              | 上层应用(k8s/mesos/openstack等)使用plugin与calico绑定 |
| etcd                | calico的数据存储与变动通知                         |
| bird                | 部署在每个node上的bgp client                    |
| BGP Route Reflector | 可选，用于支持更大规模的网络                           |
| AS                  | 网络自治系统，通过BGP协议与其它AS网络交换路由信息              |
| ibgp                | AS内部的BGP Speaker，与同一个AS内部的ibgp、ebgp交换路由信息 |
| ebgp                | AS边界的BGP Speaker，与同一个AS内部的ibgp、其它AS的ebgp交换路由信息 |

### 目录说明

| Folder                                | Description    |
| ------------------------------------- | -------------- |
| /opt/mesosphere                       | DC/OS二进制文件     |
| /etc/systemd/system/dcos.target.wants | 系统启动项          |
| /etc/systemd/system/dcos.<units>      | 同上             |
| /var/lib/dcos/exhibitor/zookeeper     | 存放ZooKeeper的数据 |
| /var/lib/docker                       | 存放Docker的数据    |
| /var/lib/dcos                         | 存放DS/OS的数据     |
| /var/lib/mesos                        | 存放Mesos的数据     |

### 角色说明

| Nodes        | Description                              |
| :----------- | :--------------------------------------- |
| Master nodes | 1.Master个数需要符合奇数(如1,3,5);2.负责整个集群的管理，主要服务有Mesos replicated log、Zookeeper3.随机IO非常多，建议使用SSD或RAID controllers with a BBU或   RAID controller cache configured in writeback mode |
| Agent nodes  | 1. 任务执行器                                 |
| Marathon     | 服务发现和负载均衡                                |
| ZooKeeper    | 统一命名服务、状态同步服务、集群管理、分布式应用配置项的管理等          |

# Kvm安装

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

> $virtsh edit master		#把autoport修改为no
>
> <graphics type='vnc' port='5921' autoport='no' listen='0.0.0.0'>
>   <listen type='address' address='0.0.0.0'/>
> </graphics>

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

> A:#复制虚拟机相关文件过去

```shell
$ virt-clone -o master -n master1 -f /data/kvm/master1.qcow2
$ scp master1.qcow2 root@172.18.0.5:/data/kvm/
$ scp /etc/libvirt/qemu/master1.xml root@172.18.0.5:/etc/libvirt/qemu/
```

> B:激活虚拟机

```shell
$ virsh define /etc/libvirt/qemu/master1.xml
```

## 问题汇总

```shell
$ virsh start master
error: Failed to start domain master
error: unsupported configuration: Unable to find security driver for model selinux
```

>解决方法：
>a.删除如下字段
>  <seclabel type='dynamic' model='selinux' relabel='yes'/>
>  <seclabel type='dynamic' model='dac' relabel='yes'/>
>b.激活虚拟机
>  virsh define /etc/libvirt/qemu/master.xml

# 参考文档

>https://devops.profitbricks.com/tutorials/deploy-a-multi-node-kubernetes-cluster-on-centos-7/
>
>http://www.tothenew.com/blog/how-to-install-kubernetes-on-centos/
>
>https://kubernetes.io/docs/getting-started-guides/centos/centos_manual_config/

## K8s安装

```shell
# 先安装docker和kvm
$ curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64 && chmod +x minikube && sudo cp minikube /usr/local/bin/ && rm minikube

$ curl -Lo kubectl https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl && chmod +x kubectl && sudo cp kubectl /usr/local/bin/ && rm kubectl

$ curl -LO https://storage.googleapis.com/minikube/releases/latest/docker-machine-driver-kvm2 \
  && sudo install docker-machine-driver-kvm2 /usr/local/bin/
  
$ minikube start --vm-driver kvm2
```

