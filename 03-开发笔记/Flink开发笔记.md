# Flink 开发笔记

## 1. 本地集群部署

> [本地模式安装](https://ci.apache.org/projects/flink/flink-docs-release-1.13/zh/docs/try-flink/local_installation/)
>
> [Flink 操作场景](https://ci.apache.org/projects/flink/flink-docs-release-1.13/zh/docs/try-flink/flink-operations-playground/)

### 1.1 下载并启动集群

```bash
wget https://mirror-hk.koddos.net/apache/flink/flink-1.13.0/flink-1.13.0-bin-scala_2.12.tgz
tar zxvf flink-1.13.0-bin-scala_2.12.tgz
 cd flink-1.13.0/bin
./start-cluster.sh
```

### 1.2 提交 Job 作业

```bash
./bin/flink run examples/streaming/WordCount.jar
tail log/flink-*-taskexecutor-*.out

# 查看job list
./flink-1.13.0/bin/flink list
curl localhost:8081/jobs
# 停止job
./flink-1.13.0/bin/flink stop -m 127.0.0.1:8081 0dc5ae383bcbc130a9dc13461ab71c43 --savepointPath /tmp-flink-savepoints
# 去掉job
./flink-1.13.0/bin/flink cancel -m 127.0.0.1:8081 0dc5ae383bcbc130a9dc13461ab71c43
```

### 1.3 访问 WebUI

```bash
http://localhost:8081/
```

### 1.4 停止集群

```bash
./bin/stop-cluster.sh
```
