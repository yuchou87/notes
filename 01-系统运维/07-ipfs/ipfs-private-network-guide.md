# 搭建私有的ipfs网络

## 添加ipfs用户

```bash
adduser ipfs
usermod -aG sudo ipfs
```

## 安装goland

```bash
```

## 安装ipfs

```bash
wget https://dist.ipfs.tech/kubo/v0.17.0/kubo_v0.17.0_linux-amd64.tar.gz
tar -xvzf kubo_v0.17.0_linux-amd64.tar.gz
cd kube && sudo ./install.sh
```

## 初始化ipfs

```bash
ipfs init --profile server
generating ED25519 keypair...done
peer identity: 12D3KooWNFKBZAwNqzj6Mw5dpx7HhUkEGZhJAhi9TAbSfJijJo7b
initializing IPFS node at /root/.ipfs
Error: ipfs configuration file already exists!
Reinitializing would overwrite your keys

```

## 配置swarm.key

```bash
go install github.com/Kubuxu/go-ipfs-swarm-key-gen/ipfs-swarm-key-gen@latest
./go/bin/ipfs-swarm-key-gen > ~/.ipfs/swarm.key
```

## 添加bootstrap

```bash
# 删除已有的bootstrap
ipfs bootstrap rm --all
ipfs config show | grep "Bootstrap"

# 添加当前主机信息到ipfs
hostname -I
217.69.8.231 10.88.88.1 2a05:f480:1c00:332:5400:4ff:fe38:c078 fd88:88:88::1

ipfs config show | grep "PeerID"
    "PeerID": "12D3KooWAaexNxPanUfUHzKVB2kSrzYEvPotqLV6Px8WfPYqFRNV"

ipfs bootstrap add /ip4/217.69.8.231/tcp/4001/ipfs/12D3KooWAaexNxPanUfUHzKVB2kSrzYEvPotqLV6Px8WfPYqFRNV
```

## 启动ipfs

```bash
export LIBP2P_FORCE_PNET=1
ipfs daemon
```

## 参考

<setting-up-a-private-ipfs-network-with-ipfs-and-ipfs-cluster>(<https://www.geekdecoder.com/setting-up-a-private-ipfs-network-with-ipfs-and-ipfs-cluster/>)
