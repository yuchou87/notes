# gitlab安装

centos6,7

## 安装配置依赖

```shell
$ sudo yum -y install curl openssh-server openssh-clients postfix cronie
$ sudo yum -y install lokkit rsync
$ sudo service postfix start
$ sudo chkconfig postfix on
$ sudo lokkit -s http -s ssh
```

## 安装gitlab包

```shell
# 国内下载很慢建议梯子自行下载安装包
# 方法1
$ curl -sS https://packages.gitlab.com/install/repositories/gitlab/gitlab-ce/script.rpm.sh | sudo bash
$ sudo yum install gitlab-ce
或

# 方法2
# 通过url(https://packages.gitlab.com/gitlab/gitlab-ce)下载
# gitlab-ce-8.17.3-ce.0.el6.x86_64(centos6)
curl -LJO https://packages.gitlab.com/gitlab/gitlab-ce/packages/el/6/gitlab-ce-XXX.rpm/download
rpm -i gitlab-ce-XXX.rpm

# 方法3
$ vi /etc/yum.repos.d/gitlab-ce.repo # for all centos
[gitlab-ce]
name=Gitlab CE Repository
baseurl=https://mirrors.tuna.tsinghua.edu.cn/gitlab-ce/yum/el$releasever/
gpgcheck=0
enabled=1
$ yum makecache
$ yum install gitlab-ce
```

## 修改nginx访问端口(如果使用默认配置可忽略)

```shell
$ vi /etc/gitlab/gitlab.rb
# 修改项目、邮件访问url前缀
external_url-->external_url 'http://10.10.0.4:8888'
# 修改tomcat端口
unicorn['port']-->unicorn['port'] = 9888
# 修改nginx端口,也就是gitlab访问端口
nginx['listen_port'] = 8888
```

## 修改邮箱绑定及测试

```shell
$vi /etc/gitlab/gitlab.rb
gitlab_rails['smtp_enable'] = true
gitlab_rails['smtp_address'] = "10.10.0.6"
gitlab_rails['smtp_port'] = 25
gitlab_rails['gitlab_email_from'] = 'admin/user@youlu'
gitlab_rails['gitlab_email_reply_to'] = 'admin/user@youlu'

$ gitlab-ctl reconfigure
$ gitlab-rails console
Loading production environment (Rails 4.2.7.1)
irb(main):001:0> Notify.test_email('zouyu/user@youlu', 'test', 'test').deliver_now
```

## 修改gitdata目录

```shell
$ mkdir gitdata
$ chmod 700 gitdata/
$ chown -R git.root gitdata/
$ vi /etc/gitlab/gitlab.rb
git_data_dirs({"default" => "/data/gitdata"})
```

## 库迁移

```shell
$ gitlab-ctl stop
$ rsync -av /var/opt/gitlab/git-data/repositories /data/gitdata/
#如果有默认库需要迁移的话
$ gitlab-ctl start
```

## 用户管理

```shell
$vi /etc/gitlab/gitlab.rb
gitlab_rails['gitlab_default_can_create_group'] = false
gitlab_rails['gitlab_username_changing_enabled'] = false
```

## 配置并启动gitlab

```shell
$ sudo gitlab-ctl reconfigure
```

## 访问

```shell
http://10.10.0.4:8888
```

## 升级

```shell
$ gitlab-rake gitlab:backup:create	# 备份操作
$ ls -la /var/opt/gitlab/backups/
-rw-------  1 git  git  8867840 May 12 17:46 1494582400_2017_05_12_gitlab_backup.tar

$ gitlab-ctl stop unicorn			# 还原
$ gitlab-ctl stop sidekiq
$ gitlab-ctl status

$ gitlab-rake gitlab:backup:restore BACKUP=1494582400_2017_05_12
$ gitlab-ctl start
$ gitlab-rake gitlab:check SANITIZE=true
```



## 参考

https://about.gitlab.com/downloads/#centos6

https://docs.gitlab.com.cn/

https://www.gitlab.cc/downloads/