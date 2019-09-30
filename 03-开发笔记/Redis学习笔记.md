# Redis学习笔记

## Redis入门

### 命令说明

```shell
redis-server	# Redis服务器
redis-cli		# Redis命令行客户端
redis-benchmark	# Redis性能测试工具
redis-check-aof	# AOF文件修复工具
redis-check-dump	# RDB文件检查工具
redis-sentinel		
```

### 启动方式

```shell
$ redis-server	# 默认启动，使用默认配置
$ redis-server --port 6380	# 动态参数启动
$ redis-server configPath	# 配置文件启动，建议生产环境使用
```

### 客户端连接

```shell
$ redis-cli -h 127.0.0.1 -p 6380

$ redis-cli 
127.0.0.1:6379> ping
PONG
127.0.0.1:6379> set hello world
OK
127.0.0.1:6379> get hello
"world"
```

### 客户端的返回值 

```shell
# 状态回复
127.0.0.1:6379> ping
PONG

# 错误回复
127.0.0.1:6379> hget hello field
(error) WRONGTYPE Operation against a key holding the wrong kind of value

# 整数回复
127.0.0.1:6379> incr hello
(error) ERR value is not an integer or out of range

# 字符回复
127.0.0.1:6379> get hello
"world"

# 多行字符串回复
127.0.0.1:6379> mget hello foo
1) "world"
2) "bar"
```

## Redis通用命令

### 通用命令

```shell
keys		# 遍历所有key，如keys *; keys ph?; 一般不在生产环境使用，时间复杂度O(0)
dbsize		# 计算key的总数，时间复杂度O(1)
exists key	# 检查key是否存在，时间复杂度O(1)
del key		# 删除指定的key-value，可以删除多个，时间复杂度O(1)
expire key secounds		# key在seconds秒后过期，时间复杂度O(1)
ttl key		# 查看key剩余的过期时间，时间复杂度O(1)
persist key	# 去掉key的过期时间，时间复杂度O(1)
type key	# 返回key的类型（string/hash/list/set/zset/none），时间复杂度O(1)
```

## 单进程

1. 纯内存
2. 非阻塞IO
3. 避免线程切换和竞态消耗

## 数据结构

### 字符串

#### 结构和命令

##### set/get/del

> get key		   # 获取key对应的value，时间复杂度O(1)
> set key value	# 设置key-value，时间复杂度O(1)
> del key		  # 删除key-value，时间复杂度O(1)

```shell

127.0.0.1:6379> set hello "world"
OK
127.0.0.1:6379> get hello
"world"
127.0.0.1:6379> del hello
(integer) 1
127.0.0.1:6379> get hello
(nil)
```

##### incr/decr/incrby/decrby

> incr key	# key自增1，如果key不存在，自增后get(key)=1，时间复杂度O(1)
>
> decr key	# key自减1，如果key不存在，自减后get(key)=1，时间复杂度O(1)
>
> incrby key k	# key自增k，如果key不存在，自增后get(key)=k，时间复杂度O(1)
>
> decrby key	# key自减k，如果key不存在，自减后get(key)=k，时间复杂度O(1)

```shell
127.0.0.1:6379> get counter
(nil)
127.0.0.1:6379> incr counter
(integer) 1
127.0.0.1:6379> get counter
"1"
127.0.0.1:6379> incrby counter 99
(integer) 100
127.0.0.1:6379> decr counter
(integer) 99
127.0.0.1:6379> decrby counter 99
(integer) 0
```

##### set/setnx/setxx

> set key value	# 不管key是否存在，都设置，时间复杂度O(1)
>
> setnx key value	# key不存在，才设置，时间复杂度O(1)
>
> set key value xx	# key存在，才设置，时间复杂度O(1)

```shell
127.0.0.1:6379> exists php
(integer) 0
127.0.0.1:6379> set php good
OK
127.0.0.1:6379> setnx php bad
(integer) 0
127.0.0.1:6379> set php base xx
OK
127.0.0.1:6379> get php
"base"
```

##### mget/mset

> mget key1 key2	# 批量获取key，原子操作，时间复杂度O(n)
>
> mset key1 value1 key2 value2	# 批量设置key-value，时间复杂度O(n)

```shell
127.0.0.1:6379> mset hello world java bast php good
OK
127.0.0.1:6379> mget hello java php
1) "world"
2) "bast"
3) "good"
```

##### getset/append/strlen

>  getset key newvalue	# set key newvalue并返回旧的value，时间复杂度O(1)
>
> append key value		# 将value追加到旧的value，时间复杂度O(1)
>
> strlen key				# 返回字符串的长度，时间复杂度O(1)

```shell
127.0.0.1:6379> set hello world
OK
127.0.0.1:6379> getset hello php
"world"
127.0.0.1:6379> append hello ",java"
(integer) 8
127.0.0.1:6379> get hello
"php,java"
127.0.0.1:6379> strlen hello
(integer) 8
```

##### incrbyfloat/getrange/setrange

>  incrbyfloat key 3.5	# 增加key对应的值3.5，时间复杂度O(1)
>
> getrange key start end	# 获取字符串指定下标所有的值，时间复杂度O(1)
>
> setrange key index value	# 设置指定下标所有对应的值，时间复杂度O(1)

```shell
127.0.0.1:6379> incr counter
(integer) 1
127.0.0.1:6379> incrbyfloat counter 1.1
"2.1"
127.0.0.1:6379> get counter
"2.1"
127.0.0.1:6379> set hello javabase
OK
127.0.0.1:6379> getrange hello 0 2
"jav"
127.0.0.1:6379> setrange hello 4 p
(integer) 8
127.0.0.1:6379> get hello
"javapase"
```

#### 快速实战

##### 记录网站每个用户个人主页的访问量？

> incr userid:pageview(单线程：无竞争)

##### 缓存视频的基本信息（数据源在mysql中）伪代码

> 先查redis，否则查mysql，并更新到redis

#### 内部编码

#### 使用场景

1. 缓存
2. 计数器
3. 分布式锁
4. 等等

### 哈希

#### 结构和命令

> hget key field	# 获取hash key对应的field的value，时间复杂度O(1)
>
> hset key field value	# 设置hash key对应field的value，时间复杂度O(1)
>
> hdel key field	# 删除hash key对应field的value，时间复杂度O(1)

```shell
127.0.0.1:6379> hset user:1:info age 23
(integer) 1
127.0.0.1:6379> hget user:1:info age
"23"
127.0.0.1:6379> hset user:1:info name ronaldo
(integer) 1
127.0.0.1:6379> hgetall user:1:info
1) "age"
2) "23"
3) "name"
4) "ronaldo"
127.0.0.1:6379> hdel user:1:info age
(integer) 1
127.0.0.1:6379> hgetall user:1:info
1) "name"
2) "ronaldo"
127.0.0.1:6379> 
```

##### hexists/hlen

> hexists key field	# 判断hash key是否有field，时间复杂度O(1)
>
> hlen key	# 获取hash key field的数量，时间复杂度O(1)

```shell
127.0.0.1:6379> hgetall user:1:info
1) "name"
2) "ronaldo"
3) "age"
4) "20"
127.0.0.1:6379> hexists user:1:info name
(integer) 1
127.0.0.1:6379> hlen user:1:info
(integer) 2

```

##### hmget/hmset

> hmget key field1 field2...fieldN	# 批量获取hash key的一批field对应的值，时间复杂度O(n)
>
> hmset key field1 value1 field2 value2 ... fieldN valueN	# 批量设置hash key的一批field value ，时间复杂度O(n)

```shell
127.0.0.1:6379> hmset user:2:info age 30 name kaka page 50
OK
127.0.0.1:6379> hlen user:2:info
(integer) 3
127.0.0.1:6379> hmget user:2:info age name
1) "30"
2) "kaka"

```

##### hgetall/hvals/hkeys

> hgetall key	# 返回hash key对应所有的field和value，时间复杂度O(n)
>
> hvals key	# 返回hash key对应所有field的value，时间复杂度O(n)
>
> hkeys key	# 返回hash key对应所有的field，时间复杂度O(n)

```shell
127.0.0.1:6379> hgetall user:2:info
1) "age"
2) "30"
3) "name"
4) "kaka"
5) "page"
6) "50"
127.0.0.1:6379> hvals user:2:info
1) "30"
2) "kaka"
3) "50"
127.0.0.1:6379> hkeys user:2:info
1) "age"
2) "name"
3) "page"

```



#### 快速实战

##### 记录网站每个用户个人主页的访问量？

> hincrby user:1:info pageview count

##### 缓存视频的基本信息（数据源在mysql中）伪代码

> 先查redis，否则查mysql，并更新到redis

#### 内部编码

#### 使用场景

### 列表

#### 结构和命令

##### rpush/lpush

> rpush key value1 value2 ... valueN	# 从列表右端插入值（1-N个），时间复杂度O(1-n)
>
> lpush key value1 value2 ... valueN	# 从列表左端插入值（1-N个），时间复杂度O(1-n)

linsert/lpop

> linsert key before|after value newValue	# 在list指定的值前|后插入newValue，时间复杂度O(n)
>
> lpop key 	# 从列表左侧弹出一个item，时间复杂度O(1)
>
> rpop key 	# 从列表右侧弹出一个item，时间复杂度O(1)
>
> lrem key count value 	# 根据count值，从列表中删除所有value相等的项，时间复杂度O(1)
>
> ltrim key start end	# 按照索引范围修剪列表，时间复杂度O(n)
>
> lindex key index	# 获取列表指定索引的item，时间复杂度O(n)

#### 快速实战

#### 内部编码

#### 使用场景