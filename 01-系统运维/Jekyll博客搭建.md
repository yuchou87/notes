# 安装nginx

```shell
$ sudo apt install nginx
$ sudo systemctl enable nginx
$ sudo systemctl start nginx
```

# 证书申请

## 安装acme.sh

```shell
$ sudo -i
$ curl  https://get.acme.sh | sh
$ crontab -l
$ exit
```

## 配置http证书验证

```shell
$ sudo -i
$ mkdir -p /var/www/le_root/.well-known/acme-challenge
$ chown -R root:www-data /var/www/le_root
$ vi /etc/nginx/sites-enabled/default
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    # 添加路径
    location /.well-known/acme-challenge/ {
            alias /var/www/le_root/.well-known/acme-challenge/;
    }
}
$ systemcrl reload nginx
```

## 申请证书

```shell
$ acme.sh --issue -d yuchou87.com -d www.yuchou87.com -w /var/www/le_root --test    # 申请测试证书
$ acme.sh --issue -d yuchou87.com -d www.yuchou87.com -w /var/www/le_root --force   # 申请正式正式
[Sun Apr 15 00:45:46 UTC 2018] Multi domain='DNS:yuchou87.com,DNS:www.yuchou87.com'
[Sun Apr 15 00:45:46 UTC 2018] Getting domain auth token for each domain
[Sun Apr 15 00:45:46 UTC 2018] Getting webroot for domain='yuchou87.com'
[Sun Apr 15 00:45:46 UTC 2018] Getting new-authz for domain='yuchou87.com'
[Sun Apr 15 00:45:47 UTC 2018] The new-authz request is ok.
[Sun Apr 15 00:45:47 UTC 2018] Getting webroot for domain='www.yuchou87.com'
[Sun Apr 15 00:45:47 UTC 2018] Getting new-authz for domain='www.yuchou87.com'
[Sun Apr 15 00:45:48 UTC 2018] The new-authz request is ok.
[Sun Apr 15 00:45:48 UTC 2018] Verifying:yuchou87.com
[Sun Apr 15 00:45:51 UTC 2018] Pending
[Sun Apr 15 00:45:53 UTC 2018] Pending
[Sun Apr 15 00:45:56 UTC 2018] Pending
[Sun Apr 15 00:45:58 UTC 2018] Pending
[Sun Apr 15 00:46:00 UTC 2018] Success
[Sun Apr 15 00:46:00 UTC 2018] Verifying:www.yuchou87.com
[Sun Apr 15 00:46:03 UTC 2018] Pending
[Sun Apr 15 00:46:06 UTC 2018] Success
[Sun Apr 15 00:46:06 UTC 2018] Verify finished, start to sign.
[Sun Apr 15 00:46:07 UTC 2018] Cert success.
-----BEGIN CERTIFICATE-----
# 证书信息
-----END CERTIFICATE-----
[Sun Apr 15 00:46:07 UTC 2018] Your cert is in  /root/.acme.sh/yuchou87.com/yuchou87.com.cer 
[Sun Apr 15 00:46:07 UTC 2018] Your cert key is in  /root/.acme.sh/yuchou87.com/yuchou87.com.key 
[Sun Apr 15 00:46:07 UTC 2018] The intermediate CA cert is in  /root/.acme.sh/yuchou87.com/ca.cer 
[Sun Apr 15 00:46:07 UTC 2018] And the full chain certs is there:  /root/.acme.sh/yuchou87.com/fullchain.cer 
```

## 安装证书

```shell
$ mkdir -p /etc/nginx/certs/yuchou87.com
$ acme.sh --install-cert -d yuchou87.com \
> --cert-file /etc/nginx/certs/yuchou87.com/cert \
> --key-file /etc/nginx/certs/yuchou87.com/key \
> --fullchain-file /etc/nginx/certs/yuchou87.com/fullchain \
> --reloadcmd "systemctl reload nginx.service"
[Sun Apr 15 00:48:25 UTC 2018] Installing cert to:/etc/nginx/certs/yuchou87.com/cert
[Sun Apr 15 00:48:25 UTC 2018] Installing key to:/etc/nginx/certs/yuchou87.com/key
[Sun Apr 15 00:48:25 UTC 2018] Installing full chain to:/etc/nginx/certs/yuchou87.com/fullchain
[Sun Apr 15 00:48:25 UTC 2018] Run reload cmd: systemctl reload nginx.service
[Sun Apr 15 00:48:25 UTC 2018] Reload success
```

# 部署Jekyll

## Jekyll容器

```shell
$ gem install jekyll bundler
$ jekyll new website
$ cd website
$ bundle exec jekyll serve

$ cat Dockerfile
FROM debian:latest
MAINTAINER yuchou "yuchou87@gmail.com"

RUN apt-get -qq update \
    && apt-get -qq install ruby ruby-dev build-essential nodejs \
    && apt-get clean

RUN echo "gem: --no-ri --no-rdoc" > ~/.gemrc \
    && gem install jekyll bundler

COPY entrypoint.sh /entrypoint.sh

RUN mkdir -p /data \
    && mkdir -p /var/jekyll \
    && chmod +x /entrypoint.sh

VOLUME /data
VOLUME /var/jekyll

WORKDIR /data

CMD ["jekyll", "--help"]
ENTRYPOINT [ "/entrypoint.sh" ]

$ cat entrypoint.sh
#!/bin/bash

set -e

exec "$@"

$ docker build -t jekyll .
$ docker run --rm \
--volume="$PWD/site:/data" \
--volume="/var/www/html:/var/jekyll" \
-it jekyll:v4 \
jekyll new /data

$ docker run --rm \
--volume="$PWD/site:/data" \
--volume="/var/www/html:/var/jekyll" \
-it jekyll:v4 \
jekyll build -d /var/jekyll
```

## Jekyll容器制作

```shell
$ vi /etc/docker/daemon.json
{
"registry-mirrors": ["https://registry.docker-cn.com"]
}

$ systemctl enable docker.service
$ systemctl start docker.service
$ docker build -t jekyll .
```