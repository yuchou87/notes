# kafka 使用笔记

## 1. 安装

### 1.1 docker-compose

> [kafka-docker](https://github.com/wurstmeister/kafka-docker/wiki/Connectivity)

```shell
git clone git@github.com:wurstmeister/kafka-docker.git
cd kafka-docker
tee -a docker-compose-single-broker.yaml <<EOF
version: "2"
services:
  zookeeper:
    image: wurstmeister/zookeeper
    networks:
      kafka-net:
        ipv4_address: 172.20.0.3
    ports:
      - "2181:2181"
  kafka:
    image: wurstmeister/kafka
    networks:
      kafka-net:
        ipv4_address: 172.20.0.2
    ports:
      - "9092:9092"
    environment:
      KAFKA_ADVERTISED_HOST_NAME: 10.0.0.5
      KAFKA_CREATE_TOPICS: "test:1:1"
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock

networks:
  kafka-net:
    ipam:
      driver: default
      config:
        - subnet: 172.20.0.0/16
EOF
docker-compose -f docker-compose-single-broker.yml up

# start-kafka-shell.sh <DOCKER_HOST_IP> <ZK_HOST:ZK_PORT>
# docker run --rm --network kafka-docker_default -v /var/run/docker.sock:/var/run/docker.sock -e HOST_IP=$1 -e ZK=$2 -i -t wurstmeister/kafka /bin/bash

./start-kafka-shell.sh 172.20.0.2 172.20.0.3:2181
```

### 1.2 源码安装

```shell
tar -xzf kafka_2.13-2.6.0.tgz
cd kafka_2.13-2.6.0

#
bin/zookeeper-server-start.sh config/zookeeper.properties

#
bin/kafka-server-start.sh config/server.properties
```

```shell

```

### 1.3 测试

> [quickstart](https://kafka.apache.org/quickstart)

#### 1.3.1 环境配置

```shell
# 创建topic
# method 1
$KAFKA_HOME/bin/kafka-topics.sh --create --topic topic \
--partitions 4 --zookeeper $ZK --replication-factor 1
# method 2
$KAFKA_HOME/bin/kafka-topics.sh --create --topic topic \
--partitions 4 --replication-factor 1 --bootstrap-server $HOST_IP:9092


# 查看所有topic
$KAFKA_HOME/bin/kafka-topics.sh --list  --bootstrap-server $HOST_IP:9092

# 查看具体某个topic
# method 1
$KAFKA_HOME/bin/kafka-topics.sh --describe --topic topic --zookeeper $ZK
# method 2
$KAFKA_HOME/bin/kafka-topics.sh --describe --topic topic --bootstrap-server $HOST_IP:9092

# 删除topic
$KAFKA_HOME/bin/kafka-topics.sh --delete --topic out_topic --bootstrap-server $HOST_IP:9092
```

#### 1.3.2 producer

```shell
# method 1
$KAFKA_HOME/bin/kafka-console-producer.sh --topic=topic \
--broker-list=`broker-list.sh`

# method 2
$KAFKA_HOME/bin/kafka-console-producer.sh --topic=topic \
--bootstrap-server $HOST_IP:9092
```

#### 1.3.3 consumer

```shell
$KAFKA_HOME/bin/kafka-console-consumer.sh --topic=topic --from-beginning --bootstrap-server $HOST_IP:9092
```

## 2.debezium

### 2.1 架构图

> 主要由 ZooKeeper 、Kafka 、Debezium connector 组成

### 2.2 单独安装

> [tutorial](https://debezium.io/documentation/reference/1.2/tutorial.html)

```shell
# ZooKeeper
docker run -it --rm --name zookeeper -p 2181:2181 -p 2888:2888 -p 3888:3888 debezium/zookeeper:1.2

# Kafka
docker run -it --rm --name kafka -p 9092:9092 --link zookeeper:zookeeper debezium/kafka:1.2

# postgres

# Kafka Connect
docker run -it --rm --name connect -p 8083:8083 -e GROUP_ID=1 -e CONFIG_STORAGE_TOPIC=my_connect_configs -e OFFSET_STORAGE_TOPIC=my_connect_offsets -e STATUS_STORAGE_TOPIC=my_connect_statuses --link zookeeper:zookeeper --link kafka:kafka --link mysql:mysql debezium/connect:1.2

# register postgres
```

### 2.3 docker-compose 安装

#### 2.3.1 connect-jdbc 自定义镜像

```dockerfile
FROM debezium/connect
LABEL maintainer="yuchou87@gmail.com"

# Deploy PostgreSQL JDBC Driver
RUN cd /kafka/libs && curl -sO https://jdbc.postgresql.org/download/postgresql-42.2.16.jar

# Deploy Kafka Connect JDBC
ENV KAFKA_CONNECT_JDBC_DIR=$KAFKA_CONNECT_PLUGINS_DIR/kafka-connect-jdbc
RUN mkdir $KAFKA_CONNECT_JDBC_DIR && cd $KAFKA_CONNECT_JDBC_DIR &&\
	curl -sO http://packages.confluent.io/maven/io/confluent/kafka-connect-jdbc/5.5.1/kafka-connect-jdbc-5.5.1.jar
```

#### 2.3.2 docker-compose

> [debezium-examples-tutorial](https://github.com/debezium/debezium-examples/tree/master/tutorial)
>
> [debezium-examples](https://github.com/debezium/debezium-examples)

```shell
tee -a docker-compose.yaml << EOF
version: "3"
services:
  zookeeper:
    image: debezium/zookeeper
    ports:
      - 2181:2181
      - 2888:2888
      - 3888:3888
  kafka:
    image: debezium/kafka
    ports:
      - 9092:9092
    depends_on:
      - zookeeper
    environment:
      - ZOOKEEPER_CONNECT=zookeeper:2181
  postgres:
    image: debezium/example-postgres
    ports:
      - 5432:5432
    environment:
      - POSTGRES_USER=postgres
      - POSTGRES_PASSWORD=postgres
  connect:
    build: .
    ports:
      - 8083:8083
    depends_on:
      - kafka
      - postgres
      - postgres-12
    environment:
      - BOOTSTRAP_SERVERS=kafka:9092
      - GROUP_ID=1
      - CONFIG_STORAGE_TOPIC=my_connect_configs
      - OFFSET_STORAGE_TOPIC=my_connect_offsets
      - STATUS_STORAGE_TOPIC=my_connect_statuses
  postgres-12:
    image: debezium/postgres:12
    ports:
      - 15432:5432
    environment:
      - POSTGRES_DB=inventory
      - POSTGRES_USER=postgres
      - POSTGRES_PASSWORD=postgres
EOF

docker-compose up
```

### 2.4 测试

```shell
# 检查Kafka Connect服务状态
curl -H "Accept:application/json" localhost:8083/

# 检查Kafka Connect注册情况
curl -H "Accept:application/json" localhost:8083/connectors/
```

### 2.5 注册连接器

#### 2.5.1 Postgres 源连接器

> [postgresql-overview](https://debezium.io/documentation/reference/1.2/connectors/postgresql.html#postgresql-overview)

```shell
tee -a source-postgres.json << EOF
{
    "name": "inventory-connector",
    "config": {
        "connector.class": "io.debezium.connector.postgresql.PostgresConnector",
        "tasks.max": "1",
        "database.hostname": "postgres",
        "database.port": "5432",
        "database.user": "postgres",
        "database.password": "postgres",
        "database.dbname": "postgres",
        "database.server.name": "dbserver1",
        "plugin.name": "wal2json",
        "slot.name": "wal2json_rds",
        "snapshot.mode": "always",
        "schema.whitelist": "inventory",
        "database.history.kafka.bootstrap.servers": "kafka:9092",
        "database.history.kafka.topic": "customers",
        "transforms": "route",
        "transforms.route.type": "org.apache.kafka.connect.transforms.RegexRouter",
        "transforms.route.regex": "([^.]+)\\.([^.]+)\\.([^.]+)",
        "transforms.route.replacement": "$3"
    }
}
EOF

curl -i -X POST -H "Accept:application/json" -H  "Content-Type:application/json" http://localhost:8083/connectors/ -d @source-postgres.json
```

#### 2.5.2 JDBC 连接器

> [JDBC Connector Source Connector Configuration Properties](https://docs.confluent.io/current/connect/kafka-connect-jdbc/source-connector/source_config_options.html#jdbc-source-configs)
>
> [JDBC Sink Connector Configuration Properties](https://docs.confluent.io/current/connect/kafka-connect-jdbc/sink-connector/sink_config_options.html#sink-config-options)

```shell
tee -a jdbc-sink.json << EOF
{
    "name": "jdbc-sink",
    "config": {
        "connector.class": "io.confluent.connect.jdbc.JdbcSinkConnector",
        "tasks.max": "1",
        "topics": "dbserver1.inventory.customers",
        "table.name.format": "customers",
        "connection.url": "jdbc:postgresql://postgres-12:5432/inventory?currentSchema=inventory&user=postgres&password=postgres",
        "transforms": "unwrap",
        "transforms.unwrap.type": "io.debezium.transforms.ExtractNewRecordState",
        "auto.create": "true",
        "insert.mode": "upsert",
        "delete.enabled": "true",
        "pk.fields": "id",
        "pk.mode": "record_key"
    }
}
EOF

curl -i -X POST -H "Accept:application/json" -H  "Content-Type:application/json" http://localhost:8083/connectors/ -d @jdbc-sink.json
```

### 2.6 Consume topic

```shell
docker-compose exec kafka /kafka/bin/kafka-console-consumer.sh \
    --bootstrap-server kafka:9092 \
    --from-beginning \
    --property print.key=true \
    --topic dbserver1.inventory.customers
```

### 2.7 修改数据库记录测试

```shell
docker-compose exec postgres env PGOPTIONS="--search_path=inventory" bash -c 'psql -U $POSTGRES_USER postgres'

docker-compose exec postgres-12 env PGOPTIONS="--search_path=inventory" bash -c 'psql -U $POSTGRES_USER postgres'
```

### 2.8 stop cluster

```shell
docker-compose down
```

## 3. 参考资料

[debezium-examples](https://github.com/debezium/debezium-examples)

[confluentinc-examples](https://github.com/confluentinc/examples)

[debezium-aws-rds-config-scripts](https://github.com/fatihmehmetkose/debezium-aws-rds-config-scripts)
