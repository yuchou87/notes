# OpenResty 开发笔记

## 1.开发环境配置

### 1.1 ubuntu

```shell
apt-get install libreadline-dev libncurses5-dev libpcre3-dev \
    libssl-dev perl make build-essential
```

### 1.2 下载源代码

```shell
wget https://openresty.org/download/openresty-1.15.8.2.tar.gz
tar zxvf openresty-1.15.8.2.tar.gz
cd openresty-1.15.8.2
```

### 1.3 编译

```shell
./configure --prefix=/opt/openresty \
             --with-luajit \
             --without-http_redis2_module \
             --with-http_iconv_module
make && sudo make install
```

### 1.4 测试和启动

```shell
export PATH=/opt/openresty/nginx/sbin:$PATH

nginx -v
nginx version: openresty/1.15.8.2
```

## 2. 开发基础

### 2.1 源代码目录结构

### 2.2 核心模块

#### 2.2.1 ndk_http_module

> 1. Openresty 的基础模块，全名位 Nginx Development Kit，顾名思义时一个开发工具包，如 ngx_http_lua_module 等模块提供通用功能。
>
> 2. 通过--without-ngx_devel_kit_module 禁用模块

#### 2.2.2 ngx_http_lua_module

> 1. Openresty 提供 http 服务 lua 编程能力的核心模块，在所有阶段、过滤、负载均衡等允许用 lua 语言处理请求
>
> 2. 通过--without-http_lua_module 禁用模块

#### 2.2.3 ngx_http_lua_upstream_module

> 1. 作为 ngx_http_lua_module 模块的补充，为 lua 编程提供更多的关于 upstream 管理的 API
>
> 2. 通过--without-http_lua_upstream_module 禁用模块

#### 2.2.4 ngx_stream_lua_module

> 1. Openresty 提供四层 TCP/UDP 服务 lua 编程能力的核心模块，允许用 lua 语言处理请求
>
> 2. 通过--without-stream_lua_module 禁用模块

### 2.3 HelloWorld 示例

```shell
cd  ~/openresty
mkdir -p helloworld/{logs,conf}
tee -a helloworld/conf/nginx.conf <<EOF
worker_processes  1;
error_log logs/error.log;
events {
    worker_connections 1024;
}

http {
    server {
        listen 6699;
        location / {
            default_type text/html;

            content_by_lua_block {
                ngx.say("HelloWorld")
            }
        }
    }
}
EOF

nginx -p ~/openresty/helloworld
ps -ef | grep helloworld

curl http://localhost:6699 -i
HTTP/1.1 200 OK
Server: openresty/1.15.8.2
Date: Sun, 01 Mar 2020 12:51:04 GMT
Content-Type: text/html
Transfer-Encoding: chunked
Connection: keep-alive

HelloWorld

```

### 2.4 执行过程

```shell
cd  ~/openresty
mkdir -p fullconf/{logs,conf}
tee -a fullconf/conf/nginx.conf <<EOF
master_process on;

worker_processes 1;

error_log logs/error.log warn;
pid logs/nginx.pid;

worker_rlimit_nofile 20480;

events {
    accept_mutex off;
    worker_connections 10620;
}

worker_shutdown_timeout 3;

http {
    lua_package_path       './?.lua;./?/init.lua;;;';
    lua_package_cpath      ';;';

    # 当Nginx主进程（如果有的话）加载Nginx配置文件时，运行Lua代码。
    init_by_lua_block {
      ngx.log(ngx.ERR, "init_by_lua*")
    }

    # 在Nginx主进程启用时，在每个Nginx工作进程启动时运行指定的Lua代码
    init_worker_by_lua_block {
      ngx.log(ngx.ERR, "init_worker_by_lua*")
    }

    upstream backend {
      server 0.0.0.1;
      # 负载均衡时可以做的事情
      balancer_by_lua_block {
        ngx.log(ngx.ERR, "balancer_by_lua*")
      }

      keepalive 32;
    }

    server {
        listen 9080;
        access_log off;

        location / {
            set $upstream_scheme             'http';
            set $upstream_host               $host;
            set $upstream_upgrade            '';
            set $upstream_connection         '';
            set $upstream_uri                '';

            # 流程分支处理判断变量初始化
            set_by_lua_block $a {
              ngx.log(ngx.ERR, "set_by_lua*")
            }

            # 转发、重定向、缓存等功能(例如特定请求代理到外网)
            rewrite_by_lua_block {
              ngx.log(ngx.ERR, "rewrite_by_lua*")
            }

            # IP 准入、接口权限等情况集中处理(例如配合 iptable 完成简单防火墙)
            access_by_lua_block {
              ngx.log(ngx.ERR, "access_by_lua*")
            }

            proxy_http_version 1.1;
            proxy_set_header   Host              $upstream_host;
            proxy_set_header   Upgrade           $upstream_upgrade;
            proxy_set_header   Connection        $upstream_connection;
            proxy_set_header   X-Real-IP         $remote_addr;
            proxy_pass_header  Server;
            proxy_pass_header  Date;
            proxy_pass         $upstream_scheme://backend$upstream_uri;

            # 内容生成
            content_by_lua_block {
              ngx.log(ngx.ERR, "content_by_lua*")
            }

            # 响应头部过滤处理(例如添加头部信息)
            header_filter_by_lua_block {
              ngx.log(ngx.ERR, "header_filter_by_lua*")
            }

            # 响应体过滤处理(例如完成应答内容统一成大写)
            body_filter_by_lua_block {
              ngx.log(ngx.ERR, "body_filter_by_lua*")
            }

            # 会话完成后本地异步完成日志记录(日志可以记录在本地，还可以同步到其他机器)
            log_by_lua_block {
                ngx.log(ngx.ERR, "log_by_lua*")
            }
        }
    }
}
EOF

nginx -p ~/openresty/fullconf

tail -f logs/error.log
curl http://localhost:9080
```

## 参考资料

> [OpenResty 最佳实践](https://moonbingbing.gitbooks.io/openresty-best-practices/openresty/install_on_ubuntu.html)
>
> [Nginx 教程](https://openresty.org/download/agentzh-nginx-tutorials-zhcn.html)
>
> [OpenResty 官方教程](https://openresty.org/cn/)
>
> [docker-openresty](https://github.com/openresty/docker-openresty)
>
> [lua-nginx-module](https://github.com/openresty/lua-nginx-module)
>
> [nginx-api-for-lua](https://github.com/openresty/lua-nginx-module#nginx-api-for-lua)
>
> [lua-resty-core](https://github.com/openresty/lua-resty-core)
>
> [Kong 插件开发指南](https://www.jianshu.com/p/68457b42b84f)
>
> [Plugin Development - Introduction](https://docs.konghq.com/2.0.x/plugin-development/)
>
> [Go language support](https://docs.konghq.com/2.0.x/go/)
>
> [Openresty 指令集-上](https://www.jianshu.com/p/8e0877d69b39)
>
> [Openresty 指令集-下](https://www.jianshu.com/p/5d0c4ce39a26)
