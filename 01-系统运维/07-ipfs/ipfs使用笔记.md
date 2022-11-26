# ipfs使用笔记

## 1. 快速入门

### 1.1 安装

```bash
sudo snap install ipfs

wget https://dist.ipfs.io/go-ipfs/v0.8.0/go-ipfs_v0.8.0_linux-amd64.tar.gz
tar -xvzf go-ipfs_v0.8.0_linux-amd64.tar.gz
cd go-ipfs
sudo bash install.sh

ipfs --version
```

### 1.2 使用

> [ipfs-cli](https://docs.ipfs.io/reference/cli/#ipfs)

```bash
# 初始化存储库
ipfs init

# 查看文件
ipfs cat /ipfs/QmQPeNsJPyVWPFDVHb77w8G42Fvo15z4bG2X8D2GhfbSXc/readme

# 查看配置
ipfs config show

# 后台运行
ipfs daemon

# 查看peers信息
ipfs swarm peers

# 修改config
vim ~/.ipfs/config
```

### 1.3 systemd

> [](https://wiki.archlinux.org/title/Systemd_(%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87)/User_(%E7%AE%80%E4%BD%93%E4%B8%AD%E6%96%87))

#### 1.3.1 ipfs.service

```bash
vim ~/.config/systemd/user/ipfs.service
[Unit]
Description=InterPlanetary File System (IPFS) daemon
Documentation=https://docs.ipfs.io/
After=network.target

[Service]
MemorySwapMax=0
TimeoutStartSec=infinity
Type=notify
ExecStart=/usr/local/bin/ipfs daemon --init --migrate
Restart=on-failure
KillSignal=SIGINT

[Install]
WantedBy=default.target
```

#### 1.3.2 启动

```bash
systemctl --user daemon-reload

# enable starting the daemon at boot
systemctl --user enable ipfs

# start the daemon
systemctl --user start ipfs

# stop the daemon
systemctl --user stop ipfs

# get status of the daemon
systemctl --user status ipfs

# disable starting the daemon at boot
systemctl --user disable ipfs
```

## 2. 本地集群(docker)

### 2.1 安装

> 需要安装 `docker`和 `docker-compose`

```bash
# 下载ipfs-cluster集群工具
wget https://dist.ipfs.io/ipfs-cluster-ctl/v0.13.1/ipfs-cluster-ctl_v0.13.1_linux-amd64.tar.gz
tar zxvf ipfs-cluster-ctl_v0.13.1_linux-amd64.tar.gz

# 下载集群docker-compose
wget https://raw.githubusercontent.com/ipfs/ipfs-cluster/master/docker-compose.yml

docker-compose up -d
```

### 2.2 使用

```bash
# 查看ipfs集群peers
./ipfs-cluster-ctl peers ls

# 添加文件到集群
wget https://upload.wikimedia.org/wikipedia/commons/6/63/Neptune_-_Voyager_2_%2829347980845%29_flatten_crop.jpg
./ipfs-cluster-ctl add Neptune_-_Voyager_2_\(29347980845\)_flatten_crop.jpg

# 查看文件状态
./ipfs-cluster-ctl status QmdzvHZt6QRJzySuVzURUvKCUzrgGwksvrsnqTryqxD4yn
```

## 3. 手动配置集群

### 3.1 go-ipfs

> 参考上面的操作即可

### 3.2 ipfs-cluster-service

#### 3.1.1 peerA

```bash
# 初始化
./ipfs-cluster-service init --consensus raft
# 启动
./ipfs-cluster-service --loglevel info,cluster:debug,pintracker:debug daemon
```

#### 3.1.2 peerB

> `peerA`和 `peerB`的 `~/.ipfs-cluster/service.json`的 `secret` 字段需要保持一致

```bash
# 初始化
./ipfs-cluster-service init --consensus raft
# 启动
./ipfs-cluster-service --loglevel info,cluster:debug,pintracker:debug daemon --bootstrap /ip4/10.0.0.4/tcp/9096/p2p/12D3KooWHMXJVw9DPvbeUGcSA9o2bPd1R1tiS5RseJGgoQF1eVTC
```

### 3.3 ipfs-cluster-ctl

#### 3.3.1 基础命令

```bash
# 当前peer信息
./ipfs-cluster-ctl id

# 查看集群peers信息
./ipfs-cluster-ctl peers ls

# 移除集群peer
./ipfs-cluster-ctl peers rm <peerid>

# 集群ping检查
./ipfs-cluster-ctl health metrics ping
```

#### 3.3.2 常用命令

```bash
ipfs-cluster-ctl id                                                       # show cluster peer and ipfs daemon information
ipfs-cluster-ctl peers ls                                                 # list cluster peers
ipfs-cluster-ctl peers rm <peerid>                                        # remove a cluster peer
ipfs-cluster-ctl add myfile.txt http://domain.com/file.txt                # adds content to the cluster
ipfs-cluster-ctl pin add Qma4Lid2T1F68E3Xa3CpE6vVJDLwxXLD8RfiB9g1Tmqp58   # pins a CID in the cluster
ipfs-cluster-ctl pin rm Qma4Lid2T1F68E3Xa3CpE6vVJDLwxXLD8RfiB9g1Tmqp58    # unpins a CID from the clustre
ipfs-cluster-ctl pin ls [CID]                                             # list tracked CIDs (shared state)
ipfs-cluster-ctl status [CID]                                             # list current status of tracked CIDs (local state)
ipfs-cluster-ctl sync Qma4Lid2T1F68E3Xa3CpE6vVJDLwxXLD8RfiB9g1Tmqp58      # re-sync seen status against status reported by the IPFS daemon
ipfs-cluster-ctl recover Qma4Lid2T1F68E3Xa3CpE6vVJDLwxXLD8RfiB9g1Tmqp58   # attempt to re-pin/unpin CIDs in error state
```
