# Ubuntu Server笔记

## 基础配置

### 网络配置

```shell
$ sudo vim /etc/netplan/50-cloud-init.yaml
network:
    ethernets:
        enp4s0:
            dhcp4: no
            addresses: [10.0.0.5/16]
            gateway4: 10.0.0.1
            nameservers:
                    addresses: [10.0.0.1]
    version: 2
$ sudo netplan apply
$ sudo netplan --debug apply
```

### docker配置

#### btrfs驱动

```shell
$ apt install btrfs-progs	# btrfs驱动
$ modprobe btrfs
$ sudo cat /proc/filesystems | grep btrfs	# 检查驱动是否被内核支持
```

#### docker安装和配置

```shell
$ curl https://releases.rancher.com/install-docker/18.09.sh | sh
$ sudo docker info | grep btrfs

# 修改默认目录
$ sudo systemctl stop docker.service
$ sudo mv /var/lib/docker /data/docker
$ sudo ln -s /data/docker /var/lib/docker

# 修改镜像仓库等参数
$ vi /etc/docker/daemon.json 
{
"registry-mirrors": ["https://registry.docker-cn.com"],
"insecure-registries":["registry.registry:5000"]
}
$ sudo systemctl start docker.service
```

### microk8s使用

#### 安装

```shell
$ snap info microk8s	# 查看microk8s安装信息
$ sudo snap install microk8s --classic
$ sudo snap alias microk8s.kubectl kubectl
$ source <(microk8s.kubectl completion bash)
```

#### 配置使用

```shell
$ microk8s.status		# 查看k8s状态插件
$ microk8s.enable dns dashboard		# 启动插件
$ microk8s.stop			# 停止
$ microk8s.start		# 启动

$ kubectl cluster-info				# 查看集群信息
$ kubectl get nodes -o wide			# 查看nodes信息
$ kubectl get services				# 查看services信息
$ kubectl get deployments			# 查看deployments信息
$ kubectl get pods					# 查看pod信息

$ echo "--allow-privileged=true" >> /var/snap/microk8s/current/args/kubelet
$ echo "--allow-privileged=true" >> /var/snap/microk8s/current/args/kube-apiserver
$ systemctl restart snap.microk8s.daemon-kubelet.service
$ systemctl restart snap.microk8s.daemon-apiserver.service
```



