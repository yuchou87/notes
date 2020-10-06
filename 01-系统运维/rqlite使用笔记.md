# rqlite 使用笔记

## 1. 安装

```shell
go get github.com/rqlite/rqlite/...

export PATH=/home/yuchou/go/bin:$PATH

sudo ln -s /home/yuchou/go/bin/rqlited /usr/local/bin/rqlited
sudo ln -s /home/yuchou/go/bin/rqlite /usr/local/bin/rqlite
sudo ln -s /home/yuchou/go/bin/rqbench /usr/local/bin/rqbench
```

## 2. 基础使用

### 2.1 单节点

#### 2.1.1 启动 rqlite 服务

```shell
rqlited ./node.1 &
```

#### 2.1.2 rqlite 命令使用

```shell
rqlite
Welcome to the rqlite CLI. Enter ".help" for usage hints.
127.0.0.1:4001> .help
.backup <file>            Write database backup to SQLite file
.dump <file>              Dump the database in SQL text format to a file
.expvar                   Show expvar (Go runtime) information for connected node
.help                     Show this message
.indexes                  Show names of all indexes
.remove <raft ID>         Remove a node from the cluster
.restore <file>           Restore the database from a SQLite dump file
.schema                   Show CREATE statements for all tables
.status                   Show status and diagnostic information for connected node
.tables                   List names of tables
127.0.0.1:4001> .tables
+------+
| name |
+------+
127.0.0.1:4001>
```

### 2.2 集群环境

#### 2.2.1 主机 host1

```shell
rqlited -node-id 1 -http-addr 0.0.0.0:4001 -raft-addr 0.0.0.0:4002 ~/node
```

#### 2.2.2 主机 host2

```shell
rqlited -node-id 2 -http-addr 0.0.0.0:4001 -raft-addr 0.0.0.0:4002 -join http://host1:4001 ~/node
```

#### 2.2.3 主机 host3

```shell
rqlited -node-id 3 -http-addr 0.0.0.0:4001 -raft-addr 0.0.0.0:4002 -join http://host1:4001 ~/node
```

#### 2.2.4 移除主机

```shell
127.0.0.1:4001> .remove <node raft ID>

curl -XDELETE http://localhost:4001/remove -d '{"id": "<node raft ID>"}'
```

### 2.3 命令使用

#### 2.3.1 basic

```shell
./rqlite
127.0.0.1:4001> CREATE TABLE foo (id INTEGER NOT NULL PRIMARY KEY, name TEXT)
0 row affected (0.000362 sec)
127.0.0.1:4001> .tables
+------+
| name |
+------+
| foo  |
+------+
127.0.0.1:4001> .schema
+---------------------------------------------------------------+
| sql                                                           |
+---------------------------------------------------------------+
| CREATE TABLE foo (id INTEGER NOT NULL PRIMARY KEY, name TEXT) |
+---------------------------------------------------------------+
127.0.0.1:4001> INSERT INTO foo(name) VALUES("fiona")
1 row affected (0.000117 sec)
127.0.0.1:4001> SELECT * FROM foo
+----+-------+
| id | name  |
+----+-------+
| 1  | fiona |
+----+-------+
127.0.0.1:4001> quit
bye~
```

#### 2.3.2 bulk

```shell
curl -XPOST 'localhost:4001/db/execute?pretty&timings' -H "Content-Type: application/json" -d "[
    \"INSERT INTO foo(name) VALUES('fiona')\",
    \"INSERT INTO foo(name) VALUES('sinead')\"
]"

echo "[
    \"INSERT INTO foo(name) VALUES('fiona')\",
    \"INSERT INTO foo(name) VALUES('sinead')\"
]" | http POST 'localhost:4001/db/execute?pretty&timings'


curl -XPOST 'localhost:4001/db/query?pretty' -H "Content-Type: application/json" -d '[
    "SELECT * FROM foo",
    "SELECT * FROM bar"
]'

echo '[
    "SELECT * FROM foo",
    "SELECT * FROM bar"
]' | http POST 'localhost:4001/db/query?pretty'
```

#### 2.3.3 backup

```shell
127.0.0.1:4001> .backup bak.sqlite3

curl -s -XGET localhost:4001/db/backup -o bak.sqlite3
```

#### 2.3.4 dump

```shell
127.0.0.1:4001> .dump bak.sql

curl -s -XGET localhost:4001/db/backup?fmt=sql -o bak.sql
```

#### 2.3.5 rqbench

```shell
rqbench "SELECT * FROM foo"
```

## 3. 代码分析
