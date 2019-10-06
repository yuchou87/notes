# Rancher UI 二次开发

## 开发环境安装

### nodeJS

```shell

```

### yarn

```shell

```

### watchman

> https://facebook.github.io/watchman/docs/install.html

#### linux

```sh
# ubuntu
$ sudo apt install -y autoconf automake build-essential python-dev libtool libssl-dev pkg-config
# centos
$ yum install -y openssl-devel pkg-config python3-devel libtool autoconf automake
$ yum groupinstall -y "Development Tools"
$ git clone https://github.com/facebook/watchman.git
$ cd watchman
$ git checkout v4.9.0  # the latest stable release
$ ./autogen.sh
$ ./configure
# centos8
$ ./configure --without-python --without-pcre --enable-lenient
$ make
$ sudo make install

$ echo fs.inotify.max_user_watches=524288 | sudo tee -a /etc/sysctl.conf && sudo sysctl -p
$ echo fs.inotify.max_user_instances=8192 | sudo tee -a /etc/sysctl.conf && sudo sysctl -p
```

#### macOS

```sh
$ brew update
$ brew install watchman

$ sudo sysctl -w kern.maxfiles=10485760
$ sudo sysctl -w kern.maxfilesperproc=1048576
```

## 启动服务

### 安装依赖

```shell
$ ./scripts/update-dependencies
```

### 启动服务

```shell
$ export NODE_OPTIONS=--max_old_space_size=8192
$ RANCHER="https://10.0.0.2:8443" yarn start
```
