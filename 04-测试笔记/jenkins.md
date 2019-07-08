# Jenkins安装

## 升级CentOS7系统

```shell
$ yum install -y epel-release
$ yum update
$ reboot
```

## 安装Java

```shell
$ yum install -y java-1.8.0-openjdk.x86_64
$ java -version
openjdk version "1.8.0_144"
OpenJDK Runtime Environment (build 1.8.0_144-b01)
OpenJDK 64-Bit Server VM (build 25.144-b01, mixed mode)
$ sudo cp /etc/profile /etc/profile_backup
$ echo 'export JAVA_HOME=/usr/lib/jvm/jre-1.8.0-openjdk' | sudo tee -a /etc/profile
$ echo 'export JRE_HOME=/usr/lib/jvm/jre' | sudo tee -a /etc/profile
$ source /etc/profile
$ echo $JAVA_HOME
/usr/lib/jvm/jre-1.8.0-openjdk
$ echo $JRE_HOME
/usr/lib/jvm/jre
```

### 安装Jenkins

```shell
$ cd ~
$ sudo wget -O /etc/yum.repos.d/jenkins.repo http://pkg.jenkins-ci.org/redhat-stable/jenkins.repo
$ sudo rpm --import http://pkg.jenkins-ci.org/redhat-stable/jenkins-ci.org.key
$ sudo yum install -y jenkins
$ sudo systemctl start jenkins.service
$ sudo systemctl enable jenkins.service
$ vi /etc/sysconfig/jenkins		# 修改端口
```

## 添加节点

### jenkins主服务器生成私钥

```shell
$ ssh-keygen -t RSA
$ ssh-copy-id 10.10.0.51
$ ssh 10.10.0.51
```

### 添加节点

> [Credentials]->[]

