# Prometheus+Grafana 监控系统

## 1. 组件介绍

Prometheus 负责收集数据，Grafana 负责展示数据。其中 Prometheus 内置的 Exporter 有

- Node Exporter，负责收集 host 硬件和操作系统数据
- cAdvisor，负责收集容器数据
- Alertmanager，负责告警

## 2. 快速入门

### 2.1 手动安装

### 2.2 docker-compose

```yaml
version: '3'

services:
  prometheus:
    image: prom/prometheus
    container_name: prometheus
    hostname: prometheus
    restart: always
    volumes:
      - ./config/prometheus.yml:/etc/prometheus/prometheus.yml:ro
    ports:
      - '9090:9090'
    depends_on:
      - cadvisor
      - node-exporter
      - alertmanager

  alertmanager:
    image: prom/alertmanager
    container_name: alertmanager
    hostname: alertmanager
    restart: always
    ports:
      - '9093:9093'

  grafana:
    image: grafana/grafana
    container_name: grafana
    hostname: grafana
    restart: always
    ports:
      - '3000:3000'

  node-exporter:
    image: prom/node-exporter
    container_name: node-exporter
    hostname: node-exporter
    restart: always
    ports:
      - '9100:9100'

  cadvisor:
    image: google/cadvisor:latest
    container_name: cadvisor
    hostname: cadvisor
    restart: always
    volumes:
      - /:/rootfs:ro
      - /var/run:/var/run:rw
      - /sys:/sys:ro
      - /var/lib/docker/:/var/lib/docker:ro
    ports:
      - '8080:8080'
```

### 2.3 测试组件

```bash
curl node-exporter:9100/metrics
curl cadvisor:8080/containers

curl prometheus:9090/
```

### 2.4 添加 dashboard

> [官方 dashboard](https://grafana.com/grafana/dashboards)
>
> [Node Exporter Full](https://grafana.com/grafana/dashboards/1860)
>
> [Loki v2 Web Analytics Dashboard for NGINX](https://grafana.com/grafana/dashboards/12559)

```bash

```
