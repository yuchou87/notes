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

### 3.1 docker
