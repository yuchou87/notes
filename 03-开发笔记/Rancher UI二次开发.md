# Rancher UI 二次开发

## 开发环境安装

### nodeJS

```shell

```

### yarn

```shell

```

### watchman

> https://facebook.github.io/watchman/docs/install.html

#### linux

```sh
# ubuntu
$ sudo apt install -y autoconf automake build-essential python-dev libtool libssl-dev pkg-config
# centos
$ yum install -y openssl-devel pkg-config python3-devel libtool autoconf automake
$ yum groupinstall -y "Development Tools"
$ git clone https://github.com/facebook/watchman.git
$ cd watchman
$ git checkout v4.9.0  # the latest stable release
$ ./autogen.sh
$ ./configure
# centos8
$ ./configure --without-python --without-pcre --enable-lenient
$ make
$ sudo make install

$ echo fs.inotify.max_user_watches=524288 | sudo tee -a /etc/sysctl.conf && sudo sysctl -p
$ echo fs.inotify.max_user_instances=8192 | sudo tee -a /etc/sysctl.conf && sudo sysctl -p
```

#### macOS

```sh
$ brew update
$ brew install watchman

$ sudo sysctl -w kern.maxfiles=10485760
$ sudo sysctl -w kern.maxfilesperproc=1048576
```

## 启动服务

### 安装依赖

```shell
$ ./scripts/update-dependencies
```

### 启动服务

```shell
$ export NODE_OPTIONS=--max_old_space_size=8192
$ RANCHER="https://10.0.0.2:8443" yarn start
```

## API 相关

### 公共接口

https://10.0.0.5:9443/v3-public/

#### 登录接口

```shell
https://10.0.0.5:9443/v3-public/localProviders/local?action=login
{"username":"admin","password":"1111","description":"UI Session","responseType":"cookie","ttl":57600000,"labels":{"ui-session":"true"}}
```

### 非公共接口

#### 登录登出接口

##### 登出接口

https://10.0.0.5:9443/v3/tokens?action=logout

#### 用户相关接口

##### 用户列表

```shell
https://10.0.0.5:9443/v3/users
```

##### 创建用户

```shell
https://10.0.0.5:9443/v3/user
{"enabled":true,"me":false,"mustChangePassword":false,"type":"user","username":"user-web","password":"11111111","name":"klook-web"}
```

#### 项目相关接口

##### 项目列表接口

https://10.0.0.5:9443/v3/projects?limit=-1&sort=name

##### 创建项目接口

```shell
https://10.0.0.5:9443/v3/project?_replace=true
{"enableProjectMonitoring":false,"type":"project","name":"klook-web","clusterId":"c-2vgjg"}
```

#### 命名空间相关接口

##### 创建命名空间

```shell
https://10.0.0.5:9443/v3/clusters/c-2vgjg/namespace
{"type":"namespace","name":"t1","clusterId":"c-2vgjg","projectId":"c-2vgjg:p-r4zvw","resourceQuota":null}
```

#### Pods 接口

##### 部署容器

```shell
https://10.0.0.5:9443/v3/projects/c-2vgjg:p-r4zvw/workload
{"hostIPC":false,"hostNetwork":false,"hostPID":false,"paused":false,"type":"workload","namespaceId":"t1","scale":1,"dnsPolicy":"ClusterFirst","restartPolicy":"Always","labels":{},"containers":[{"initContainer":false,"restartCount":0,"stdin":true,"stdinOnce":false,"tty":true,"type":"container","privileged":false,"allowPrivilegeEscalation":false,"readOnly":false,"runAsNonRoot":false,"namespaceId":null,"imagePullPolicy":"Always","environmentFrom":[],"resources":{"requests":{},"limits":{}},"capAdd":[],"capDrop":[],"image":"nginx","livenessProbe":null,"name":"nginx","volumeMounts":[]}],"scheduling":{"node":{}},"deploymentConfig":{"minReadySeconds":0,"type":"deploymentConfig","revisionHistoryLimit":10,"strategy":"RollingUpdate","maxSurge":1,"maxUnavailable":0},"name":"nginx","annotations":{"cattle.io/timestamp":"2019-10-07T01:40:02Z"},"volumes":[]}
```

https://10.0.0.5:9443/v3/clusters/c-2vgjg?action=importYaml

```yaml
{
  "yaml": "apiVersion: v1\nkind: Pod\nmetadata:\n  annotations:\n    cattle.io/timestamp: \"2019-08-25T09:51:59Z\"\n    cni.projectcalico.org/podIP: 10.42.0.90/32\n    field.cattle.io/ports: '[[{\"containerPort\":80,\"dnsName\":\"nginx-\",\"name\":\"80tcp00\",\"protocol\":\"TCP\",\"sourcePort\":0}]]'\n  creationTimestamp: null\n  generateName: nginx-5fdbb49d95-\n  labels:\n    app: nginx\n    pod-template-hash: 5fdbb49d95\n  ownerReferences:\n  - apiVersion: apps/v1\n    blockOwnerDeletion: true\n    controller: true\n    kind: ReplicaSet\n    name: nginx-5fdbb49d95\n    uid: fb36d7b9-c71d-11e9-b90a-08002722907c\n  selfLink: /api/v1/namespaces/webtest/pods/nginx-5fdbb49d95-ncvnk\nspec:\n  containers:\n  - image: registry.registry:32000/nginx\n    imagePullPolicy: Always\n    name: nginx\n    ports:\n    - containerPort: 80\n      name: 80tcp00\n      protocol: TCP\n    resources: {}\n    terminationMessagePath: /dev/termination-log\n    terminationMessagePolicy: File\n    volumeMounts:\n    - mountPath: /var/run/secrets/kubernetes.io/serviceaccount\n      name: default-token-vv9bm\n      readOnly: true\n  dnsPolicy: ClusterFirst\n  enableServiceLinks: true\n  nodeName: localhost\n  priority: 0\n  restartPolicy: Always\n  schedulerName: default-scheduler\n  securityContext: {}\n  serviceAccount: default\n  serviceAccountName: default\n  terminationGracePeriodSeconds: 30\n  tolerations:\n  - effect: NoExecute\n    key: node.kubernetes.io/not-ready\n    operator: Exists\n    tolerationSeconds: 300\n  - effect: NoExecute\n    key: node.kubernetes.io/unreachable\n    operator: Exists\n    tolerationSeconds: 300\n  volumes:\n  - name: default-token-vv9bm\n    secret:\n      defaultMode: 420\n      secretName: default-token-vv9bm\nstatus:\n  phase: Pending\n  qosClass: BestEffort\n",
  "defaultNamespace": "t1",
}
```
