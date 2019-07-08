

| 类型     | 版本      |
| :----- | ------- |
| 操作系统   | CentOS7 |
| WEB服务器 | apache  |
| 数据库    | mysql   |
| 开发语言   | php     |

# LAMP开发环境安装

## Apache安装

```shell
$ yum update
$ yum -y install httpd
$ systemctl start httpd.service
$ systemctl enable httpd.service
```

## MySql安装

```shell
$ yum -y install epel-release
$ yum install https://repo.mysql.com/mysql57-community-release-el7-9.noarch.rpm
$ yum update
$ yum install mysql mysql-community-server
$ systemctl start mysqld.service
$ systemctl enable mysqld.service
$ systemctl stop mysqld.service
$ mysql -u root -p
mysql> SET PASSWORD = PASSWORD('abc123!@#ABC');
mysql> ALTER USER 'root'@'localhost' PASSWORD EXPIRE NEVER;
mysql> FLUSH PRIVILEGES;
mysql> grant all privileges  on *.* to root@'%' identified by "abc123!@#ABC";
mysql> FLUSH PRIVILEGES;
$ systemctl start mysqld.service
```

## Php安装

```shell
$ yum install php php-mysql
$ systemctl restart httpd.service
```

# Apache虚拟主机配置

```shell
$ mkdir -p /var/www/html/www.test1.com/{html,logs}
$ mkdir -p /var/www/html/www.test2.com/{html,logs}
$ chown -R apache.apache /var/www/html/*

$ cd /etc/httpd/conf.d
$ touch www.test1.com.conf
$ touch www.test2.com.conf
$ vi www.test1.com.conf 
NameVirtualHost *:80

<VirtualHost *:80>
    ServerAdmin webmaster@test1.com
    ServerName test1.com
    ServerAlias www.test1.com
    DocumentRoot /var/www/html/www.test1.com/html/
    ErrorLog /var/www/html/www.test1.com/logs/error.log
    CustomLog /var/www/html/www.test1.com/logs/access.log combined
</VirtualHost>
$ vi www.test2.com.conf
NameVirtualHost *:80

<VirtualHost *:80>
    ServerAdmin webmaster@test2.com
    ServerName test2.com
    ServerAlias www.test2.com
    DocumentRoot /var/www/html/www.test2.com/html/
    ErrorLog /var/www/html/www.test2.com/logs/error.log
    CustomLog /var/www/html/www.test2.com/logs/access.log combined
</VirtualHost>

$ vi /var/www/html/www.test1.com/html/info.php
<?php
phpinfo();
?>
$ vi /var/www/html/www.test2.com/html/test.php
<?php
phpinfo();
?>

$ http://www.test1.com/info.php
$ http://www.test2.com/test.php

$ echo "ttttt" >/var/www/html/www.test2.com/html/test.txt
$ vi /var/www/html/www.test1.com/html/r.php
<?php
readfile('/var/www/html/www.test2.com/html/test.txt')
?>
$ wget http://www.test1.com/r.php
StatusCode        : 200
StatusDescription : OK
Content           : ttttt

RawContent        : HTTP/1.1 200 OK
                    Keep-Alive: timeout=5, max=100
                    Connection: Keep-Alive
                    Content-Length: 6
                    Content-Type: text/html; charset=UTF-8
                    Date: Fri, 14 Apr 2017 11:42:48 GMT
                    Server: Apache/2.4.6 (CentOS) P...
Forms             : {}
Headers           : {[Keep-Alive, timeout=5, max=100], [Connection, Keep-Alive], [Content-Length, 6], [Content
                    -Type, text/html; charset=UTF-8]...}
Images            : {}
InputFields       : {}
Links             : {}
ParsedHtml        : mshtml.HTMLDocumentClass
RawContentLength  : 6

$ vi /etc/httpd/conf.d/www.test1.com.conf
NameVirtualHost *:80

<VirtualHost *:80>
    ServerAdmin webmaster@test1.com
    ServerName test1.com
    ServerAlias www.test1.com
    DocumentRoot /var/www/html/www.test1.com/html/
    ErrorLog /var/www/html/www.test1.com/logs/error.log
    CustomLog /var/www/html/www.test1.com/logs/access.log combined
    <Directory /var/www/html/www.test1.com>
	php_admin_value open_basedir /var/www/html/www.test1.com 
    </Directory>
</VirtualHost>
```



# 客户网页配置上传

# 参考资料

http://www.server110.com/apache/201402/5613.html

http://blog.csdn.net/default7/article/details/39151757