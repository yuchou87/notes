# kong 使用

## 安装(kong)

### docker-compose.yaml

```yaml
version: '3.1'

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
      KONG_PG_HOST: db
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong@123}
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
      KONG_PG_HOST: db
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong@123}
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
      KONG_DATABASE: postgres
      KONG_PG_HOST: db
      KONG_PG_DATABASE: ${KONG_PG_DATABASE:-kong}
      KONG_PG_USER: ${KONG_PG_USER:-kong}
      KONG_PG_PASSWORD: ${KONG_PG_PASSWORD:-kong@123}
      KONG_PROXY_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ERROR_LOG: /dev/stderr
      KONG_PROXY_ERROR_LOG: /dev/stderr
      KONG_ADMIN_LISTEN: '0.0.0.0:8001, 0.0.0.0:8444 ssl'
    networks:
      - kong-net
    ports:
      - '80:8000/tcp'
      - '443:8443/tcp'
      - '8001:8001/tcp'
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
      POSTGRES_PASSWORD: ${KONG_PG_PASSWORD:-kong@123}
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
```

### 启动

```bash
docker-compose pull
docker-compose up -d
```

### 检查kong

```bash
http :8001

http :8001/services

```

## kong使用

### 快速上手

```bash
# 1. 创建一个服务
http POST :8001/services \
  name=yctest_service \
  url='https://httpbin.org'

http :8001/services/yctest.com_service

# 2. 创建路由
http POST :8001/services/yctest.com_service/routes \
  paths:='["/mock"]' \
  name=mocking

# 3. 测试接口
http http://localhost/mock/get
```

### 创建一个mock地址

> [mock接口](https://mockbin.com/bin/2d90cca8-32b8-47a5-981a-e9fe7605c14d)

```bash
# 1. 创建一个mock服务
http DELETE :8001/services/mock_service

http POST :8001/services \
  name=mock_service \
  url='https://mockbin.com/bin/2d90cca8-32b8-47a5-981a-e9fe7605c14d'

http :8001/services/mock_service

# 2. 创建路由
http POST :8001/services/mock_service/routes \
  paths:='["/mocktest"]' \
  name=mocktest

http POST :8001/services/mock_service/routes \
  paths:='["/mktest/hello"]' \
  name=mocktest_hello

http :8001/services/mock_service/routes

# 3. 测试接口
http http://localhost/mocktest

http http://localhost/mktest/hello
```

### https支持

#### 安装CA证书

```bash
# 1. 查看CA证书
http :8001/ca_certificates

# 2. 添加自签名的CA证书
http POST :8001/ca_certificates cert=@~/openssl/rootCA.crt
```

#### 安装mock域名服务证书

```bash
http :8001/certificates
http DELETE :8001/certificates/yctest.com

# 添加mock域名证书
http POST :8001/certificates cert=@~/openssl/server.crt key=@~/openssl/server.key snis:='["yctest.com"]'
```

#### HTTPS路由

```bash
# 1. 配置服务
http POST :8001/services \
  name=mock_hello \
  url='https://mockbin.com/bin/2d90cca8-32b8-47a5-981a-e9fe7605c14d'

# 2. 配置路由
http POST :8001/services/mock_hello/routes \
  paths:='["/https/mock/hello"]' \
  name=https_mock_hello \
  hosts:='["yctest.com"]'

# http POST :8001/services \
#   name=mock_hello \
#   url='https://mockbin.com/bin/2d90cca8-32b8-47a5-981a-e9fe7605c14d' \
#   tls_verify:=false
#   ca_certificates:='["b783971f-3871-4038-9401-6ca0d4fa549a"]'

# http PATCH :8001/services/mock_hello \
#   ca_certificates:='["b783971f-3871-4038-9401-6ca0d4fa549a"]'

# http PATCH :8001/services/mock_hello/routes/https_mock_hello \
#   snis:='["yctest.com"]'

http https://yctest.com/https/mock/hello
```

#### 恢复测试

```bash
http DELETE :8001/services/mock_hello/routes/https_mock_hello
http DELETE :8001/services/mock_hello
http DELETE :8001/certificates/
```

## 参考资料

- [Install Kong Gateway on Docker](https://docs.konghq.com/gateway/2.8.x/install-and-run/docker/)
- [Expose your Services with Kong Gateway](https://docs.konghq.com/gateway/2.8.x/get-started/comprehensive/expose-services/)
