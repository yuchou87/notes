# kong 使用笔记

## 1. kong 介绍

### 1.1 kong 简介

> Kong 底层使用的 nginx，主要用于转发客户端和服务间请求/响应的 API 网关。支持插件扩展，主要由两个组件组成。
>
> 1. Kong Server，基于 nginx 服务器，用来接收 API 请求
> 2. DB，用来存储操作数据，支持 postgresql 和 Cassandra

### 1.2 kong 概念

1. `8000` 用于监听 HTTP 流量端口
2. `8443` 用于监听 HTTPS 流量端口
3. `8001` HTTP Admin 管理端口
4. `8444` HTTPS Admin 管理端口

## 2. kong 安装

### 2.1 命令方式

#### 2.1.1 创建专有网络

```shell
docker network create kong-net
```

#### 2.1.2 创建数据库容器

```shell
# Cassandra数据库
docker run -d --name kong-database \
               --network=kong-net \
               -p 9042:9042 \
               cassandra:3

# PostgreSQL数据库
docker run -d --name kong-database \
               --network=kong-net \
               -p 5432:5432 \
               -e "POSTGRES_USER=kong" \
               -e "POSTGRES_DB=kong" \
               postgres:9.6
```

#### 2.1.3 初始化数据库

```shell
# KONG_DATABASE需要根据具体情况，设置postgres或cassandra为环境变量
docker run --rm \
     --network=kong-net \
     -e "KONG_DATABASE=postgres" \
     -e "KONG_PG_HOST=kong-database" \
     -e "KONG_CASSANDRA_CONTACT_POINTS=kong-database" \
     kong:latest kong migrations bootstrap
```

#### 2.1.4 启动 Kong 容器

```shell
docker run -d --name kong \
     --network=kong-net \
     -e "KONG_DATABASE=postgres" \
     -e "KONG_PG_HOST=kong-database" \
     -e "KONG_CASSANDRA_CONTACT_POINTS=kong-database" \
     -e "KONG_PROXY_ACCESS_LOG=/dev/stdout" \
     -e "KONG_ADMIN_ACCESS_LOG=/dev/stdout" \
     -e "KONG_PROXY_ERROR_LOG=/dev/stderr" \
     -e "KONG_ADMIN_ERROR_LOG=/dev/stderr" \
     -e "KONG_ADMIN_LISTEN=0.0.0.0:8001, 0.0.0.0:8444 ssl" \
     -p 8000:8000 \
     -p 8443:8443 \
     -p 8001:8001 \
     -p 8444:8444 \
     kong:latest
```

#### 2.1.5 测试 Kong

```shell
curl -i http://localhost:8001/
```

### 2.2 Docker-compose 方式

#### 2.2.1 定义 docker-compose 文件

```yaml
version: '2.1'

volumes:
  kong_data: {}

networks:
  kong-net:

services:
  kong-migrations:
    image: '${KONG_DOCKER_TAG:-kong:latest}'
    command: kong migrations bootstrap
    depends_on:
      db:
        condition: service_healthy
    environment:
      KONG_DATABASE: postgres
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_HOST: db
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
    networks:
      - kong-net
    restart: on-failure

  kong-migrations-up:
    image: '${KONG_DOCKER_TAG:-kong:latest}'
    command: kong migrations up && kong migrations finish
    depends_on:
      db:
        condition: service_healthy
    environment:
      KONG_DATABASE: postgres
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_HOST: db
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
    networks:
      - kong-net
    restart: on-failure

  kong:
    image: '${KONG_DOCKER_TAG:-kong:latest}'
    user: '${KONG_USER:-kong}'
    depends_on:
      db:
        condition: service_healthy
    environment:
      KONG_ADMIN_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ERROR_LOG: /dev/stderr
      KONG_ADMIN_LISTEN: '0.0.0.0:8001, 0.0.0.0:8444 ssl'
      KONG_CASSANDRA_CONTACT_POINTS: db
      KONG_DATABASE: postgres
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_HOST: db
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
      KONG_PROXY_ACCESS_LOG: /dev/stdout
      KONG_PROXY_ERROR_LOG: /dev/stderr
    networks:
      - kong-net
    ports:
      - '8000:8000/tcp'
      - '8001:8001/tcp'
      - '8443:8443/tcp'
      - '8444:8444/tcp'
    healthcheck:
      test: ['CMD', 'kong', 'health']
      interval: 10s
      timeout: 10s
      retries: 10
    restart: on-failure

  db:
    image: postgres:9.6
    environment:
      POSTGRES_DB: ${KONG_PG_DATABASE:-kong}
      POSTGRES_PASSWORD: ${KONG_PG_PASSWORD:-kong}
      POSTGRES_USER: ${KONG_PG_USER:-kong}
    healthcheck:
      test: ['CMD', 'pg_isready', '-U', '${KONG_PG_USER:-kong}']
      interval: 30s
      timeout: 30s
      retries: 3
    restart: on-failure
    stdin_open: true
    tty: true
    networks:
      - kong-net
    volumes:
      - kong_data:/var/lib/postgresql/data

  konga:
    image: pantsel/konga
    environment:
      TOKEN_SECRET: yuchou
      NODE_ENV: development
      DB_ADAPTER: postgres
      DB_HOST: db
      DB_PORT: 5432
      DB_USER: ${KONG_PG_USER:-kong}
      DB_PASSWORD: ${KONG_PG_PASSWORD:-kong}
      DB_DATABASE: ${KONG_PG_DATABASE:-kong}
    ports:
      - 8080:1337
    networks:
      - kong-net
    depends_on:
      db:
        condition: service_healthy
```

#### 2.2.2 初始化和启动

```shell
docker-compose up

curl -i http://localhost:8001/
```

## 3. 基础使用

### 3.1 基础命令

```shell
kong migrations bootstrap /usr/local/kong/kong.conf
kong start -c /usr/local/kong/kong.conf
kong stop
kong reload
```

### 3.2 配置一个服务

#### 3.2.1 添加一个服务

```shell
curl -i -X POST \
  --url http://localhost:8001/services/ \
  --data 'name=example-service' \
  --data 'url=http://mockbin.org'
```

#### 3.2.2 为服务添加路由

```shell
curl -i -X POST \
  --url http://localhost:8001/services/example-service/routes \
  --data 'hosts[]=example.com'
```

#### 3.2.3 测试服务

```shell
curl -i -X GET \
  --url http://localhost:8000/ \
  --header 'Host: example.com'
```

## 4. 示例

### 4.1 添加一个服务

#### 4.1.1 添加一个服务和路由

```shell
curl -i -XPOST \
--url http://localhost:8001/services/ \
--data 'name=example-service' \
--data 'host=10.0.0.5'

curl -i -X POST \
--url http://localhost:8001/services/t1-service/routes \
--data 'name=example-route'
--data 'hosts[]=example.com' \
--data 'paths[]=/' \
--data 'preserve_host=true'
```

#### 4.1.2 检查服务、路由及测试

```shell
curl -i -XGET \
--url http://localhost:8001/services/example-service

curl -i -XGET \
--url http://localhost:8001/services/example-service/routes

curl -i -XGET \
--url http://localhost:8001/routes/example-route

curl -i -X GET \
--url http://localhost:8000/ \
--header 'Host: example.com'
```

#### 4.1.3 删除服务和路由

```shell

curl -i -XDELETE \
--url http://localhost:8001/routes/example-route

curl -i -XDELETE \
--url http://localhost:8001/services/example-service

```

### 4.2 添加一个服务(负载均衡)

#### 4.2.1 创建一个 upstream

```shell
curl -X POST http://localhost:8001/upstreams \
    --data "name=address.v1.service"
```

#### 4.2.2 给 upstream 添加两个 target

```shell
#
curl -X POST http://localhost:8001/upstreams/address.v1.service/targets \
    --data "target=10.0.0.5:80"
curl -X POST http://localhost:8001/upstreams/address.v1.service/targets \
    --data "target=10.0.0.6:80" \

```

#### 4.2.3 创建一个上游作为目标的 Service

```shell
curl -X POST http://localhost:8001/services/  \
    --data "name=example-service"  \
    --data "host=address.v1.service" \
    --data "path=/"
```

#### 4.2.4 为 Service 添加 Route

```shell
curl -X POST http://localhost:8001/services/example-service/routes/ \
    --data "name=example-route"
    --data "hosts[]=example.com"
    --data "hosts[]=admin-example.com"

curl -X DELETE http://localhost:8001/services/example-service/routes/example-route
```

## 参考资料

> [开源 API 网关系统（Kong 教程）入门到精通](https://www.jianshu.com/p/a68e45bcadb6)
