# Flink 开发笔记

## 1. 本地集群部署

> [参考资料](https://ci.apache.org/projects/flink/flink-docs-release-1.13/zh/docs/try-flink/local_installation/)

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
```

### 1.3 访问 WebUI

```bash
http://localhost:8081/
```

### 1.4 停止集群

```bash
./bin/stop-cluster.sh
```
