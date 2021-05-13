# Jmeter 测试

## 1. 快速入门

### 1.1 安装

```bash
wget https://mirror.csclub.uwaterloo.ca/apache/jmeter/binaries/apache-jmeter-5.3.tgz
wget https://jmeter-plugins.org/files/packages/jpgc-casutg-2.9.zip
wget https://jmeter-plugins.org/files/packages/jpgc-tst-2.5.zip
wget https://github.com/metersphere/jmeter-backend-listener-kafka/releases/download/v1.0.4/jmeter.backendlistener.kafka-1.0.4.jar
wget https://mirror.csclub.uwaterloo.ca/apache/jmeter/binaries/apache-jmeter-5.4.1.tgz
wget https://github.com/schneidexe/tpl/releases/download/v0.5.0/tpl-linux-amd64

tar zxvf apache-jmeter-5.4.1.tgz

unzip -o jpgc-casutg-2.9.zip -d /tmp/ && mv /tmp/lib/ext/jmeter-plugins-casutg-2.9.jar /root/yuchou/jmeter/apache-jmeter-5.4.1/lib/ext
unzip -o jpgc-tst-2.5.zip -d /tmp/ && mv /tmp/lib/ext/jmeter-plugins-tst-2.5.jar /root/yuchou/jmeter/apache-jmeter-5.4.1/lib/ext
cp -rf jmeter.backendlistener.kafka-1.04.jar /root/yuchou/jmeter/apache-jmeter-5.4.1/lib/ext
cp -rf tpl-linux-amd64 /usr/bin/tpl && chmod +x /usr/bin/tpl
```

## 2. 分布式测试

### 2.1 配置修改

```bash
sed -i 's/#server.rmi.ssl.disable=false/server.rmi.ssl.disable=true/g' apache-jmeter-5.4.1/bin/jmeter.properties
```

### 2.2 Master

```bash
./apache-jmeter-5.4.1/bin/jmeter -n -t 6-4ptest.jmx -Dserver.rmi.ssl.disable=false -R 172.31.27.195:1099 -l result.jtl

```

### 2.3 Slave

```bash
./jmeter-server -Dserver_port=1099 -Dserver.rmi.localport=2000
```

### 2.4 日志集成 kafka

#### 2.4.1 前置配置

```bash
cat /dev/null > apache-jmeter-5.4.1/bin/log4j2.xml
vim apache-jmeter-5.4.1/bin/log4j2.xml

export BOOTSTRAP_SERVERS="b-1.klook-kafka-test.9y6zaz.c4.kafka.ap-southeast-1.amazonaws.com:9092,b-2.klook-kafka-test.9y6zaz.c4.kafka.ap-southeast-1.amazonaws.com:9092,b-3.klook-kafka-test.9y6zaz.c4.kafka.ap-southeast-1.amazonaws.com:9092"
export LOG_TOPIC="JMETER_LOGS"
export REPORT_ID="123456"
export RESOURCE_ID="test"

./bin/kafka-topics.sh --create --topic JMETER_LOGS --partitions 5 --replication-factor 1 --bootstrap-server $BOOTSTRAP_SERVERS
./bin/kafka-topics.sh --create --topic JMETER_METRICS --partitions 5 --replication-factor 1 --bootstrap-server $BOOTSTRAP_SERVERS

./bin/kafka-topics.sh --describe --topic JMETER_LOGS  --bootstrap-server $BOOTSTRAP_SERVERS
./bin/kafka-topics.sh --describe --topic JMETER_METRICS  --bootstrap-server $BOOTSTRAP_SERVERS
```

#### 2.4.2 log4j2.xml

> 依赖 jmeter.backendlistener.kafka

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Configuration status="WARN" packages="org.apache.jmeter.gui.logging">

    <Appenders>
        <File name="jmeter-log" fileName="${sys:jmeter.logfile:-jmeter.log}" append="false">
            <PatternLayout>
                <pattern>%d %p %c{1.}: %m%n</pattern>
            </PatternLayout>
        </File>
        <GuiLogEvent name="gui-log-event">
            <PatternLayout>
                <pattern>%d %p %c{1.}: %m%n</pattern>
            </PatternLayout>
        </GuiLogEvent>
        <Kafka name="Kafka" topic="${env:LOG_TOPIC}">
            <PatternLayout pattern="${env:REPORT_ID} ${env:RESOURCE_ID} %date %message"/>
            <Property name="bootstrap.servers">${env:BOOTSTRAP_SERVERS}</Property>
        </Kafka>
    </Appenders>

    <Loggers>
        <Root level="info">
            <AppenderRef ref="jmeter-log" />
            <AppenderRef ref="gui-log-event" />
            <AppenderRef ref="Kafka" />
        </Root>
        <Logger name="org.apache.kafka" level="INFO" />
        <Logger name="org.apache.jmeter.junit" level="debug" />
        <Logger name="org.apache.jorphan" level="info" />
    </Loggers>

</Configuration>
```

#### 2.4.3 查看日志

```bash
./bin/kafka-console-consumer.sh --topic=JMETER_LOGS --from-beginning --bootstrap-server $BOOTSTRAP_SERVERS
```

### 2.5 度量指标集成 kafka

> 依赖 jmeter.backendlistener.kafka

```bash
./apache-jmeter-5.4.1/bin/jmeter -n -t e53acdf2-7796-45bd-8c87-ac17626df4fe.jmx -Dserver.rmi.ssl.disable=false -R 172.31.27.195:1099 -l result.jtl
./bin/kafka-console-consumer.sh --topic=JMETER_METRICS --from-beginning --bootstrap-server $BOOTSTRAP_SERVERS
```
