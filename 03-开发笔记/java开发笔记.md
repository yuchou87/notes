# Java 开发笔记

## 1. 安装

### 1.1 Oracle JDK 安装

```bash
sudo apt install software-properties-common
sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys EA8CACC073C3DB2A
sudo add-apt-repository ppa:linuxuprising/java
sudo apt update

wget https://code.aliyun.com/kar/ojdk11-11.0.8/raw/9ae80f713d9f68ad0db7981198134fc89ce78f2c/jdk-11.0.8_linux-x64_bin.tar.gz
sudo cp jdk-11.0.8_linux-x64_bin.tar.gz /var/cache/oracle-jdk11-installer-local/
sudo apt install oracle-java11-installer-local

sudo update-alternatives --config java
sudo update-alternatives --config javac
sudo update-alternatives --config keytool
sudo update-alternatives --config javadoc
sudo update-alternatives --config jarsigner
java -version
```

### 1.2 Maven 安装

```bash
wget https://mirror.bit.edu.cn/apache/maven/maven-3/3.6.3/binaries/apache-maven-3.6.3-bin.zip
unzip apache-maven-3.6.3-bin.zip

export JAVA_HOME="/usr/lib/jvm/java-11-oracle/"
export M2_HOME="/home/yuchou/apache-maven-3.6.3"
export PATH="$M2_HOME/bin:$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
mvn -version
```

### 1.3 Gradle 安装

```bash
wget https://downloads.gradle-dn.com/distributions/gradle-6.7-bin.zip

mkdir /opt/gradle
unzip -d /opt/gradle gradle-6.7-bin.zip
ls /opt/gradle/gradle-6.7

export PATH=$PATH:/opt/gradle/gradle-6.7/bin

gradle -v
```
