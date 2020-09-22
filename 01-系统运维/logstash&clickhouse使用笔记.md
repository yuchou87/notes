# logstash&clickhouse 使用笔记

## 1. logstash 快速入门

### 1.1 源码安装

```shell

```

### 1.2 docker

```shell

```

### 1.3 使用

> [running-logstash-command-line](https://www.elastic.co/guide/en/logstash/current/running-logstash-command-line.html)

```shell
bin/logstash -e 'input { stdin { } } output { stdout {} }'

bin/logstash -e 'input { stdin { codec => json } } output { stdout {} }'

# 启动logstash
bin/logstash -f logstash.conf

# 查看logstash插件
bin/logstash-plugin list
```

## 2. logstash 常用的配置示例

### 2.1 file

```shell
input {
  file {
    path => ["/var/log/input.json"]
    type => "system"
    start_position => "beginning"
    codec => "json"
  }
}

filter {
  json {
    source => "message"
  }
  mutate {
    add_field => {
      "@labels" => "%{labels}"
    }
  }
  json {
    source => "@labels"
    remove_field => ["@labels", "labels" ]
    target => "jsondata"
  }
}

output {
  stdout {
    codec => rubydebug
  }
}
```

### 2.2 kafka

```shell
input {
  kafka {
    bootstrap_servers => "127.0.01:9092"
    topics => "istio_prometheus_metrics"
    codec => "json"
  }
}

filter {
    json {
        source => "labels"
    }
}

output {
  kafka {
    bootstrap_servers => "127.0.1:9092"
    topic_id => "clickhouse_prometheus_metrics"
    codec => "json"
  }
}
```

### 2.3 generator

```shell
input {
  generator {
    count => 5
    message => '{"key1":"value1","key2":[1,2],"labels":{"subkey1":"subvalue1"}}'
    codec => json
  }
}

filter {
  json {
    source => "message"
  }
  mutate {
    add_field => { "@labels" => "%{labels}" }
  }
  json {
    source => "@labels"
    remove_field => ["@labels", "labels" ]
    target => "jsondata"
  }
}

output {
  stdout {
    codec => rubydebug
  }
}
```

## 3. clickhouse 快速入门

### 3.1 安装

#### 3.1.1 docker

```shell
clickhouse-client
```

#### 3.1.2 源码安装

```shell
sudo apt-get install apt-transport-https ca-certificates dirmngr
sudo apt-key adv --keyserver hkp://keyserver.ubuntu.com:80 --recv E0C56BD4

echo "deb https://repo.clickhouse.tech/deb/stable/ main/" | sudo tee \
    /etc/apt/sources.list.d/clickhouse.list
sudo apt-get update

sudo apt-get install -y clickhouse-server clickhouse-client


#
sudo service clickhouse-server start

clickhouse-server --config-file=/etc/clickhouse-server/config.xml
clickhouse-client

```

#### 3.1.3 logstash

```shell
tee -a logstash << EOF
input {
  generator {
    message => '{"labels": {"subkey1": "subvalue1","subkey2": "subvalue2"},"key1": "value1","key2": "value2"}'
    codec => json
  }
}

filter {
  json {
    source => "message"
  }
  mutate {
    add_field => { "@labels" => "%{labels}" }
  }
  json {
    source => "@labels"
    remove_field => [ "@labels","labels" ]
  }
}

output {
  kafka {
    bootstrap_servers => "kafka:9092"
    topic_id => "output_topic"
    codec => json
  }
}
EOF

bin/logstash -f logstash.conf
```

### 3.2 基础使用

### 3.3 集成 kafka

> [kafka](https://clickhouse.tech/docs/zh/engines/table-engines/integrations/kafka/)

#### 3.3.1 clickhouse-client 表创建使用

```sql
clickhouse-client
-- method 1
CREATE TABLE queue (
  timestamp UInt64,
  level String,
  message String
) ENGINE = Kafka('localhost:9092', 'topic', 'group1', 'JSONEachRow');

-- method 2
CREATE TABLE queue2 (
  timestamp UInt64,
  level String,
  message String
) ENGINE = Kafka SETTINGS kafka_broker_list = 'localhost:9092',
                          kafka_topic_list = 'topic',
                          kafka_group_name = 'group1',
                          kafka_format = 'JSONEachRow',
                          kafka_num_consumers = 4;

SELECT * FROM queue LIMIT 5;
```

#### 3.3.2 http client

> [http client](https://clickhouse.tech/docs/en/interfaces/http/)

```shell
#
echo "
CREATE TABLE yuchou
(
    ts DateTime,
    tag String,
    message String
)
ENGINE = Kafka()
SETTINGS kafka_broker_list = 'localhost:9092',
          kafka_topic_list = 'yuchou',
          kafka_group_name = 'clickhouse',
          kafka_format = 'JSONEachRow',
          kafka_skip_broken_messages = 1,
          kafka_num_consumers = 6
" | curl 'http://localhost:8123/' --data-binary @-

#
echo "
CREATE TABLE yuchou_target
(
    ts DateTime,
    tag String,
    message String
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(ts)
ORDER BY tag
" | curl 'http://localhost:8123/' --data-binary @-

#
echo "
CREATE MATERIALIZED VIEW yuchou_view TO yuchou_target AS
SELECT
    ts,
    tag,
    message
FROM yuchou
" | curl 'http://localhost:8123/' --data-binary @-

# 删除表
echo 'DROP TABLE yuchou' | curl 'http://localhost:8123/' --data-binary @-
```

#### 3.3.3 与 kafka 集成

> 将 Kafka 中数据导入 ClickHouse 的标准流程是：
>
> 在 ClickHouse 中建立 Kafka Engine 外表，作为 Kafka 数据源的一个接口
>
> 在 ClickHouse 中创建普通表(通常是 MergeTree 系列）存储 Kafka 中的数据
>
> 在 ClickHouse 中创建 Materialized View, 监听 Kafka 中的数据，并将数据写入 ClickHouse 存储表中

```shell
bin/kafka-topics.sh --create --topic yuchou \
--partitions 6 --replication-factor 1 --bootstrap-server localhost:9092

# 创建引擎对接kafka(partitions和consumers配置一样)
CREATE TABLE yuchou
(
    `ts` DateTime,
    `tag` String,
    `message` String
)
ENGINE = Kafka()
SETTINGS kafka_broker_list = 'localhost:9092',
         kafka_topic_list = 'yuchou',
         kafka_group_name = 'clickhouse',
         kafka_format = 'JSONEachRow',
         kafka_skip_broken_messages = 1,
         kafka_num_consumers = 6

# 创建聚合表
CREATE TABLE yuchou_target
(
    `ts` DateTime,
    `tag` String,
    `message` String
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(ts)
ORDER BY tag

# 创建中间表
CREATE MATERIALIZED VIEW yuchou_view TO yuchou_target AS
SELECT
    ts,
    tag,
    message
FROM yuchou

# 发送消息测试
bin/kafka-console-producer.sh --topic=yuchou \
--bootstrap-server localhost:9092
>{"ts":1515897449,"tag":"aa","cnt":3,"val":0.7}
>{"ts":1515897450,"tag":"bb","cnt":9,"val":0.28}
>{"ts":1515897451,"tag":"cc","cnt":7,"val":0.93}
>{"ts":1515897452,"tag":"dd","cnt":1,"val":0.78}

# 查看分区信息
SELECT partition,name,active FROM system.parts WHERE table = 'kafka_table'
```
