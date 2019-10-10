# Ansible使用笔记

## 1. 安装

```shell
$ pip install ansible
```

## 2. 使用

### 2.1 基本使用

#### 2.1.1 ansible命令

```shell
# 执行ping测试
$ ansible all -m ping
$ ansible all -i ./hosts -m ping
web1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python"
    },
    "changed": false,
    "ping": "pong"
}
master | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python"
    },
    "changed": false,
    "ping": "pong"
}
app1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python"
    },
    "changed": false,
    "ping": "pong"
}
```

#### 2.1.2 ansible-playbook命令

##### 2.1.2.1 列出所有主机

```shell
# 列出所有主机
$ ansible-playbook --list-hosts site.yml
playbook: site.yml

  play #1 (all): all	TAGS: []
    pattern: [u'all']
    hosts (3):
      web1
      master
      app1

  play #2 (rancher): rancher	TAGS: []
    pattern: [u'rancher']
    hosts (1):
      master

  play #3 (nodes): nodes	TAGS: []
    pattern: [u'nodes']
    hosts (2):
      web1
      app1
```

##### 2.1.2.2 列出所有tasks

```shell
# 列出所有tasks
$ ansible-playbook --list-tasks site.yml
playbook: site.yml

  play #1 (all): all	TAGS: []
    tasks:
      common : Setup /etc/hosts	TAGS: []
      common : Copy install-klook-cluster.sh to ALL Servers.	TAGS: []
      common : Init all servers.	TAGS: []

  play #2 (rancher): rancher	TAGS: []
    tasks:
      rancher : Install master server.	TAGS: []
      rancher : Install kong server.	TAGS: []
      rancher : Disable rancher server unschedulable.	TAGS: []

  play #3 (nodes): nodes	TAGS: []
    tasks:
      nodes : Install node server.	TAGS: []
      nodes : Disable rancher server unschedulable.	TAGS: []
```

##### 2.1.2.3 列出所有tags

> 1. tags分两类，一种时tasks级别的tags；另一种时roles级别的tags
> 2. 参考见：https://ansible-tran.readthedocs.io/en/latest/docs/playbooks_tags.html

```shell
$ ansible-playbook --list-tags site.yml

playbook: site.yml

  play #1 (all): all	TAGS: []
      TASK TAGS: [init]

  play #2 (rancher): rancher	TAGS: []
      TASK TAGS: [install, schedule]

  play #3 (nodes): nodes	TAGS: []
      TASK TAGS: [install, schedule]
```

##### 2.1.2.4 检查配置语法

```shell
$ ansible-playbook --syntax-check site.yml

playbook: site.yml
```

##### 2.1.2.5 运行检查配置

```shell
# 运行检查配置
$ ansible-playbook --check site.yml
```

#### 2.1.3 ansible-inventory命令

##### 2.1.3.1 查看管理主机

```shell
$ ansible-inventory --list
{
    "_meta": {
        "hostvars": {
            "app1": {
                "ansible_host": "172.31.28.144"
            },
            "master": {
                "ansible_host": "172.31.31.119"
            },
            "web1": {
                "ansible_host": "172.31.21.81"
            }
        }
    },
    "all": {
        "children": [
            "nodes",
            "rancher",
            "ungrouped"
        ]
    },
    "apps": {
        "hosts": [
            "app1"
        ]
    },
    "nodes": {
        "children": [
            "apps",
            "webs"
        ]
    },
    "rancher": {
        "hosts": [
            "master"
        ]
    },
    "webs": {
        "hosts": [
            "web1"
        ]
    }
}
```

### 2.2 运行示例

#### 2.2.1 调试运行

```shell
$ ansible-playbook --check site.yml -vvv
```

#### 2.2.2 使用tags运行

##### 2.2.2.1 指定tags运行

```shell
ansible-playbook sites.yml --tags "init,install"
```

##### 2.2.2.2 指定某个任务之外的tags运行

```shell
ansible-playbook sites.yml --skip-tags "schedule"
```

##### 2.2.2.3 指定任务开始执行

```shell
ansible-playbook sites.yml --start-at="install packages"
```

##### 2.2.2.4 分步运行

> ansible在每个任务前会自动停止,并询问是否应该执行该任务

```shell
ansible-playbook sites.yml --step
```

## 3. 配置说明

### 3.1 ansible.cfg

#### 3.1.1 匹配规则

> 从上到下顺序匹配

```
* ANSIBLE_CONFIG (一个环境变量)
* ansible.cfg (位于当前目录中)
* .ansible.cfg (位于家目录中)
* /etc/ansible/ansible.cfg
```

#### 3.1.2 配置说明

```yaml
[defaults]
inventory = ./hosts		# 指定inventory路径
roles_path = ./roles	# 指定roles路径
sudo_user = root
transport = smart
remote_port = 22
sudo_exe = sudo
timeout = 10
sudo_flags = -H -S -n
log_path = /var/log/ansible.log		# ansible日志
jinja2_extensions = jinja2.ext.do,jinja2.ext.i18n
private_key_file = ~/.ssh/master.pem	# SSH证书
```

### 3.2 inventory

>
>
>

```yaml
[rancher]	# rancher组
master ansible_host=172.31.31.119	# 主机名 主机IP

[apps]
app1 ansible_host=172.31.28.144 team=apps # 主机名 主机IP team标记

[webs]
web1 ansible_host=172.31.21.81 team=webs

[nodes:children]	# 组与子组嵌套
apps
webs
```

## 4. ansible项目目录

> 参考资料：https://ansible-tran.readthedocs.io/en/latest/docs/playbooks_best_practices.html

```shell
[root@yc staging]# tree
.
├── ansible.cfg		# ansible配置文件
├── hosts			# inventory文件
├── roles			# roles目录文件
│   ├── common		# common role目录
│   │   ├── files	# 存放common role在执行时需要的文件
│   │   │   └── install-klook-cluster.sh
│   │   ├── handlers	# 存放common role的handlers文件
│   │   └── tasks		# 存放common role的tasks文件
│   │       └── main.yml
│   ├── nodes
│   │   ├── files
│   │   ├── handlers
│   │   └── tasks
│   │       └── main.yml
│   └── rancher
│       ├── files
│       ├── handlers
│       └── tasks
│           └── main.yml
├── site.yml		# 主要的ansible playbook文件
└── vars			# 公共的环境变量
```

## 5. 进阶内容

### 5.1 变量

#### 5.1.1 魔法变量

> https://docs.ansible.com/ansible/latest/user_guide/playbooks_variables.html

### 5.2 条件选择

### 5.3 循环