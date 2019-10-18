# CentOS8 工作环境配置

## 1. 基础软件

```shell
yum install -y vim net-tools wget lrzsz git bash-completion zsh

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
