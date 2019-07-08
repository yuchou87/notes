# 需求

| 角色        | IP           |
| --------- | ------------ |
| elk-stack | 10.10.68.234 |
| client    | 10.10.68.234 |

# ELK-Stack

## 预安装

```shell
$ yum install -y java-1.8.0-openjdk
$ hostnamectl set-hostname "elk-stack.example.com"
$ cat /etc/hosts
10.10.68.234	elk-stack.example.com elk-stack
```

## 安装ELK-Stack

```shell
$ rpm -import https://packages.elastic.co/GPG-KEY-elasticsearch
$ cat /etc/yum.repos.d/elasticsearch.repo
[elasticsearch]
name=Elasticsearch repository
baseurl=http://packages.elastic.co/elasticsearch/2.x/centos
gpgcheck=1
gpgkey=http://packages.elastic.co/GPG-KEY-elasticsearch
enabled=1
$ yum install elasticsearch -y
$ systemctl daemon-reload
$ systemctl start elasticsearch
$ systemctl enable elasticsearch
$ firewall-cmd --permanent --add-port 9200/tcp
$ curl -X GET http://localhost:9200
{
  "name" : "Man-Thing",
  "cluster_name" : "elasticsearch",
  "cluster_uuid" : "DDn5ihEjS-uAt2xBhKg6_Q",
  "version" : {
    "number" : "2.4.6",
    "build_hash" : "5376dca9f70f3abef96a77f4bb22720ace8240fd",
    "build_timestamp" : "2017-07-18T12:17:44Z",
    "build_snapshot" : false,
    "lucene_version" : "5.5.4"
  },
  "tagline" : "You Know, for Search"
}
```

## Logstash

```shell
$ vi /etc/yum.repos.d/logstash.repo
[logstash]
name=Logstash
baseurl=http://packages.elasticsearch.org/logstash/2.2/centos
gpgcheck=1
gpgkey=http://packages.elasticsearch.org/GPG-KEY-elasticsearch
enabled=1
$ yum install logstash -y
```

## Kibana

```shell
$ vi /etc/yum.repos.d/kibana.repo
[kibana-4.5]
name=Kibana repository for 4.5.x packages
baseurl=http://packages.elastic.co/kibana/4.5/centos
gpgcheck=1
gpgkey=http://packages.elastic.co/GPG-KEY-elasticsearch
enabled=1
$ yum install kibana -y
$ systemctl start kibana
$ systemctl enable kibana
$ firewall-cmd --permanent --add-port 5601/tcp
$ firewall-cmd --reload
```

## 配置

### SSL for logstash

```shell
$ vi /etc/pki/tls/openssl.cnf
[ v3_ca ]
subjectKeyIdentifier=hash
subjectAltName = IP:10.10.68.234
$ cd /etc/ssl/
$ openssl req -x509 -days 365 -batch -nodes -newkey rsa:2048 -keyout logstash-forwarder.key -out logstash_frwrd.crt
```

### 配置logstash

```shell
$ vi /etc/logstash/conf.d/logstash.conf
# input section
input {
 beats {
   port => 5044
   ssl => true
   ssl_certificate => "/etc/ssl/logstash_frwrd.crt"
   ssl_key => "/etc/ssl/logstash-forwarder.key"
   congestion_threshold => "40"
  }
}

# Filter section
filter {
if [type] == "syslog" {
    grok {
      match => { "message" => "%{SYSLOGLINE}" }
    }
    date {
match => [ "timestamp", "MMM  d HH:mm:ss", "MMM dd HH:mm:ss" ]

}
  }
}

# output section
output {
 elasticsearch {
  hosts => localhost
    index => "%{[@metadata][beat]}-%{+YYYY.MM.dd}"
       }
stdout {
    codec => rubydebug
       }
}
$ systemctl daemon-reload
$ systemctl start logstash
$ systemctl enable logstash
$ firewall-cmd --permanent --add-port=5044/tcp
$ firewall-cmd --reload
```

### 导入样本数据(非必需)

```shell
$ curl -H 'Content-Type: application/x-ndjson' -XPOST 'localhost:9200/bank/account/_bulk?pretty' --data-binary @accounts.json
$ curl -H 'Content-Type: application/x-ndjson' -XPOST 'localhost:9200/shakespeare/_bulk?pretty' --data-binary @shakespeare.json
$ curl -H 'Content-Type: application/x-ndjson' -XPOST 'localhost:9200/_bulk?pretty' --data-binary @logs.jsonl
$ curl -XGET 'localhost:9200/_cat/indices?v'
```

# File-Beat(client)

```shell
$ scp /etc/ssl/logstash_frwrd.crt root@10.10.68.234:/etc/ssl
$ vi /etc/yum.repos.d/filebeat.repo
[beats]
name=Elastic Beats Repository
baseurl=https://packages.elastic.co/beats/yum/el/$basearch
enabled=1
gpgkey=https://packages.elastic.co/GPG-KEY-elasticsearch
gpgcheck=1
$ yum install -y filebeat
$ vi /etc/filebeat/filebeat.yml
.  .  .
       paths:
        - /var/log/*.log
        - /var/log/secure
        - /var/log/messages
.  .  .
.  .  .
      document_type: syslog
.  .  .
.   .   .
output:
  logstash:
    hosts: ["10.10.68.234:5044"]
    tls:
      certificate_authorities: ["/etc/ssl/logstash_frwrd.crt"]
.   .   .
$ filebeat -configtest -e		# 测试配置文件
$ systemctl restart filebeat
$ systemctl enable filebeat
```

# 测试

> 访问http://x.x.x.x:5601
>
>  配置Index name or pattern为filebeat-*，选择@timestamp创建即可

# 参考资料

> 样本数据：https://www.elastic.co/guide/en/kibana/current/tutorial-load-dataset.html
>
> 安装指导：https://www.linuxtechi.com/install-elk-stack-elasticsearch-logstash-kibana-centos7-rhel7/
>
> http://www.itzgeek.com/how-tos/linux/centos-how-tos/updated-install-elasticsearch-logstash-and-kibana-elk-stack-on-centos-7-rhel-7.html
>
> 