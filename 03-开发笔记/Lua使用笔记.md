# Lua 使用笔记

## 1. 快速入门

### 1.1 安装 lua

```shell
curl -R -O http://www.lua.org/ftp/lua-5.4.0.tar.gz
tar zxf lua-5.4.0.tar.gz
cd lua-5.4.0
make all test
sudo make install
```

### 1.2 安装包管理

> [luarocks](https://luarocks.org/)

```shell
wget https://luarocks.org/releases/luarocks-3.3.1.tar.gz
tar zxpf luarocks-3.3.1.tar.gz
cd luarocks-3.3.1
./configure && make && sudo make install

# 安装luasocket
sudo luarocks install luasocket
sudo luarocks install kong
lua
```

## 2. kong 插件开发

### 2.1 开发环境配置

> [development-environment](https://github.com/Kong/kong-vagrant#development-environment)

```shell
# clone this repository
git clone https://github.com/Kong/kong-vagrant
cd kong-vagrant

# clone the Kong repo (inside the vagrant one)
git clone https://github.com/Kong/kong

# only if you want to develop a custom plugin, also clone the plugin template
git clone https://github.com/Kong/kong-plugin

# build a box with a folder synced to your local Kong and plugin sources
vagrant up

# ssh into the Vagrant machine, and setup the dev environment
vagrant ssh
cd /kong
make dev

# only if you want to run the custom plugin, tell Kong to load it
export KONG_PLUGINS=bundled,myplugin
# if you are running Kong < 0.14.0, run this instead:
# $ export KONG_CUSTOM_PLUGINS=myplugin

# startup kong: while inside '/kong' call `kong` from the repo as `bin/kong`!
# we will also need to ensure that migrations are up to date
cd /kong
bin/kong migrations bootstrap
# if you are running Kong < 0.15.0, run this instead of bootstrap:
# $ bin/kong migrations up
bin/kong start
```

### 2.2 开发环境测试插件

```shell
curl http://localhost:8001 | jq .


curl -i -X POST \
  --url http://localhost:8001/services/ \
  --data 'name=mockbin' \
  --data 'url=http://mockbin.org/request'

curl -i -X POST \
  --url http://localhost:8001/services/mockbin/routes \
  --data 'paths=/'

# 添加自定义插件
curl -i -X POST \
  --url http://localhost:8001/services/mockbin/plugins \
  --data 'name=myplugin'

# 测试请求
curl -i http://localhost:8000
```

### 2.3 测试 Kong 和自定义插件

#### 2.3.1 测试 kong

```shell
vagrant ssh
cd /kong
make lint
bin/busted
bin/busted -v -o gtest
```

#### 2.3.2 测试自定义插件

```shell
vagrant ssh
cd /kong-plugin
luacheck .

cd /kong
bin/busted /kong-plugin/spec
```

### 2.4 查看日志

```shell
vagrant ssh -c "tail -F /kong/servroot/logs/error.log"

tail -f /kong/servroot/logs/error.log
tail -f /kong/servroot/logs/access.log
```

## 3. Todo

## 4. 参考资料

> [nginx_log_analysis](https://github.com/leehomewl/nginx_log_analysis)
>
> [lua-resty-http](https://github.com/ledgetech/lua-resty-http)
>
> [plugin-development](https://docs.konghq.com/2.1.x/plugin-development/)
>
> [kong-pdk](https://docs.konghq.com/2.1.x/pdk/)
>
> [kafka-log](https://docs.konghq.com/hub/kong-inc/kafka-log/)
>
> [插件中心](https://docs.konghq.com/hub/)
