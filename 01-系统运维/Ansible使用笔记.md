# Ansible使用笔记

## 1. 安装

```shell
$ pip install ansible
```

## 2. 使用

## 2.1 基本使用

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
      
$ ansible-playbook --syntax-check site.yml

playbook: site.yml
# 运行检查配置（）
$ ansible-playbook --check site.yml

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

## 3. 配置说明

### 3.1 ansible.cfg

```
* ANSIBLE_CONFIG (一个环境变量)
* ansible.cfg (位于当前目录中)
* .ansible.cfg (位于家目录中)
* /etc/ansible/ansible.cfg
```

### 3.2 inventory

```shell
yuchou.zou@klook.com , grace.li@klook.com , eugeniawang@klook.com , andrew.ye@klook.com
```

