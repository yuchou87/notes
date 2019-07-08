# 编写 Dockerfile

```dockerfile
FROM python2

RUN mkdir -p /data

ADD index.py /data/index.py
ADD requirements.txt /data/requirements.txt

WORKDIR /data

RUN pip install --timeout 30 --index https://pypi.douban.com/simple/ -r /data/requirements.txt

EXPOSE 8000

CMD gunicorn -b 0.0.0.0:8000 index:app --access-logfile /dev/stdout --error-logfile /dev/stderr
```

# Push 镜像到仓库

```shell
$ docker build -t gtest .
$ docker tag gtest registry.registry:5000/gtest
$ docker push registry.registry:5000/gtest
```

# 部署容器

## Docker-compose.yml

```yaml
version: "2"
services:
  gtest:
    image: registry.registry:5000/gtest
    stdin_open: true
    tty: true
    ports:
      - 18000:8000/tcp
    labels:
      io.rancher.container.pull_image: always
```

## Rancher-compose.yml

```yaml
version: "2"
services:
  gtest:
    scale: 1
    start_on_create: true
```

```shell
$ rancher up -d -s test
```

# 使用 Kong 配置 http 接口

## 添加接口

```shell
$ curl -X DELETE http://localhost:8001/apis/gtest
$ curl -X POST http://localhost:8001/apis \
  -d "name=gtest" \
  -d "hosts=gtest.test.com" \
  -d "upstream_url=http://gtest.test:8000"
```

## 测试接口

```shell
$ curl -i -X GET --url http://gtest.test.com:8000/ --header 'Host: gtest.test.com'
```

# 使用 Kong 配置 https 接口

## 证书配置

```shell
# Let's create the private server key
$ openssl genrsa -des3 -out server.key 2048

# Now we create a certificate signing request
$ openssl req -new -key server.key -out server.csr -sha256

# Remove the passphrase
$ cp server.key server.key.org
$ openssl rsa -in server.key.org -out server.key

# Signing the SSL certificate
$ openssl x509 -req -in server.csr -signkey server.key -out server.crt -sha256
```

## 添加证书和接口

```shell
$ curl -X DELETE http://localhost:8001/certificates/gtest.test.com
$ curl -X POST http://localhost:8001/certificates \
  -F "cert=@server.crt" \
  -F "key=@server.key" \
  -F "snis=gtest.test.com"
$ curl -X DELETE http://localhost:8001/apis/gtest
$ curl -X POST http://localhost:8001/apis \
  -d "name=gtest" \
  -d "hosts=gtest.test.com" \
  -d "https_only=true" \
  -d "upstream_url=http://gtest.test:8000"
```

## 接口测试

```shell
$ curl -i -k -v https://gtest.test.com:8443/ -H "Host: gtest.test.com"
* About to connect() to gtest.test.com port 8443 (#0)
*   Trying 10.10.0.62...
* Connected to gtest.test.com (10.10.0.62) port 8443 (#0)
* Initializing NSS with certpath: sql:/etc/pki/nssdb
* skipping SSL peer certificate verification
* SSL connection using TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384
* Server certificate:
* 	subject: E=xfufo@qq.com,CN=test.com,OU=16youlu,O=16youlu,L=NanChang,ST=JiangXi,C=CN
* 	start date: Oct 26 07:27:21 2017 GMT
* 	expire date: Nov 25 07:27:21 2017 GMT
* 	common name: test.com
* 	issuer: E=xfufo@qq.com,CN=test.com,OU=16youlu,O=16youlu,L=NanChang,ST=JiangXi,C=CN
> GET / HTTP/1.1
> User-Agent: curl/7.29.0
> Accept: */*
> Host: gtest.test.com
>
< HTTP/1.1 200 OK
HTTP/1.1 200 OK
```
