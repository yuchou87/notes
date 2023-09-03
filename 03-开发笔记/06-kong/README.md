# Kong插件开发笔记

## 安装

### kong

```bash
curl -Ls https://get.konghq.com/quickstart | bash
✔ [0mImages ready
Destroying previous kong-quickstart containers
Starting database
✔ [0mDatabase is ready
Starting Kong
✔ [0mKong is healthy
✔ [0mKong Admin API is up
✔ [0mKong is ready!

=======================
 ⚒️ Environment Created
=======================

To stop the gateway and database, run:

    curl https://get.konghq.com/quickstart | bash -s -- -d -a kong-quickstart

Kong Data Plane endpoint = localhost:8000
Kong Admin API endpoint  = localhost:8001

This script has written an environment file you can source to make connecting to Kong easier.
Run this command to source these variables into your environment:

    source kong.env

Now you can interact with your new Kong Gateway using these variables, for example:

    curl -s $KONG_PROXY/mock/requests

=======================
 🐵 Using Kong
=======================

To administer the gateway, use the Admin API:

    curl -s http://localhost:8001

We recommend using Kong Manager UI to help visualize your configuration
as you work through the quickstart

    Open in your browser: http://localhost:8002
```

### jaeger

```bash
docker run -d --name jaeger \
  -e COLLECTOR_ZIPKIN_HOST_PORT=:9411 \
  -e COLLECTOR_OTLP_ENABLED=true \
  -p 6831:6831/udp \
  -p 6832:6832/udp \
  -p 5778:5778 \
  -p 16686:16686 \
  -p 4317:4317 \
  -p 4318:4318 \
  -p 14250:14250 \
  -p 14268:14268 \
  -p 14269:14269 \
  -p 9411:9411 \
  jaegertracing/all-in-one:1.46
```

## 配置traceing

```bash
source kong.env
curl -X POST $KONG_ADMIN_API/plugins \
    --data "name=opentelemetry"  \
    --data "config.endpoint=http://10.0.0.10:4318/v1/traces"
```

## Serverless Functions

### 创建服务

```bash
curl -i -X  POST http://localhost:8001/services/ \
  --data "name=plugin-testing" \
  --data "url=http://httpbin.org/headers"
```

### 配置服务路由

```bash
curl -i -X  POST http://localhost:8001/services/plugin-testing/routes \
  --data "paths[]=/test"
```

### 配置

```bash
curl -i -X POST http://localhost:8001/services/plugin-testing/plugins \
  -F "name=pre-function" \
  -F "config.access[1]=@custom-auth.lua" \
  -F "config.access[2]=kong.log.err('Hi there Access!')" \
  -F "config.header_filter[1]=kong.log.err('Hi there Header_Filter!')" \
  -F "config.body_filter[1]=kong.log.err('Hi there Body_Filter!')" \
  -F "config.log[1]=kong.log.err('Hi there Log!')"

curl -i -X DELETE http://localhost:8001/services/plugin-testing/plugins/de400694-d4c4-4bf2-9420-19816f8bcc8b
```

### 测试

```bash
curl -i -X GET http://localhost:8000/test -H 'Host: t1.fat.klook.io'
```
