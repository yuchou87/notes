# Gor 使用笔记

## 1. 快速入门

### 1.1 安装

> [goreplay](https://github.com/buger/goreplay/releases)

### 1.2 基本使用

```shell
# 启动测试服务
sudo gor file-server :8001

# 保存http流量到文件
sudo gor --input-raw :3000 --output-file ./requests.gor

# 保存http请求/响应到文件
sudo gor --input-raw :3000 --input-raw-track-response --output-file ./requests.gor

# 重发http流量到测试环境
sudo gor --input-file requests_0.gor --output-http="http://localhost:8001"
```

## 2. 使用 kafka

```shell
# 保存流量到kafka
sudo gor --input-raw :3000 --output-kafka-host '10.0.0.5:9092' --output-kafka-topic 'topic'

# 从kafka读取流量
sudo gor --input-kafka-host '10.0.0.5:9092' --input-kafka-topic 'topic' --output-stdout

# 从kafka读取流量重放
sudo gor --input-kafka-host '10.0.0.5:9092' --input-kafka-topic 'topic' --output-http="http://localhost:8001"
```

## 3. 使用 ES

```shell
sudo gor --input-raw :3000 --output-http-elasticsearch localhost:9200/gor
```

## 4. 使用 Docker

```bash
tee -a Dockerfile << EOF
FROM alpine:latest as builder
RUN apk add --no-cache ca-certificates openssl
RUN wget https://github.com/buger/goreplay/releases/download/v1.2.0/gor_v1.2.0_x64.tar.gz -O gor.tar.gz
RUN tar xzf gor.tar.gz

FROM alpine
RUN apk add --no-cache ca-certificates openssl curl
COPY --from=builder /gor .
ENTRYPOINT ["./gor", "file-server", ":8080"]
EOF

docker build -t gor:v1 .
docker run gor:v1
# 测试
./gor --input-raw :8000 --output-file ./requests.gor
curl http://localhost:8080
```

## 5. 参考资料

> [wiki](https://github.com/buger/goreplay/wiki)
