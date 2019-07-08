# 下载Horizon源码

```shell
$ git clone https://github.com/openstack/horizon -b stable/ocata
$ cp openstack_dashboard/local/local_settings.py.example openstack_dashboard/local/local_settings.py
```

# 安装初始化环境

```shell
$ yum -y install epel-release
$ yum install -y python-pip python-devel
$ pip install virtualenv
$ pip install tox
$ cd horizon
$ python tools/install_venv.py
$ source /root/horizon/.venv/bin/activate
$ python manage.py runserver
```

