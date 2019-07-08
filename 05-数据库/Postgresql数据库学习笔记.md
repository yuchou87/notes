# 安装Postgresql

```shell
$ yum install https://download.postgresql.org/pub/repos/yum/9.6/redhat/rhel-7-x86_64/pgdg-redhat96-9.6-3.noarch.rpm
$ yum list postgresql*
$ yum install postgresql96-server

$ ll /var/lib/pgsql/9.6/data/	#默认的data目录

$ /usr/pgsql-9.6/bin/postgresql96-setup initdb	#初始化数据库
$ systemctl enable postgresql-9.6.service		#服务设置为自启动
$ systemctl start postgresql-9.6.service		#启动数据库

$ su - postgres
$ psql			#进入控制台
```

# 添加新用户和新数据库

```shell
$ createdb exampledb	#创建数据库
$ dropdb exampledb		#删除数据库
$ psql exampledb		#进入数据库
$ \password postgres	#修改密码
$ CREATE USER dbuser WITH PASSWORD 'password';	#创建用户dbuser及设置密码
$ CREATE DATABASE exampledb OWNER dbuser;		#创建数据库并设置拥有者为dbuser
$ GRANT ALL PRIVILEGES ON DATABASE exampledb to dbuser;	#将exampledb数据库的所有权限都赋予dbuser
$ \q	#退出
```

# 登陆数据库

```shell
$ netstat -antp | grep 5432
tcp        0      0 127.0.0.1:5432          0.0.0.0:*               LISTEN      6975/postmaster     
tcp6       0      0 ::1:5432                :::*                    LISTEN      6975/postmaster 

$ vi /var/lib/pgsql/9.6/data/postgresql.conf
#------------------------------------------------------------------------------
# CONNECTIONS AND AUTHENTICATION
#------------------------------------------------------------------------------

# - Connection Settings -

listen_addresses = '*'			# what IP address(es) to listen on;

$ vi /var/lib/pgsql/9.6/data/pg_hba.conf
# IPv4 local connections:
host    all             all             0.0.0.0/0            md5
# IPv6 local connections:
host    all             all             ::/0                 	md5
$
$ netstat -antp | grep 5432
tcp        0      0 0.0.0.0:5432            0.0.0.0:*               LISTEN      7427/postmaster     
tcp6       0      0 :::5432                 :::*                    LISTEN      7427/postmaster
$ psql -U blog -d blog -h 127.0.0.1 -p 5432
$ psql -U blog -d blog -h 10.10.68.100 -p 5432
```

# 控制台命令

>- \h：查看SQL命令的解释，比如\h select。
>- \?：查看psql命令列表。
>- \l：列出所有数据库。
>- \c [database_name]：连接其他数据库。
>- \d：列出当前数据库的所有表格。
>- \d [table_name]：列出某一张表格的结构。
>- \du：列出所有用户。
>- \e：打开文本编辑器。
>- \conninfo：列出当前数据库和连接的信息。

# 数据库操作

```shell
# 创建新表 
$ CREATE TABLE user_tbl(name VARCHAR(20), signup_date DATE);
# 插入数据 
$ INSERT INTO user_tbl(name, signup_date) VALUES('张三', '2013-12-22');
# 选择记录 
$ SELECT * FROM user_tbl;
# 更新数据 
$ UPDATE user_tbl set name = '李四' WHERE name = '张三';
# 删除记录 
$ DELETE FROM user_tbl WHERE name = '李四' ;
# 添加栏位 
$ ALTER TABLE user_tbl ADD email VARCHAR(40);
# 更新结构 
$ ALTER TABLE user_tbl ALTER COLUMN signup_date SET NOT NULL;
# 更名栏位 
$ ALTER TABLE user_tbl RENAME COLUMN signup_date TO signup;
# 删除栏位 
$ ALTER TABLE user_tbl DROP COLUMN email;
# 表格更名 
$ ALTER TABLE user_tbl RENAME TO backup_tbl;
# 删除表格 
$ DROP TABLE IF EXISTS backup_tbl;
```

