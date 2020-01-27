# Vagrant 使用笔记

## 1. 安装

## 2. 使用过程

### 2.1 部署

```shell
vagrant init centos/7
vagrant up
```

### 2.2 Vagrant 常用命令

```shell
# 初始化一个vbox
vagrant init centos/7

# 启动vbox
vagrant up

# ssh到vbox
vagrant ssh

# 删除vbox
vagrant destroy

# vbox状态
vagrant status

vagrant.exe global-status
id       name    provider   state   directory
------------------------------------------------------------------------
4bd46a2  default virtualbox running C:/Users/sunda/vm
```

### 2.3 Vagrantfile 配置说明

```shell

```
