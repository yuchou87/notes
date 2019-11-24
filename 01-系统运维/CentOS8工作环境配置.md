# CentOS8 工作环境配置

## 1. 基础软件

```shell
yum install -y vim net-tools wget lrzsz git bash-completion zsh
yum install -y openssl-devel pkg-config python3-devel libtool autoconf automake
yum groupinstall -y "Development Tools"

sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"

# 手动修改root shell
vim /etc/passwd
```

## 2. Docker 安装和配置

```shell
curl https://download.docker.com/linux/centos/docker-ce.repo -o /etc/yum.repos.d/docker-ce.repo
yum install -y https://download.docker.com/linux/fedora/30/x86_64/stable/Packages/containerd.io-1.2.6-3.3.fc30.x86_64.rpm
yum install -y docker-ce
systemctl start docker.service


systemctl stop docker.service
mv /var/lib/docker /data/docker
ln -s /data/docker /var/lib/docker


cat << EOF >> /etc/docker/daemon.json
{
"registry-mirrors": ["https://registry.docker-cn.com"],
"insecure-registries":["registry.registry:5000"]
}
EOF
systemctl start docker.service && systemctl enable docker.service
```

## 3. Python 开发环境

```shell
yum install python3 python3-devel python3-pip
```

## 4. Nodejs 开发环境

```shell
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.35.0/install.sh | bash
nvm install --lts
nvm install v8.16
nvm ls
nvm default
nvm use 8.16
nvm alias default node
nvm alias default 8.16
```

## 5. Golang 开发环境

```shell
VERSION="1.13.1"
OS="linux"
ARCH="amd64"
wget https://dl.google.com/go/go$VERSION.$OS-$ARCH.tar.gz
tar -C /usr/local -xzf go$VERSION.$OS-$ARCH.tar.gz

mkdir -p $HOME/.go
echo 'export GOPATH=$HOME/.go' >> $HOME/.bashrc
echo 'export PATH=$PATH:/usr/local/go/bin' >> $HOME/.bashrc
```

## 6. Rust 开发环境

```shell
curl https://sh.rustup.rs -sSf | sh

echo 'export PATH=$PATH:$HOME/.cargo/bin' >>$HOME/.bashrc
echo 'source $HOME/.cargo/env' >>$HOME/.bashrc
```

## 7. SSH 证书配置

### 7.1 服务端

```shell
vim /etc/ssh/sshd_config
PasswordAuthentication no

systemctl restart  sshd.service
```

### 7.2 客户端

```shell
ssh-keygen -t RSA
# 默认为保存在服务端的~/.ssh/authorized_keys
# cat ~/.ssh/id_rsa.pub | ssh remote_username@server_ip_address "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
ssh-copy-id root@10.0.0.5

ssh 10.0.0.5
```

### 7.3 问题调试

```shell
# 客户端
ssh -vvv root@10.0.0.5

# 服务端
tail -200 /var/log/secure
```

## 8. skaffold

### 8.1 安装

```shell
curl -Lo skaffold https://storage.googleapis.com/skaffold/releases/latest/skaffold-linux-amd64
chmod +x skaffold
sudo mv skaffold /usr/local/bin
```

## 9. nfs 服务器安装

### 9.1 安装服务

```shell
yum install -y nfs-utils
systemctl start nfs-server rpcbind
systemctl enable nfs-server rpcbind
```

### 9.2 共享目录

```shell
mkdir /data/
chmod 777 -R /data

cat << EOF >> /etc/exports
/data    10.0.0.5(rw,sync,no_root_squash,no_all_squash)
EOF

# exportfs -v: Displays a list of shares files and export options on a server.
# exportfs -a: Exports all directories listed in /etc/exports.
# exportfs -u: UnExport one or more directories.
# exportfs -r: ReExport all directories after modifying /etc/exports.
exportfs -r
```

## 10. GCP SDK 使用

### 10.1 SDK 安装

```shell
# Update YUM with Cloud SDK repo information:
sudo tee -a /etc/yum.repos.d/google-cloud-sdk.repo << EOM
[google-cloud-sdk]
name=Google Cloud SDK
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el7-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://packages.cloud.google.com/yum/doc/yum-key.gpg
       https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
EOM

# The indentation for the 2nd line of gpgkey is important.

# Install the Cloud SDK
yum install google-cloud-sdk

gcloud init --console-only
```

### 10.2 常用命令

```shell
gcloud config list
```

## 11. 开发环境

### 11.1 RabbitMQ

#### 11.1.1 安装

```shell
docker pull rabbitmq:management
docker run -d -p 5672:5672 -p 15672:15672 --name rabbitmq rabbitmq:management
```

#### 11.1.2 使用

```shell
# guest/guest
http://10.0.0.4:15672/#/
```

### 11.2 Redis

#### 11.2.1 安装

```shell
docker pull redis
docker run --name redis -d -p 6379:6379 redis
```

#### 11.2.2 使用

```shell
docker run -it --rm redis redis-cli -h 127.0.0.1
```

### 11.3 Postgres

#### 11.3.1 安装

```shell
docker pull postgres
docker run --name postgres -e POSTGRES_PASSWORD=test123456 -p 5432:5432 -d postgres
```

#### 11.3.2 使用

```shell
docker run -it --rm --network host postgres psql -h 127.0.0.1 -U postgres
```
