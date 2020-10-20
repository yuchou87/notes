# influxdb 使用笔记

## 1. 快速入门

### 1.1 安装

```bash
docker run -d -p 8086:8086 influxdb
```

### 1.2 基础使用

#### 1.2.1 cli

```bash
root@d8c0f7109efe:/# influx
Connected to http://localhost:8086 version 1.8.3
InfluxDB shell version: 1.8.3
> show databases
name: databases
name
----
_internal
mydb
> use mydb
Using database mydb
> show tables
> INSERT cpu,host=serverA,region=us_west value=0.64
> select * from cpu

```

#### 1.2.2 http api

```bash
curl http://localhost:8086/health
curl -i -XPOST http://localhost:8086/query --data-urlencode "q=CREATE DATABASE mydb"

curl -i -XPOST 'http://localhost:8086/write?db=mydb' \
--data-binary 'cpu_load_short,host=server01,region=us-west value=0.64 1434055562000000000'
```

## 2. 高级使用

### 2.1 对接 kafka

#### 2.1.1 安装 confluent

```bash
wget https://packages.confluent.io/archive/6.0/confluent-6.0.0.zip
unzip confluent-6.0.0.zip

vim ~/.zshrc
export CONFLUENT_HOME="/home/yuchou/confluent-6.0.0"
export PATH="${CONFLUENT_HOME}/bin:$PATH"

confluent-hub install \
 --no-prompt confluentinc/kafka-connect-influxdb:latest
```

#### 2.1.2 配置 connect

```bash
confluent local services connect connector list

cd /home/yuchou/confluent-6.0.0/share/confluent-hub-components/confluentinc-kafka-connect-influxdb/etc

cat influxdb-source-connector.properties
name=InfluxDBSourceConnector
connector.class=io.confluent.influxdb.source.InfluxdbSourceConnector
tasks.max=1
topic.prefix=influx_
influxdb.url=http://10.0.0.4:8086
influxdb.db=mydb
mode=timestamp
value.converter=org.apache.kafka.connect.json.JsonConverter
value.converter.schemas.enable=false

# 加载插件
confluent local services connect connector load influx-source-connector \
  --config /home/yuchou/confluent-6.0.0/share/confluent-hub-components/confluentinc-kafka-connect-influxdb/etc/influxdb-source-connector.properties
# 卸载插件
confluent local services connect connector unload influx-source-connector \
  --config /home/yuchou/confluent-6.0.0/share/confluent-hub-components/confluentinc-kafka-connect-influxdb/etc/influxdb-source-connector.properties

# 查看日志
confluent local services connect log

# 停止本地服务
confluent local services stop

# 删除本地服务
confluent local destroy
```

#### 2.1.3 测试配置

```bash
bin/kafka-topics.sh --list  --bootstrap-server localhost:9092

bin/kafka-console-consumer.sh --topic=influx_mydb --from-beginning --bootstrap-server localhost:9092

```
