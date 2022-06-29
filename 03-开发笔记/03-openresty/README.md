# Openresty配置

## 思路

- 服务端
  - 生成自签名的证书
  - 使用自签名的证书，配置nginx反向代理 `https://yctest.com/get` -> proxy to `https://httpbin.org`，实际可换成`kong`
- 客户端(linux)
  - 修改本地hosts文件
  - 信任服务端生成的根证书

## 服务端

### 自签名证书

#### 生成root证书

```bash
mkdir openssl && cd openssl

openssl req -x509 \
            -sha256 -days 356 \
            -nodes \
            -newkey rsa:2048 \
            -subj "/CN=yctest.com/C=CN/L=GuangDong" \
            -keyout rootCA.key -out rootCA.crt
```

#### 创建自签名证书

```bash
# 1. Create the Server Private Key
openssl genrsa -out server.key 2048

# 2. Create Certificate Signing Request Configuration
cat > csr.conf <<EOF
[ req ]
default_bits = 2048
prompt = no
default_md = sha256
req_extensions = req_ext
distinguished_name = dn

[ dn ]
C = CN
ST = GuangDong
L = ShenZhen
O = yctest
OU = yctest
CN = yctest.com

[ req_ext ]
subjectAltName = @alt_names

[ alt_names ]
DNS.1 = yctest.com
DNS.2 = www.yctest.com
IP.1 = 175.178.160.241
EOF

# 3. Generate Certificate Signing Request (CSR) Using Server Private Key
openssl req -new -key server.key -out server.csr -config csr.conf

# 4. Create a external file
cat > cert.conf <<EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = yctest.com
DNS.2 = www.yctest.com
EOF

# 5. Generate SSL certificate With self signed CA
openssl x509 -req \
    -in server.csr \
    -CA rootCA.crt -CAkey rootCA.key \
    -CAcreateserial -out server.crt \
    -days 365 \
    -sha256 -extfile cert.conf
```

### 配置nginx反向代理

#### 配置nginx

```text
worker_processes  1;


events {
    worker_connections  1024;
}


http {
    include       mime.types;
    default_type  application/octet-stream;

    sendfile        on;

    keepalive_timeout  65;

    server {
      listen 80 default_server;

      server_name _;

      return 301 https://$host$request_uri;
    }

    server {
      listen              443 ssl;
      server_name         yctest.com;
      ssl_certificate     /home/ubuntu/openssl/server.crt;
      ssl_certificate_key /home/ubuntu/openssl/server.key;
      ssl_protocols       TLSv1 TLSv1.1 TLSv1.2;
      ssl_ciphers         HIGH:!aNULL:!MD5;

      ssl_certificate_by_lua_block {
          local ssl = require "ngx.ssl"
          ngx.log(ngx.ERR, "hello yuchou")
          name, err = ssl.server_name()
          if not name then
            ngx.log(ngx.ERR, "failed to parse name: ", err)
          end
          ngx.log(ngx.ERR, "server_name: ", name)
      }

      location / {
          root   html;
          index  index.html index.htm;
      }

      location /get {
        proxy_pass https://httpbin.org;
        proxy_pass_request_headers      on;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
      }

      location ^~ /.well-known/acme-challenge/ {
          default_type "text/plain";
          root         html;
      }

      location = /.well-known/acme-challenge/ {
          return 404;
      }

      error_page   500 502 503 504  /50x.html;
      location = /50x.html {
          root   html;
      }

    }

}
```

#### 启动服务

```bash
openresty -t
openresty -s reload
```

## 客户端

### 修改本地hosts文件

```bash
cat /etc/hosts
193.123.255.82 yctest.com
```

### 安装rootCA.crt证书到linux

```bash
cp ~/openssl/rootCA.crt /etc/pki/ca-trust/source/anchors
update-ca-trust
```

### 测试请求

```bash
curl https://yctest.com/get
{
  "args": {},
  "headers": {
    "Accept": "*/*",
    "Host": "yctest.com",
    "User-Agent": "curl/7.29.0",
    "X-Amzn-Trace-Id": "Root=1-62bb11fa-2e4e37c2068ec07b3ef5a862"
  },
  "origin": "34.143.217.25, 193.123.255.82",
  "url": "https://yctest.com/get"
}
```

## 参考资料

1. [证书各个字段的含义](https://www.cnblogs.com/iiiiher/p/8085698.html)
2. [How to Create Self-Signed Certificates using OpenSSL](https://devopscube.com/create-self-signed-certificates-openssl/)
3. [macOS添加证书](https://juejin.cn/post/6863357013658632199)
