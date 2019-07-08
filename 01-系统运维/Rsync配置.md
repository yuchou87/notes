# Rsync配置

```
+----------------------+          |          +----------------------+
|     dlp.srv.world    |10.0.0.30 | 10.0.0.31|     www.srv.world    |
|                      +----------+----------+                      |
|     /root/work/*     |   ------------->    |     /home/backup/*   |
+----------------------+        copy         +----------------------+
```

## 客户端配置

```shell
$ yum -y install rsync
$ vi /etc/rsync_exclude.lst
# specify files or directories you'd like to exclude to copy
test
test.txt
$ ssh-keygen -t RSA
$ ssh-copy-id root@ltbak
```

## 服务端配置

```shell
$ yum -y install rsync
$ vi /etc/rsyncd.conf
# any name you like
[backup]
# destination directory for copy
path = /data/registry
# hosts you allow to access
hosts allow = 172.24.251.222
hosts deny = *
list = true
uid = root
gid = root
read only = false
$ systemctl start rsyncd 
$ systemctl enable rsyncd 
```

## 同步文件

```shell
$ rsync -avz --delete /data/registry ltbak::backup
$ crontab -e
00 19 * * * rsync -avz --delete /data/registry/ ltbak::backup
```

## 使用inotify-tools监控文件

```shell
$ yum install inotify-tools -y

$ echo 50000000>/proc/sys/fs/inotify/max_user_watches
$ echo 50000000>/proc/sys/fs/inotify/max_queued_events
$ vi inotify_sync.sh
set -e
src=/data/registry/
/usr/bin/inotifywait -mrq --timefmt '%d/%m/%y %H:%M' --format '%T %w%f%e' -e modify,delete,create,attrib $src | while read files
do
	rsync -avz --delete /data/registry/ ltbak::backup
	rsync -avz --delete /data/registry/ ydbak::backup
done
```

