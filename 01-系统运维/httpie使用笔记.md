# HTTPie 使用笔记

## 1. 快速入门

### 1.1 安装

```bash
brew install httpie

apt install httpie

# 默认保存在用户的.local/bin目录
pip3 install httpie --user
```

### 1.2 使用

```bash
http --version
http https://httpie.org/hello

# PUT 示例
http PUT httpbin.org/put X-API-Token:123 name=John

# 提交表单
http -f POST httpbin.org/post hello=World

# 详情输出
http -v httpbin.org/get

# 离线请求
http --offline httpbin.org/post hello=offline

# github 请求示例
http -a USERNAME POST https://api.github.com/repos/jakubroztocil/httpie/issues/83/comments body='HTTPie is awesome! :heart:'

# 文件重定向
http httpbin.org/post < files/data.json

# 文件下载
http httpbin.org/image/png > image.png

# 自定义Host
http httpbin.org/get Host:example.com
```

## 2. 请求

### 2.1 请求方法

> 请求不带数据则默认为 `GET` 否则为 `POST`

```bash
# DELETE /delete HTTP/1.1
http DELETE httpbin.org/delete

```

### 2.2 请求模式

> `http` 命令为 http 请求，`https` 命令为 https 请求

```bash
http example.org

https example.org
```

### 2.3 请求参数

```bash
# GET /search/repositories?q=httpie&per_page=1 HTTP/1.1
http https://api.github.com/search/repositories q==httpie per_page==1
```

### 2.3 localhost 简写

```bash
# GET /foo HTTP/1.1
# Host: localhost
http :/foo

# GET /bar HTTP/1.1
# Host: localhost:3000
http :3000/bar

# GET / HTTP/1.1
# Host: localhost
http :
```

### 2.4 请求格式

| Item Type                                          | Description                                                                                                                                                                             |
| -------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| HTTP Headers `Name:Value`                          | Arbitrary HTTP header, e.g. `X-API-Token:123`.                                                                                                                                          |
| URL parameters `name==value`                       | Appends the given name/value pair as a query string parameter to the URL. The `==` separator is used.                                                                                   |
| Data Fields `field=value`, `field=@file.txt`       | Request data fields to be serialized as a JSON object (default), or to be form-encoded (`--form, -f`).                                                                                  |
| Raw JSON fields `field:=json`, `field:=@file.json` | Useful when sending JSON and one or more fields need to be a `Boolean`, `Number`, nested `Object`, or an `Array`, e.g., `meals:='["ham","spam"]'` or `pies:=[1,2,3]` (note the quotes). |
| Form File Fields `field@/dir/file`                 | Only available with `--form, -f`. For example `screenshot@~/Pictures/img.png`. The presence of a file field results in a `multipart/form-data` request.                                 |

## 3. JSON

### 3.1 默认行为

> 默认请求值
>
> | `Content-Type` | `application/json`            |
> | -------------- | ----------------------------- |
> | `Accept`       | `application/json, */*;q=0.5` |

```bash
http PUT httpbin.org/put name=John email=john@example.org
```

### 3.2 显式 JSON

```bash
http POST http://httpbin.org/post --json -v
http POST http://httpbin.org/post -j -v
http POST http://httpbin.org/post  Accept:'application/json, */*;q=0.5' -v
```

### 3.3 非标准 JSON 格式

> 非标准 JSON 字段使用 `:=` 分割，`text` 和 `raw JSON` 使用 `=@` 和 `:=@`

```bash
http PUT httpbin.org/put \
    name=John \                        # String (default)
    age:=29 \                          # Raw JSON — Number
    married:=false \                   # Raw JSON — Boolean
    hobbies:='["http", "pies"]' \      # Raw JSON — Array
    favorite:='{"tool": "HTTPie"}' \   # Raw JSON — Object
    bookmarks:=@files/data.json \      # Embed JSON file
    description=@files/text.txt        # Embed text file
```

### 3.4 复杂 JSON

```bash
echo '{"hello": "world"}' | http POST httpbin.org/post

http POST httpbin.org/post < files/data.json
```

## 4. 表单

> 参数 `--form, -f`，默认 `Content-Type` 为 `application/x-www-form-urlencoded; charset=utf-8`

### 4.1 常规表单

```bash
# POST /post HTTP/1.1
# Content-Type: application/x-www-form-urlencoded; charset=utf-8

# name=John+Smith

http --form POST httpbin.org/post name='John Smith'
```

### 4.2 文件上传

```bash
# <form enctype="multipart/form-data" method="post" action="http://example.com/jobs">
#     <input type="text" name="name" />
#     <input type="file" name="cv" />
# </form>
# 默认 Content-Type 为 multipart/form-data
http -f POST httpbin.org/post name='John Smith' cv@~/files/data.xml

# 指定 Content-Type
http -f POST httpbin.org/post name='John Smith' cv@'~/files/data.bin;type=application/pdf'
```

## 5. HTTP headers

> 使用 `Header:Value` 格式

### 5.1 Headers 示例

```bash
http httpbin.org/headers  User-Agent:Bacon/1.0  'Cookie:valued-visitor=yes;foo=bar'  \
    X-Foo:Bar  Referer:https://httpie.org/
# GET /headers HTTP/1.1
# Accept: */*
# Accept-Encoding: gzip, deflate
# Cookie: valued-visitor=yes;foo=bar
# Host: httpbin.org
# Referer: https://httpie.org/
# User-Agent: Bacon/1.0
# X-Foo: Bar
```

### 5.2 默认请求 Headers

```bash
# GET / HTTP/1.1
# Accept: */*
# Accept-Encoding: gzip, deflate
# User-Agent: HTTPie/<version>
# Host: <taken-from-URL>
```

### 5.3 空 Headers 和不设置 header

```bash
# 使用Header: 设置空headers
http httpbin.org/headers Accept: User-Agent:

# 使用 Header;设置header的空value
http httpbin.org/headers 'Header;'
```

### 5.4 限制响应的 headers

> 默认为 0，不限制

```bash
http --max-headers=100 httpbin.org/get
```

## 6. 离线模式

```bash
http --offline POST server.chess/api/games API-Key:ZZZ w=magnus b=hikaru t=180 i=2

http --offline MOVE server.chess/api/games/123 API-Key:ZZZ p=b a=R1a3 t=77

# 1. save a raw request to a file
http --offline POST httpbin.org/post hello=world > request.http
# 2. send it over the wire with, for example, the fantastic netcat tool
nc httpbin.org 80 < request.http
```

## 7. Cookies

```bash
# 单个cookie
http httpbin.org/cookies Cookie:sessionid=foo

# 多个cookies
http httpbin.org/cookies 'Cookie:sessionid=foo;another-cookie=bar'
```

## 8. 认证

> [认证插件](https://httpie.org/docs#auth-plugins)

| `--auth, -a`      | Pass a `username:password` pair as the argument. Or, if you only specify a username (`-a username`), you’ll be prompted for the password before the request is sent. To send an empty password, pass `username:`. The `username:password@hostname` URL syntax is supported as well (but credentials passed via `-a` have higher priority). |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `--auth-type, -A` | Specify the auth mechanism. Possible values are `basic` and `digest`. The default value is `basic` so it can often be omitted.                                                                                                                                                                                                             |

### 8.1 基本认证

```bash
http -a username:password httpbin.org/basic-auth/username/password
```

### 8.2 摘要授权

```bash
http -A digest -a username:password httpbin.org/digest-auth/httpie/username/password
```

### 8.3 密码提示

```bash
http -a username httpbin.org/basic-auth/username/password
```

### 8.4 空密码

```bash
http -a username: httpbin.org/headers
```

## 9. 重定向

### 9.1 Follow Location

> 使用 `follow, -F` 参数处理 `30x` 请求

```bash
http --follow httpbin.org/redirect/3
```

### 9.2 显示中间重定向响应

```bash
http --follow --all httpbin.org/redirect/3
```

### 9.3 限制最大重定向次数

```bash
http --follow --all --max-redirects=2 httpbin.org/redirect/3
```

## 10. 使用代理

### 10.1 代理示例

```bash
http --proxy=http:http://10.10.1.10:3128 --proxy=https:https://10.10.1.10:1080 example.org

http --proxy=http:http://user:pass@10.10.1.10:3128 example.org
```

### 10.2 使用环境变量

```bash
export HTTP_PROXY=http://10.10.1.10:3128
export HTTPS_PROXY=https://10.10.1.10:1080
export NO_PROXY=localhost,example.com
```

### 10.3 Socks

```bash
# pip install -U requests[socks]
http --proxy=http:socks5://user:pass@host:port --proxy=https:socks5://user:pass@host:port example.org
```

## 11. HTTPS

### 11.1 验证证书

```bash
http --verify=no https://httpbin.org/get
```

### 11.2 自定义 CA 证书

```bash
http --verify=/ssl/custom_ca_bundle https://example.org
```

### 11.3 使用客户端证书

```bash
http --cert=client.pem https://example.org

http --cert=client.crt --cert-key=client.key https://example.org
```

### 11.4 指定 SSL 版本

> 默认使用 `ssl2.3`

```bash
http --ssl=ssl3 https://vulnerable.example.org
```

### 11.5 SSL 算法

```bash
http --ciphers=ECDHE-RSA-AES128-GCM-SHA256  https://httpbin.org/get
```

## 12. 输出选项

> 默认只输出最后一个响应

| `--headers, -h` | Only the response headers are printed.                                                              |
| --------------- | --------------------------------------------------------------------------------------------------- |
| `--body, -b`    | Only the response body is printed.                                                                  |
| `--verbose, -v` | Print the whole HTTP exchange (request and response). This option also enables `--all` (see below). |
| `--print, -p`   | Selects parts of the HTTP exchange.                                                                 |

### 12.1 verbose 选型

```bash
http --verbose PUT httpbin.org/put hello=world
```

### 12.2 print 选型

| Character | Stands for       |
| --------- | ---------------- |
| `H`       | request headers  |
| `B`       | request body     |
| `h`       | response headers |
| `b`       | response body    |

```bash
http --print=Hh PUT httpbin.org/put hello=world
```

### 12.3 显示中间请求响应

```ba
http --all --follow httpbin.org/redirect/3

http -A digest -a foo:bar --all -p Hh -P H httpbin.org/digest-auth/auth/foo/bar
```

### 12.4 有条件的下载正文

```bash
http --headers PATCH httpbin.org/patch name = 'New Name'
```

## 13. 重定向输入

### 13.1 基本示例

```bash
# 文件输入
http PUT httpbin.org/put X-API-Token:123 < files/data.json

# 管道输入
grep '401 Unauthorized' /var/log/httpd/error_log | http POST httpbin.org/post
echo '{"name": "John"}' | http PATCH httpbin.org/patch X-API-Token:123
http GET https://api.github.com/repos/jakubroztocil/httpie | http POST httpbin.org/post
http httpbin.org/post <<<'{"name": "John"}'

# 使用cat
cat | http POST httpbin.org/post Content-Type:text/plain
- buy milk
- call parents
^D

# 使用pbpaste
pbpaste | http PUT httpbin.org/put
```

### 13.2 从文件读取

```bash
http PUT httpbin.org/put @files/data.xml
```

## 14. 控制台输出

### 14.1 颜色和格式

| `auto`    | Follows your terminal ANSI color styles. This is the default style used by HTTPie.                                                  |
| --------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `default` | Default styles of the underlying Pygments library. Not actually used by default by HTTPie. You can enable it with `--style=default` |
| `monokai` | A popular color scheme. Enable with `--style=monokai`.                                                                              |
| `fruity`  | A bold, colorful scheme. Enable with `--style=fruity`.                                                                              |
| …         | See `$ http --help` for all the possible `--style` values.                                                                          |

| `--pretty=all`    | Apply both colors and formatting. Default for terminal output. |
| ----------------- | -------------------------------------------------------------- |
| `--pretty=colors` | Apply colors.                                                  |
| `--pretty=format` | Apply formatting.                                              |
| `--pretty=none`   | Disables output processing. Default for redirected output.     |

```bash
http --format-options headers.sort:false,json.sort_keys:false,json.indent:2 httpbin.org/get
```

### 14.2 二进制数据

```bash
http httpbin.org/bytes/2000
```

## 15. 重定向输出

### 15.1 基本示例

```bash
# 下载文件
http httpbin.org/image/png > image.png

http octodex.github.com/images/original.jpg | convert - -resize 25% -  | http example.org/Octocats

# 强制颜色和格式化
http --pretty=all --verbose httpbin.org/get | less -R
```

## 16. 下载模式

### 16.1 download 选型

> `download， -d`

```bash
http --download https://github.com/jakubroztocil/httpie/archive/master.tar.gz
```

### 16.2 output 选型

> `output, -o`

```bash
http --download https://github.com/jakubroztocil/httpie/archive/master.tar.gz -o a.tar.gz
```

### 16.3 下载管道处理

```bas
http -d https://github.com/jakubroztocil/httpie/archive/master.tar.gz |  tar zxf -
```

### 16.4 恢复下载

```bash
http -dco file.zip example.org/file
```

## 17. 流式响应

### 17.1 禁用流式

> `--stream, -S`

### 17.2 基本示例

```bash
http --stream -f -a YOUR-TWITTER-NAME https://stream.twitter.com/1/statuses/filter.json track='Justin Bieber'

http --stream -f -a YOUR-TWITTER-NAME https://stream.twitter.com/1/statuses/filter.json track=Apple \
| while read tweet; do echo "$tweet" | http POST example.org/tweets ; done
```

## 18. 会话管理

> 默认每个请求都是独立的 `session`

### 18.1 基本示例

```bash
http --session=./session.json httpbin.org/headers API-Token:123
```

### 18.2 命名会话

> 保存位置`~/.config/httpie/sessions/<host>/<name>.json`

```bash
http --session=user1 -a user1:password httpbin.org/get X-Foo:Bar
cat .config/httpie/sessions/httpbin.org/user1.json
```

### 18.3 匿名会话

```bash
http --session=/tmp/session.json example.org
http --session=/tmp/session.json admin.example.org
```

### 18.4 只读会话

```bash
http --session-read-only=./ro-session.json httpbin.org/headers Custom-Header:orig-value

http --session-read-only=./ro-session.json httpbin.org/headers Custom-Header:new-value
```

## 19. 编写脚本

```bash
#!/bin/bash

if http --check-status --ignore-stdin --timeout=2.5 HEAD httpbin.org/get &> /dev/null; then
    echo 'OK!'
else
    case $? in
        2) echo 'Request timed out!' ;;
        3) echo 'Unexpected HTTP 3xx Redirection!' ;;
        4) echo 'HTTP 4xx Client Error!' ;;
        5) echo 'HTTP 5xx Server Error!' ;;
        6) echo 'Exceeded --max-redirects=<n> redirects!' ;;
        *) echo 'Other Error!' ;;
    esac
fi
```
