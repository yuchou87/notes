# influxdb 使用笔记

## 1. 快速入门

> - `8086` 端口用于客户端和服务端通信
> - `8088` 端口用于 RPC 服务执行备份和还原操作
> - 默认配置 `/etc/influxdb/influxdb.conf`

### 1.1 安装

```bash
docker run -d -p 8086:8086 influxdb
```

### 1.2 基础使用

#### 1.2.1 influx cli

```bash
# 指定端口
influx -port '8186'

influx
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
> show measurements
> INSERT cpu,host=serverA,region=us_west value=0.64
> select * from cpu

# 指定RFC3339格式的时间
influx -precision rfc3339

# 非交互式执行SQL
influx -execute 'SELECT * FROM "h2o_feet" LIMIT 3' -database="NOAA_water_database" -precision=rfc3339

# 文件导入
tee -a datarrr.txt << EOF
# DDL
CREATE DATABASE pirates
CREATE RETENTION POLICY oneday ON pirates DURATION 1d REPLICATION 1

# DML
# CONTEXT-DATABASE: pirates
# CONTEXT-RETENTION-POLICY: oneday

treasures,captain_id=dread_pirate_roberts value=801 1439856000
treasures,captain_id=flint value=29 1439856000
treasures,captain_id=sparrow value=38 1439856000
treasures,captain_id=tetra value=47 1439856000
treasures,captain_id=crunch value=109 1439858880
EOF

influx -import -path=datarrr.txt -precision=s
```

#### 1.2.2 http api

```bash
# 查看接口
curl http://localhost:8086/health

# 创建数据库
curl -i -XPOST http://localhost:8086/query --data-urlencode "q=CREATE DATABASE mydb"

# 插入数据
curl -i -XPOST 'http://localhost:8086/write?db=mydb' \
--data-binary 'cpu_load_short,host=server01,region=us-west value=0.64 1434055562000000000'

# 批量插入数据
curl -i -XPOST 'http://localhost:8086/write?db=mydb' --data-binary 'cpu_load_short,host=server02 value=0.67
cpu_load_short,host=server02,region=us-west value=0.55 1422568543702900257
cpu_load_short,direction=in,host=server01,region=us-west value=2.0 1422568543702900257'

# 文件插入数据
tee -a cpu_data.txt <<EOF
cpu_load_short,host=server02 value=0.67
cpu_load_short,host=server02,region=us-west value=0.55 1422568543702900257
cpu_load_short,direction=in,host=server01,region=us-west value=2.0 1422568543702900257
EOF
curl -i -XPOST 'http://localhost:8086/write?db=mydb' --data-binary @cpu_data.txt`
```

## 2. 常用命令

### 2.1 数据库管理

```bash
# 创建数据库
CREATE DATABASE mydb

# 查询数据库
SHOW DATABASES

# 进入数据库
USE mydb
```

### 2.2 表管理

> - `measurement` 可以理解为 SQL 表，时间为主要索引
>
> - `tags` 和 `fields` 相当于列，`tags` 默认索引， `fields` 不索引
>
> - 格式 `<measurement>[,<tag-key>=<tag-value>...] <field-key>=<field-value>[,<field2-key>=<field2-value>...] [unix-nano-timestamp]`

```bash
# 插入数据
INSERT cpu,host=serverA,region=us_west value=0.64

# 查询数据
SELECT "host", "region", "value" FROM "cpu"

# 条件查询数据
SELECT * FROM "cpu" WHERE "value" > 0.9
```

## 3. 高级使用

### 3.1 对接 kafka

#### 3.1.1 安装 confluent

```bash
wget https://packages.confluent.io/archive/6.0/confluent-6.0.0.zip
unzip confluent-6.0.0.zip

vim ~/.zshrc
export CONFLUENT_HOME="/home/yuchou/confluent-6.0.0"
export PATH="${CONFLUENT_HOME}/bin:$PATH"

confluent-hub install \
 --no-prompt confluentinc/kafka-connect-influxdb:latest
```

#### 3.1.2 配置 connect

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

#### 3.1.3 测试配置

```bash
bin/kafka-topics.sh --list  --bootstrap-server localhost:9092

bin/kafka-console-consumer.sh --topic=influx_mydb --from-beginning --bootstrap-server localhost:9092

```

## 4. 参考资料

[line_protocol_reference](https://docs.influxdata.com/influxdb/v1.8/write_protocols/line_protocol_reference/)
[line_protocol_tutorial](https://docs.influxdata.com/influxdb/v1.8/write_protocols/line_protocol_tutorial/)
