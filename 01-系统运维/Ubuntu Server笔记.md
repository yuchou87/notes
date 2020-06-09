# Ubuntu Server 笔记

## 1.1 基础配置

### 1.1.1 网络配置

```shell
sudo tee -a /etc/netplan/50-cloud-init.yaml << EOF
network:
    ethernets:
        enp4s0:
            dhcp4: no
            addresses: [10.0.0.5/16]
            gateway4: 10.0.0.1
            nameservers:
                    addresses: [10.0.0.1]
    version: 2
EOF
sudo netplan apply
sudo netplan --debug apply
```

## 1.2 docker 配置

### 1.2.1 btrfs 驱动

```shell
apt install btrfs-progs # btrfs驱动
modprobe btrfs
sudo cat /proc/filesystems | grep btrfs # 检查驱动是否被内核支持
```

### 1.2.2 docker 安装和配置

```shell
sudo apt-get remove docker docker-engine docker.io containerd runc    # 卸载已安装的docker版本
curl https://releases.rancher.com/install-docker/18.09.sh | sh
sudo docker info | grep btrfs

# 修改默认目录
sudo systemctl stop docker.service
sudo mv /var/lib/docker /data/docker
sudo ln -s /data/docker /var/lib/docker

# 修改镜像仓库等参数
sudo tee -a /etc/docker/daemon.json <<EOF
{
"registry-mirrors": ["https://registry.docker-cn.com"],
"insecure-registries":["registry.registry:5000"]
}
EOF
sudo systemctl start docker.service
```

### 1.2.3 docker 远程访问

#### 1.2.3.1 修改 docker 启动

```shell
sudo vi /lib/systemd/system/docker.service
[Service]
Type=notify
# the default is not to use systemd for cgroups because the delegate issues still
# exists and systemd currently does not support the cgroup feature set required
# for containers run by docker
ExecStart=/usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock -H tcp://0.0.0.0:2375
ExecReload=/bin/kill -s HUP $MAINPID
TimeoutSec=0
RestartSec=2
Restart=always
sudo systemctl daemon-reload
sudo systemctl restart docker
```

#### 1.2.3.2 python 使用 api 示例

```python
import docker


def main():
    client = docker.DockerClient(base_url="tcp://10.0.0.5:2375")
    print(client.info())

    c = client.containers.get('802f2ffc52d1')
    print(c.logs())

    d = client.containers.run(image='hello', remove=True)
    with open('hello.log', 'wb') as f:
        f.write((d))


if __name__ == '__main__':
    main()
```

### 1.2.4 私有仓库

```shell
docker run -d -p 5000:5000 -v /data/registry:/var/lib/registry --name registry --restart='always' registry

docker volume create portainer_data

# portainer本地docker管理
docker run -d -p 8081:8000 -p 9091:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer

# harbor
wget https://github.com/goharbor/harbor/releases/download/v1.10.1/harbor-offline-installer-v1.10.1.tgz
tar zxvf harbor-offline-installer-v1.10.1.tgz
sudo ./install.sh
```

### 1.2.5 配置代理

```shell
sudo mkdir -p /etc/systemd/system/docker.service.d
cat << "EOF" | sudo tee /etc/systemd/system/docker.service.d/http-proxy.conf
[Service]
Environment="HTTP_PROXY=http://10.0.0.147:1080/" "HTTPS_PROXY=http://10.0.0.147:1080/" "NO_PROXY=localhost,127.0.0.1,registry.docker-cn.com"
EOF
sudo systemctl daemon-reload
sudo systemctl restart docker
systemctl show --property=Environment docker
```

## 2. microk8s 使用

### 2.1 安装

```shell
snap info microk8s	# 查看microk8s安装信息
sudo snap install microk8s --classic
sudo snap alias microk8s.kubectl kubectl
sudo snap unalias kubectl
microk8s.kubectl config view --raw > $HOME/.kube/config    # 生成kubeconfig配置信息
source <(microk8s.kubectl completion bash)
```

### 2.2 配置使用

```shell
microk8s.status       # 查看k8s状态插件
microk8s.enable dns dashboard rbac storage metrics-server ingress fluentd     # 启动插件
microk8s.stop         # 停止
microk8s.start        # 启动
microk8s.reset        # 重置

kubectl cluster-info              # 查看集群信息
kubectl get nodes -o wide         # 查看nodes信息
kubectl get services              # 查看services信息，缩写svc
kubectl get deployments           # 查看deployments信息，缩写deploy
kubectl get pods                  # 查看pods信息，缩写po
kubectl get all --all-namespaces  # 查看所有namespaces
kubectl delete deploy nginx-app   # 删除某个deploy
kubectl delete svc nginx-app      # 删除某个svc
kubectl delete pods --all         # 删除所有pod

kubectl run --image=nginx:alpine nginx-app --port=80  # 创建一个pod
kubectl describe pods nginx-app-7756966bc9-k6mcw      # 查看pod日志
kubectl expose deployment nginx-app --port=80 --target-port=80 --type=NodePort    # 创建一个service
kubectl describe service nginx-app                    # 查看service日志
kubectl scale --replicas=3 deployment/nginx-app       # deployment扩容
kubectl delete deployment/nginx-app                   # 删除deployment
kubectl delete svc/nginx-app                          # 删除service

kubectl port-forward nginx-app-7756966bc9-k6mcw 8081:80               # 端口转发到pod
kubectl port-forward deployment/nginx-app 8081:80                     # 端口转发到deployment
kubectl port-forward svc/nginx-app 8081:80                            # 端口转发到service，默认为127.0.0.1和:1
kubectl port-forward --address 0.0.0.0 svc/nginx-app 18001:80         # 端口转发到指定地址
```

### 2.3 示例

#### 2.3.1 简单命令示例

```shell
kubectl run nginx --image nginx --replicas 3
watch kubectl get all --all-namespaces
kubectl expose deployment nginx --port 80 --target-port 80 --type ClusterIP --selector=run=nginx --name nginx
watch kubectl get all
kubectl delete deployment/nginx
kubectl delete svc/nginx
```

#### 2.3.2 限制 POD 调度

##### 2.3.2.1 node 调度关闭

```shell
# 关闭调度
kubectl cordon yc
# 启用调度
kubectl uncordon yc
```

##### 2.3.2.2 node label 配置

```shell
#
kubectl describe nodes web1
kubectl label nodes web1 team=web
kubectl describe web1
```

##### 2.3.2.3 pod 设置

```yml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
  namespace: t2
spec:
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
        - name: nginx
          image: nginx
          resources:
            limits:
              memory: '128Mi'
              cpu: '500m'
          ports:
            - containerPort: 80
      nodeSelector:
        team: web
```

### 2.3.3 Dashboard 配置

```shell
kubectl apply -f << EOF
apiVersion: v1
kind: ServiceAccount
metadata:
    name: admin-user
    namespace: kube-system
EOF

kubectl apply -f << EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: admin-user
  namespace: kube-system
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
- kind: ServiceAccount
  name: admin-user
  namespace: kube-system
EOF

kubectl proxy --address="0.0.0.0" --accept-hosts="^*$"
kubectl -n kube-system describe secret $(kubectl -n kube-system get secret | grep admin-user | awk '{print $1}')
# http://10.0.0.5:8001/api/v1/namespaces/kube-system/services/https:kubernetes-dashboard:/proxy/#/login
```

### 2.4 常用命令

#### 2.4.1 基础命令

```shell
# kubectl get - list resources
kubectl get pods | svc | deploy

# kubectl describe - show detailed information about a resource
kubectl describe nginx-app-7756966bc9-x6d4r

# kubectl logs - print the logs from a container in a pod
kubectrl logs nginx-app-7756966bc9-x6d4r

# kubectl exec - execute a command on a container in a pod
kubectl exec -it nginx-app-7756966bc9-x6d4r sh

# 查看kubeconfig配置
kubectl config view

# 查看工作空间
kubectl config get-contexts
CURRENT   NAME               CLUSTER            AUTHINFO     NAMESPACE
*         yuchou             yuchou             user-bx5k5
          yuchou-localhost   yuchou-localhost   user-bx5k5

# 查看当前的工作空间
kubectl config current-context
yuchou

# 切换工作空间
kubectl config use-context yuchou-localhost
Switched to context "yuchou-localhost".

# 查看核心组件状态 - get componentstatuses
kubectl get cs
NAME                 STATUS    MESSAGE             ERROR
controller-manager   Healthy   ok
scheduler            Healthy   ok
etcd-0               Healthy   {"health":"true"}

# 查看集群信息
kubectl cluster-info

# 查看集群节点信息
kubectl get nodes -o wide

# 查看集群namespaces
kubectl get namespaces
NAME              STATUS   AGE
cattle-system     Active   39h
default           Active   39h
ingress-nginx     Active   39h
kube-node-lease   Active   39h
kube-public       Active   39h
kube-system       Active   39h
webtest           Active   18h

# 查看集群所有namespaces
kubectl get all --all-namespaces

# 查看集群所有namespaces的events
kubectl get events --all-namespaces

# 切换命名空间，默认是Default
kubectl config set-context --current --namespace=webtest
Context "yuchou" modified.

# 在webtest，创建一个deployment
kubectl create deploy nginx --image=nginx:alpine
deployment.apps/nginx created

# 查看deployment信息
kubectl get pods
NAME                    READY   STATUS    RESTARTS   AGE
nginx-77595c695-69bml   1/1     Running   0          81s

# 查看deployments信息
kubectl get pod --all-namespaces
NAMESPACE       NAME                                      READY   STATUS      RESTARTS   AGE
cattle-system   cattle-cluster-agent-795b77b7f8-kp8xg     1/1     Running     0          40h
cattle-system   cattle-node-agent-hmb5m                   1/1     Running     0          40h
cattle-system   kube-api-auth-qm7sw                       1/1     Running     0          40h
default         nginx-c88467859-kcmtg                     1/1     Running     0          30h
ingress-nginx   default-http-backend-5954bd5d8c-jnpt2     1/1     Running     0          40h
ingress-nginx   nginx-ingress-controller-lhxkd            1/1     Running     0          40h
kube-system     canal-k2tcc                               2/2     Running     0          40h
kube-system     coredns-autoscaler-5d5d49b8ff-dxjfx       1/1     Running     0          40h
kube-system     coredns-bdffbc666-w6btw                   1/1     Running     0          40h
kube-system     metrics-server-7f6bd4c888-j5flp           1/1     Running     0          40h
kube-system     rke-coredns-addon-deploy-job-htkkg        0/1     Completed   0          40h
kube-system     rke-ingress-controller-deploy-job-vphgv   0/1     Completed   0          40h
kube-system     rke-metrics-addon-deploy-job-tfrc9        0/1     Completed   0          40h
kube-system     rke-network-plugin-deploy-job-5zgh9       0/1     Completed   0          40h
webtest         nginx-77595c695-69bml                     1/1     Running     0          3m53s
```

#### 2.4.2 权限管理

```shell
# 列出namespace所有的serviceAccount资源
kubectl get serviceAccounts

# 创建build-rebot
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: build-robot
EOF

kubectl get serviceaccounts/build-robot -o yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  annotations:
    kubectl.kubernetes.io/last-applied-configuration: |
      {"apiVersion":"v1","kind":"ServiceAccount","metadata":{"annotations":{},"name":"build-robot","namespace":"default"}}
  creationTimestamp: "2019-10-04T07:16:54Z"
  name: build-robot
  namespace: default
  resourceVersion: "581157"
  selfLink: /api/v1/namespaces/default/serviceaccounts/build-robot
  uid: f1cb960f-e676-11e9-b6c7-14b31f00ed8d
secrets:
- name: build-robot-token-zl6gd

# 删除账号
kubectl delete serviceaccount/build-robot

kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: build-robot-secret
  annotations:
    kubernetes.io/service-account.name: build-robot
type: kubernetes.io/service-account-token
EOF

# 查看所有secrets
kubectl describe secrets

# 查看指定secrets
kubectl describe secrets/build-robot-token-h98pr
```

#### 2.4.3 API 管理

```shell
# API Versions
kubectl api-versions

# API resources
kubectl api-resources
```

### 2.5 常见问题

#### 2.5.1 代理问题

```shell
echo "HTTPS_PROXY=http://10.0.0.147:1080" >> /var/snap/microk8s/current/args/containerd-env
echo "--allow-privileged=true" >> /var/snap/microk8s/current/args/kubelet
echo "--allow-privileged=true" >> /var/snap/microk8s/current/args/kube-apiserver
systemctl restart snap.microk8s.daemon-kubelet.service
systemctl restart snap.microk8s.daemon-apiserver.service
```

#### 2.5.2 防火墙规则

```shell
microk8s.inspect          # 防火墙规则检查
sudo iptables -P FORWARD ACCEPT
sudo apt-get install iptables-persistent
```

### 2.6 部署工具

#### 2.6.1 draft

> draft [https://github.com/azure/draft]

```shell
# Helm Client
sudo snap install helm --classic

# Tiller
helm init
kubectl get pods --namespace kube-system

# draft
draft init        # 初始化环境
cd .draft/packs/github.com/Azure/draft/examples/example-python
draft create      # 创建draft配置
draft up          # 创建容器和部署
draft config set registry localhost:32000     # microk8s /var/snap/microk8s/current/args/containerd.toml
```

#### 2.6.2 skaffold

>

```shell
curl -Lo skaffold https://storage.googleapis.com/skaffold/releases/v0.34.1/skaffold-linux-amd64 && chmod +x skaffold && sudo mv skaffold /usr/local/bin

git clone https://github.com/GoogleContainerTools/skaffold
cd $HOME/skaffold/examples/getting-started
skaffold dev --default-repo localhost:32000
SKAFFOLD_DEFAULT_REPO=<myrepo> skaffold dev           # 环境变量指定本地仓库
skaffold config set --global default-repo <myrepo>    # 全局指定本地仓库
skaffold config set default-repo <myrepo>             # 当前指定本地仓库

skaffold init
skaffold dev      # 可监控代码更新，并自动部署
skaffold run      # 部署一次，且后台运行
```

## 3. Rancher2.0 安装

### 3.1 单机安装

#### 3.1.1 server

```shell
docker run -d --restart=unless-stopped \
-p 8000:80 -p 8443:443 \
-v /data/rancher:/var/lib/rancher/ \
-v /var/log/auditlog:/var/log/auditlog \
-e AUDIT_LEVEL=3 \
rancher/rancher:stable
```

#### 3.1.2 agent

```shell
sudo docker run -d --privileged --restart=unless-stopped \
--net=host -v /etc/kubernetes:/etc/kubernetes \
-v /var/run:/var/run rancher/rancher-agent:v2.2.7 \
--server https://10.0.0.2:8443 \
--token 8hsfdqxz26p4j4nm7blczqt2rzhm6w59wjlljtpsgtqj55sxdwsdtb \
--ca-checksum 8df51f784aaac6c9b9478eeeeeecda9db8ca52d676c982e93c5ba95109491dec \
--etcd --controlplane --worker
```

#### 3.1.3 rancher cli

```shell
# Bearer Token
rancher login https://10.0.0.2:8443/ -t token-qv9l9:2lpthbz5knnvv55xjbj67b6v9qt6d66g82dn897lgtfglzgfxz5qrr

# install kubectl
curl -LO https://storage.googleapis.com/kubernetes-release/release/`curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt`/bin/linux/amd64/kubectl
mv kubectl /usr/local/bin/
chmod 755 /usr/local/bin/kubectl
echo 'source <(kubectl completion bash)' >>~/.bashrc
echo 'source <(kubectl completion zsh)' >>~/.zshrc

rancher kubectl get nodes
rancher kubectl get po
rancher kubectl get deploy
rancher kubectl get svc
rancher kubectl get ingress

rancher kubectl create -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: webapp
spec:
  containers:
    - name: webapp
      image: massimocannavo/webapp
EOF
```

#### 3.1.4 使用 kubectl

```shell
# 登录rancher下载集群kubeconfig文件
mkdir -p ~/.kube
vim ~/.kube/config
...
kubectl get pods
```

#### 3.1.5 rancher demo 示例

```shell
# https://github.com/yuchou87/rancher-demo
kubectl apply -f yaml/app1.yaml
kubectl apply -f yaml/app2.yaml
kubectl apply -f yaml/nginx.yaml
kubectl apply -f yaml/ingress.yaml
kubectl apply -f yaml/t2.yaml

# 使用目录下的所有清单文件来创建资源
kubectl apply -f ./yaml

kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: app1
spec:
  type: ClusterIP
  selector:
    app: app1
  ports:
  - name: app1
    port: 8080
    targetPort: 8080
EOF

# 获取project ID
rancher projects | grep Default | awk -F ' ' '{ print $1 }'

# 设置namespace到指定project
kubectl annotate namespace t2 field.cattle.io/projectId=c-sqc8w:project-2bmmx
```

#### 3.1.6 使用 kong 管理 ingress

> [kubernetes-ingress-controller](https://github.com/Kong/kubernetes-ingress-controller)
>
> [kubernetes-ingress-controller doc](https://github.com/Kong/kubernetes-ingress-controller/blob/master/docs/guides/getting-started.md)

```shell
# 修改为 type: nodePort 或者把kong的hostPort设置一下
kubectl apply -f https://bit.ly/k4k8s
```

#### 3.1.7 istio 管理

##### 3.1.7.1 安装 demo

```shell
# 1. 安装istio
curl -L https://istio.io/downloadIstio | sh -
istioctl manifest apply --set profile=demo

kubectl get svc -n istio-system

# 所有 `STATUS` 为 `Running`
kubectl get pods -n istio-system

# 2. 部署demo及测试 https://istio.io/docs/examples/bookinfo/
kubectl label namespace default istio-injection=enabled

cd $HOME/istio-1.5.2/
kubectl apply -f samples/bookinfo/platform/kube/bookinfo.yaml
kubectl get services
kubectl get pods
kubectl exec -it $(kubectl get pod -l app=ratings -o jsonpath='{.items[0].metadata.name}') -c ratings -- curl productpage:9080/productpage | grep -o "<title>.*</title>"

kubectl apply -f samples/bookinfo/networking/bookinfo-gateway.yaml
kubectl get gateway

# 3. 确定 ingress IP 和端口，没有负载均衡，则使用nodeport
kubectl get svc istio-ingressgateway -n istio-system
export INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="http2")].nodePort}')
export SECURE_INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="https")].nodePort}')
# export INGRESS_HOST=<workerNodeAddress>
export INGRESS_HOST=10.0.0.5
curl -s http://${GATEWAY_URL}/productpage | grep -o "<title>.*</title>"

# 4. 配置ingress https://istio.io/zh/docs/examples/microservices-istio/bookinfo-kubernetes/
kubectl apply -f - <<EOF
apiVersion: extensions/v1beta1
kind: Ingress
metadata:
  name: bookinfo
spec:
  rules:
  - host: bookinfo.example.com
    http:
      paths:
      - path: /productpage
        backend:
          serviceName: productpage
          servicePort: 9080
      - path: /login
        backend:
          serviceName: productpage
          servicePort: 9080
      - path: /logout
        backend:
          serviceName: productpage
          servicePort: 9080
      - path: /static
        backend:
          serviceName: productpage
          servicePort: 9080
EOF
curl -s bookinfo.example.com/productpage | grep -o "<title>.*</title>"
```

##### 3.1.7.2 istio 插件使用

```shell
# 1. kiali, 默认admin/admin
istioctl dashboard kiali
sudo kubectl port-forward -n istio-system kiali-696bb665-t8qbh  --address 0.0.0.0 90:20001
while :; do curl -s bookinfo.example.com/productpage | grep -o "<title>.*</title>";sleep 1;done

# 2.远程访问 https://istio.io/zh/docs/tasks/observability/gateways/
# 2.1 Grafana
cat <<EOF | kubectl apply -f -
apiVersion: networking.istio.io/v1alpha3
kind: Gateway
metadata:
  name: grafana-gateway
  namespace: istio-system
spec:
  selector:
    istio: ingressgateway
  servers:
  - port:
      number: 15031
      name: http-grafana
      protocol: HTTP
    hosts:
    - "*"
---
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: grafana-vs
  namespace: istio-system
spec:
  hosts:
  - "*"
  gateways:
  - grafana-gateway
  http:
  - match:
    - port: 15031
    route:
    - destination:
        host: grafana
        port:
          number: 3000
---
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: grafana
  namespace: istio-system
spec:
  host: grafana
  trafficPolicy:
    tls:
      mode: DISABLE
---
EOF

# 2.2 Kiali
cat <<EOF | kubectl apply -f -
apiVersion: networking.istio.io/v1alpha3
kind: Gateway
metadata:
  name: kiali-gateway
  namespace: istio-system
spec:
  selector:
    istio: ingressgateway
  servers:
  - port:
      number: 15029
      name: http-kiali
      protocol: HTTP
    hosts:
    - "*"
---
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: kiali-vs
  namespace: istio-system
spec:
  hosts:
  - "*"
  gateways:
  - kiali-gateway
  http:
  - match:
    - port: 15029
    route:
    - destination:
        host: kiali
        port:
          number: 20001
---
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: kiali
  namespace: istio-system
spec:
  host: kiali
  trafficPolicy:
    tls:
      mode: DISABLE
---
EOF

# 2.3 Prometheus
cat <<EOF | kubectl apply -f -
apiVersion: networking.istio.io/v1alpha3
kind: Gateway
metadata:
  name: prometheus-gateway
  namespace: istio-system
spec:
  selector:
    istio: ingressgateway
  servers:
  - port:
      number: 15030
      name: http-prom
      protocol: HTTP
    hosts:
    - "*"
---
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: prometheus-vs
  namespace: istio-system
spec:
  hosts:
  - "*"
  gateways:
  - prometheus-gateway
  http:
  - match:
    - port: 15030
    route:
    - destination:
        host: prometheus
        port:
          number: 9090
---
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: prometheus
  namespace: istio-system
spec:
  host: prometheus
  trafficPolicy:
    tls:
      mode: DISABLE
---
EOF

# 2.4 tracing
cat <<EOF | kubectl apply -f -
apiVersion: networking.istio.io/v1alpha3
kind: Gateway
metadata:
  name: tracing-gateway
  namespace: istio-system
spec:
  selector:
    istio: ingressgateway
  servers:
  - port:
      number: 15032
      name: http-tracing
      protocol: HTTP
    hosts:
    - "*"
---
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: tracing-vs
  namespace: istio-system
spec:
  hosts:
  - "*"
  gateways:
  - tracing-gateway
  http:
  - match:
    - port: 15032
    route:
    - destination:
        host: tracing
        port:
          number: 80
---
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: tracing
  namespace: istio-system
spec:
  host: tracing
  trafficPolicy:
    tls:
      mode: DISABLE
---
EOF

# 3. 访问
# Kiali: http://<IP ADDRESS OF CLUSTER INGRESS>:15029/
# Prometheus: http://<IP ADDRESS OF CLUSTER INGRESS>:15030/
# Grafana: http://<IP ADDRESS OF CLUSTER INGRESS>:15031/
# Tracing: http://<IP ADDRESS OF CLUSTER INGRESS>:15032/
```

### 3.2 API 管理

#### 3.2.1 API 访问

> [访问 k8s 集群](https://kubernetes.io/zh/docs/tasks/access-application-cluster/access-cluster/)

##### 3.2.1.1 证书访问

```shell
# 证书保存在/etc/kubernetes/ssl/目录
ls
certs                                    kube-node.pem
kube-apiserver-key.pem                   kube-proxy-key.pem
kube-apiserver-proxy-client-key.pem      kube-proxy.pem
kube-apiserver-proxy-client.pem          kube-scheduler-key.pem
kube-apiserver-requestheader-ca-key.pem  kube-scheduler.pem
kube-apiserver-requestheader-ca.pem      kube-service-account-token-key.pem
kube-apiserver.pem                       kube-service-account-token.pem
kube-ca-key.pem                          kubecfg-kube-apiserver-proxy-client.yaml
kube-ca.pem                              kubecfg-kube-apiserver-requestheader-ca.yaml
kube-controller-manager-key.pem          kubecfg-kube-controller-manager.yaml
kube-controller-manager.pem              kubecfg-kube-node.yaml
kube-etcd-10-0-0-5-key.pem               kubecfg-kube-proxy.yaml
kube-etcd-10-0-0-5.pem                   kubecfg-kube-scheduler.yaml
kube-node-key.pem


# 请求api接口
sudo curl -s  --cacert kube-ca.pem --cert kube-apiserver.pem --key kube-apiserver-key.pem -XGET 'https://localhost:6443/api?timeout=32s' |python3 -m json.tool
{
    "kind": "APIVersions",
    "versions": [
        "v1"
    ],
    "serverAddressByClientCIDRs": [
        {
            "clientCIDR": "0.0.0.0/0",
            "serverAddress": "10.0.0.5:6443"
        }
    ]
}

# 请求api/v1接口
sudo curl -s  --cacert kube-ca.pem --cert kube-apiserver.pem --key kube-apiserver-key.pem -XGET 'https://localhost:6443/api/v1?timeout=32s' |python3 -m json.tool
{
    "kind": "APIResourceList",
    "groupVersion": "v1",
    "resources": [
        {
            "name": "bindings",
            "singularName": "",
            "namespaced": true,
            "kind": "Binding",
            "verbs": [
                "create"
            ]
        },
       ...
        {
            "name": "services/status",
            "singularName": "",
            "namespaced": true,
            "kind": "Service",
            "verbs": [
                "get",
                "patch",
                "update"
            ]
        }
    ]
}

```

##### 3.2.1.2 HTTP Token 访问

```go
APISERVER=$(kubectl config view | grep server | cut -f 2- -d ":" | tr -d " ")

$TOKEN=$(kubectl describe secret $(kubectl get secrets | grep default | cut -f1 -d ' ') | grep -E '^token' | cut -f2 -d':' | tr -d '\t')

curl -k https://10.0.0.5:6443/api --header "Authorization: Bearer $TOKEN"
{
  "kind": "APIVersions",
  "versions": [
    "v1"
  ],
  "serverAddressByClientCIDRs": [
    {
      "clientCIDR": "0.0.0.0/0",
      "serverAddress": "10.0.0.5:6443"
    }
  ]
}
```

#### 3.2.2 API 列表

##### 3.2.2.1 核心接口

```shell
# /api
# /api/v1
```

##### 3.2.2.2 命名接口

```shell
# /apis
# /api/apps
# /api/apps/v1
```

##### 3.2.2.3 查看接口

```shell
kubectl api-versions
kubectl api-resources
```

### 3.3 常见问题

#### 3.3.1 时区不一致导致的错误

> Failed to connect to proxy” error=“x509: certificate has expired or is not yet valid

```shell
docker logs xxxxx
ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
# 建议安装ntp服务器
yum -y install ntp
# 启用ntp
systemctl start ntpd && systemctl enable ntpd
timedatectl
```

## 4. K8s helm 包管理

### 4.1 helm 安装

```shell
#
sudo snap install helm --classic
+------------------+---------------------------+--------------------------------+-------------------------+
| Operating System | Cache Path                | Configuration Path             | Data Path               |
+------------------+---------------------------+--------------------------------+-------------------------+
| Linux            | $HOME/.cache/helm         | $HOME/.config/helm             | $HOME/.local/share/helm |
| macOS            | $HOME/Library/Caches/helm | $HOME/Library/Preferences/helm | $HOME/Library/helm      |
| Windows          | %TEMP%\helm               | %APPDATA%\helm                 | %APPDATA%\helm          |
+------------------+---------------------------+--------------------------------+-------------------------+

echo 'source <(helm completion zsh)' >> ~/.zshrc
```

### 4.2 helm 使用

```shell
# 添加默认仓库
helm repo add stable https://kubernetes-charts.storage.googleapis.com/
helm repo add stable https://kubernetes.oss-cn-hangzhou.aliyuncs.com/charts

# 移除默认的 Chart 仓库
helm repo remove stable

# 查看仓库
helm repo list

# 仓库更新
helm repo update

# 搜索默认仓库
helm search repo stable

# 搜索官方hub
helm search hub

# 搜索app
helm search repo postgres

# 查看app
helm show chart stable/postgresql

# 查看app所有信息
helm show all stable/postgresql

# 安装app
helm install stable/postgresql --generate-name

# 查看app安装列表
helm ls

# 卸载app
helm uninstall postgresql-1581732412

# 创建chart
helm create mychart

# 打包chart
helm package mychart

# chart检查
helm lint mychart

# 本地chart安装
helm install ./mychart --generate-name
helm install mychart-0.1.0.tgz --generate-name

# 指定chart名称
helm install mychart ./mychart

# 指定chart的namespace
helm install mychart ./mychart -n test

# 调试安装
helm install mychart-0.1.0.tgz --generate-name --dry-run --debug

# 查看app的yaml
helm get manifest mychart-0-1581772160
```

### 4.3 helm chart

> [chart](https://helm.sh/docs/topics/charts/)

### 4.4 helm chart hook

### 4.5 helm chart server

#### 4.5.1 local server

> [chartmuseum](https://chartmuseum.com/docs/#using-with-local-filesystem-storage)

```shell
curl -LO https://s3.amazonaws.com/chartmuseum/release/latest/bin/linux/amd64/chartmuseum
chmod +x ./chartmuseum
mv ./chartmuseum /usr/local/bin

chartmuseum --debug --port=8080 \
  --storage="local" \
  --storage-local-rootdir="./chartstorage"
```

#### 4.5.2 push chart

```shell
# 安装插件
helm plugin install https://github.com/chartmuseum/helm-push
helm repo add yuchou http://localhost:8080

# 推送chart
helm push mychart/ yuchou
# push简短的hash
helm push mychart/ --version="$(git log -1 --pretty=format:%h)" yuchou
# push完整的hash
helm push mychart/ --version="$(git log -1 --pretty=format:%H)" yuchou
helm push mychart-0.3.2.tgz yuchou
helm push mychart-0.3.2.tgz http://localhost:8080
# 更新依赖并提交
helm push mynginx yuchou -d

# 更新repo
helm repo update
# 搜索所有chart
helm search repo yuchou/ -l
helm search repo yuchou --devel -l
helm install yuchou/mychart
helm install yuchou/mychart --version 1.2.22 --generate-name --dry-run --debug
helm install http://localhost:8080/charts/mychart-39457bf.tgz --generate-name --dry-run --debug

helm install demo yuchou/mychart --debug --set myapp1.enabled=false
helm upgrade demo yuchou/mychart --set myapp1.enabled=false
```

### 4.6 helm 开发

> [go sdk](https://helm.sh/docs/topics/advanced/#go-sdk)
>
> [helm v3](https://pkg.go.dev/helm.sh/helm/v3)
>
> [template 操作](https://golang.org/pkg/text/template/)

### 4.7 helm 资料

> [rancher chart](https://github.com/rancher/charts)
>
> [helm chart](https://github.com/helm/charts)

## 5. 开发环境配置

### 5.1 基础环境

```shell
sudo apt install libmysqlclient-dev
```

### 5.2 zsh 安装

```shell
sudo apt install -y zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/robbyrussell/oh-my-zsh/master/tools/install.sh)"
chsh -s $(which zsh)
```

### 5.3 开发语言

```shell
sudo snap install go --classic
sudo snap install node --classic --channel=10
sudo snap install kubectl --classic
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.35.0/install.sh | bash
nvm install v10.16
curl --compressed -o- -L https://yarnpkg.com/install.sh | bash
yarn global add @vue/cli
tee -a .zshrc <<EOF
export PATH=/home/yuchou/.yarn/bin:$PATH
EOF

sudo apt install python3 python3-dev python3-pip python3-venv
sudo ln -s /usr/bin/python3 /usr/bin/python
sudo ln -s /usr/bin/pip3 /usr/bin/pip
mkdir -p $HOME/.pip
cat << "EOF" | tee .pip/pip.conf
[global]
index-url = https://mirrors.ustc.edu.cn/pypi/web/simple
format = columns
EOF

```

## 6. Grpc 示例

### 6.1 安装

```shell
sudo snap install protobuf --classic      # 安装protobuf
go get -u -v google.golang.org/grpc
go get -u -v github.com/golang/protobuf/protoc-gen-go

vi ~/.zshrc
export GOPATH="/home/yuchou/go"
export PATH=$PATH:$GOPATH/bin
```

## 7. nfs 服务器

### 7.1 安装

```shell
sudo apt install nfs-kernel-server
sudo mkdir -p /mnt/public
sudo chown -R nobody:nogroup /mnt/public/
sudo chmod -R 777 /mnt/public/
```

### 7.2 文件共享

```shell
cat << EOF >> /etc/exports
/mnt/public    *(rw,sync,no_root_squash,no_all_squash,no_subtree_check)
EOF

sudo systemctl restart nfs-kernel-server
```

## 8. minikube

### 8.1 安装

#### 8.1.1 VirtualBox

```shell
wget -q https://www.virtualbox.org/download/oracle_vbox_2016.asc -O- | sudo apt-key add -
wget -q https://www.virtualbox.org/download/oracle_vbox.asc -O- | sudo apt-key add -

sudo add-apt-repository "deb [arch=amd64] http://download.virtualbox.org/virtualbox/debian $(lsb_release -cs) contrib"
sudo apt update
sudo apt install virtualbox-6.1

wget https://download.virtualbox.org/virtualbox/6.1.0/Oracle_VM_VirtualBox_Extension_Pack-6.1.0.vbox-extpack
sudo VBoxManage extpack install Oracle_VM_VirtualBox_Extension_Pack-6.1.0.vbox-extpack
```

#### 8.1.2 minikube

```shell
curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64 \
  && chmod +x minikube
sudo install minikube /usr/local/bin
```

### 8.2 配置

```shell
minikube config set memory 8192           # 配置minikube内存大小
minikube config set disk-size 40g         # 配置minikube硬盘大小
minikube config view                      # 显示config配置
minikube config set WantReportErrorPrompt false       # 关闭错误报告提示

minikube start --registry-mirror=https://registry.docker-cn.com   # 启动集群，默认使用virtualbox
Starting local Kubernetes v1.10.0 cluster...
Starting VM...
Getting VM IP address...
Moving files into cluster...
Setting up certs...
Connecting to cluster...
Setting up kubeconfig...
Starting cluster components...
Kubectl is now configured to use the cluster.
Loading cached images from config file.

minikube status       # 查看集群状态
minikube: Running
cluster: Running
kubectl: Correctly Configured: pointing to minikube-vm at 192.168.99.100

minikube stop         # 停止集群

minikube delete       # 删除集群

minikube ip           # 获取IP地址
192.168.99.100

minikube dashboard    # 打开webUI控制台
```

## 9. GraphQL

### 9.1 安装

```shell
# https://github.com/hasura/graphql-engine/tree/master/install-manifests
wget https://raw.githubusercontent.com/hasura/graphql-engine/master/install-manifests/docker-compose-pgadmin/docker-compose.yaml
docker-compose up -d
docker ps
# http://localhost:8080/console
```

### 9.2 使用

> <https://docs.hasura.io/1.0/graphql/manual/index.html>

## 10. 云服务

### 10.1 Heroku

#### 10.1.1 基本使用

> [Heroku](https://devcenter.heroku.com/)

```shell
sudo snap install heroku --classic

git clone https://github.com/heroku/go-getting-started.git
cd go-getting-started

# 创建app
heroku create
# 推送代码到heroku
git push heroku master
# 访问app 主网站
heroku open
# 访问app 指定路径
heroku open mark
# 查看日志
heroku logs --tail

# 本地调试
go build -o bin/go-getting-started -v .
heroku local web
```

#### 10.1.2 高级使用

##### 10.1.2.1 Procfile

> [Procfile](https://devcenter.heroku.com/articles/procfile)

#### 10.1.2.2 扩容

> [dynos](https://devcenter.heroku.com/articles/dynos)

```shell
heroku ps
heroku ps:scale web=0
heroku ps:scale web=1
```

### 10.2 Digitalocean

#### 10.2.1 安装

> [How To Use Doctl, the Official DigitalOcean Command-Line Client](https://www.digitalocean.com/community/tutorials/how-to-use-doctl-the-official-digitalocean-command-line-client)

```shell
sudo snap install doctl
doctl version
doctl auth init
doctl compute droplet list
doctl compute size list
doctl compute region list
doctl compute image list-distribution
doctl compute ssh <droplet-name>
```

## 11. Kubernetes 开发

> [Kubernetes Dev Setup](https://hackmd.io/uPkoKaQjS56ZVb8U1AtuzQ)

### 11.1 本地调试

```shell
git clone --depth=1 https://github.com/kubernetes/kubernetes.git

cd kubernetes
hack/install-etcd.sh
hack/local-up-cluster.sh
# 不编译直接运行
hack/local-up-cluster.sh -O

export KUBECONFIG=/var/run/kubernetes/admin.kubeconfig

cluster/kubectl.sh get pods
cluster/kubectl.sh get services
cluster/kubectl.sh get replicationcontrollers
cluster/kubectl.sh run my-nginx --image=nginx --replicas=2 --port=80

# 日志
/tmp/kube-apiserver.log
/tmp/kube-controller-manager.log

/tmp/kube-proxy.log
/tmp/kube-scheduler.log
/tmp/kubelet.log
```

### 11.2 使用 kind 搭建本地测试集群

> [kind](https://github.com/kubernetes-sigs/kind)

#### 11.2.1 安装

```shell
curl -Lo ./kind "https://github.com/kubernetes-sigs/kind/releases/download/v0.7.0/kind-$(uname)-amd64"
chmod +x ./kind
mv ./kind /usr/bin/kind

tee -a .zshrc <<EOF
source <(kind completion zsh)
EOF
```

#### 11.2.2 基本使用

```shell
# 默认镜像
kind create cluster
kind delete cluster

# 自定义镜像
go get -v k8s.io/kubernetes
kind build node-image
kind create cluster --image kindest/node:latest
kind create cluster --image kindest/node:v1.18.0 --name yctest
kubectl cluster-info --context kind-yctest
kind delete cluster --name yctest

```

#### 11.2.3 安装 dashboard

##### 11.2.3.1 集群配置

```shell
cat <<EOF | kind create cluster --image kindest/node:v1.18.0 --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
kubeadmConfigPatches:
  - |
    kind: InitConfiguration
    nodeRegistration:
      kubeletExtraArgs:
        node-labels: "ingress-ready=true"
        authorization-mode: "AlwaysAllow"
nodes:
  - role: control-plane
    extraPortMappings:
      - containerPort: 30080
        hostPort: 7070
      - containerPort: 80
        hostPort: 80
        protocol: TCP
      - containerPort: 443
        hostPort: 443
        protocol: TCP
  - role: worker
EOF

kind create cluster --image kindest/node:v1.18.0 --config kind.yaml
```

##### 11.2.3.2 Dashboard 配置

```shell
kubectl apply -f << EOF
# Copyright 2017 The Kubernetes Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

apiVersion: v1
kind: Namespace
metadata:
  name: kubernetes-dashboard

---
apiVersion: v1
kind: ServiceAccount
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
  namespace: kubernetes-dashboard

---
kind: Service
apiVersion: v1
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
  namespace: kubernetes-dashboard
spec:
  type: NodePort
  ports:
    - port: 443
      targetPort: 8443
      nodePort: 30080
  selector:
    k8s-app: kubernetes-dashboard

---
apiVersion: v1
kind: Secret
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard-certs
  namespace: kubernetes-dashboard
type: Opaque

---
apiVersion: v1
kind: Secret
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard-csrf
  namespace: kubernetes-dashboard
type: Opaque
data:
  csrf: ""

---
apiVersion: v1
kind: Secret
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard-key-holder
  namespace: kubernetes-dashboard
type: Opaque

---
kind: ConfigMap
apiVersion: v1
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard-settings
  namespace: kubernetes-dashboard

---
kind: Role
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
  namespace: kubernetes-dashboard
rules:
  # Allow Dashboard to get, update and delete Dashboard exclusive secrets.
  - apiGroups: [""]
    resources: ["secrets"]
    resourceNames:
      [
        "kubernetes-dashboard-key-holder",
        "kubernetes-dashboard-certs",
        "kubernetes-dashboard-csrf",
      ]
    verbs: ["get", "update", "delete"]
    # Allow Dashboard to get and update 'kubernetes-dashboard-settings' config map.
  - apiGroups: [""]
    resources: ["configmaps"]
    resourceNames: ["kubernetes-dashboard-settings"]
    verbs: ["get", "update"]
    # Allow Dashboard to get metrics.
  - apiGroups: [""]
    resources: ["services"]
    resourceNames: ["heapster", "dashboard-metrics-scraper"]
    verbs: ["proxy"]
  - apiGroups: [""]
    resources: ["services/proxy"]
    resourceNames:
      [
        "heapster",
        "http:heapster:",
        "https:heapster:",
        "dashboard-metrics-scraper",
        "http:dashboard-metrics-scraper",
      ]
    verbs: ["get"]

---
kind: ClusterRole
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
rules:
  # Allow Metrics Scraper to get metrics from the Metrics server
  - apiGroups: ["metrics.k8s.io"]
    resources: ["pods", "nodes"]
    verbs: ["get", "list", "watch"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
  namespace: kubernetes-dashboard
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: kubernetes-dashboard
subjects:
  - kind: ServiceAccount
    name: kubernetes-dashboard
    namespace: kubernetes-dashboard

---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: kubernetes-dashboard
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: kubernetes-dashboard
subjects:
  - kind: ServiceAccount
    name: kubernetes-dashboard
    namespace: kubernetes-dashboard

---
kind: Deployment
apiVersion: apps/v1
metadata:
  labels:
    k8s-app: kubernetes-dashboard
  name: kubernetes-dashboard
  namespace: kubernetes-dashboard
spec:
  replicas: 1
  revisionHistoryLimit: 10
  selector:
    matchLabels:
      k8s-app: kubernetes-dashboard
  template:
    metadata:
      labels:
        k8s-app: kubernetes-dashboard
    spec:
      containers:
        - name: kubernetes-dashboard
          image: kubernetesui/dashboard:v2.0.0
          imagePullPolicy: Always
          ports:
            - containerPort: 8443
              protocol: TCP
          args:
            - --auto-generate-certificates
            - --namespace=kubernetes-dashboard
            # Uncomment the following line to manually specify Kubernetes API server Host
            # If not specified, Dashboard will attempt to auto discover the API server and connect
            # to it. Uncomment only if the default does not work.
            # - --apiserver-host=http://my-address:port
          volumeMounts:
            - name: kubernetes-dashboard-certs
              mountPath: /certs
              # Create on-disk volume to store exec logs
            - mountPath: /tmp
              name: tmp-volume
          livenessProbe:
            httpGet:
              scheme: HTTPS
              path: /
              port: 8443
            initialDelaySeconds: 30
            timeoutSeconds: 30
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            runAsUser: 1001
            runAsGroup: 2001
      volumes:
        - name: kubernetes-dashboard-certs
          secret:
            secretName: kubernetes-dashboard-certs
        - name: tmp-volume
          emptyDir: {}
      serviceAccountName: kubernetes-dashboard
      nodeSelector:
        "kubernetes.io/os": linux
      # Comment the following tolerations if Dashboard must not be deployed on master
      tolerations:
        - key: node-role.kubernetes.io/master
          effect: NoSchedule

---
kind: Service
apiVersion: v1
metadata:
  labels:
    k8s-app: dashboard-metrics-scraper
  name: dashboard-metrics-scraper
  namespace: kubernetes-dashboard
spec:
  ports:
    - port: 8000
      targetPort: 8000
  selector:
    k8s-app: dashboard-metrics-scraper

---
kind: Deployment
apiVersion: apps/v1
metadata:
  labels:
    k8s-app: dashboard-metrics-scraper
  name: dashboard-metrics-scraper
  namespace: kubernetes-dashboard
spec:
  replicas: 1
  revisionHistoryLimit: 10
  selector:
    matchLabels:
      k8s-app: dashboard-metrics-scraper
  template:
    metadata:
      labels:
        k8s-app: dashboard-metrics-scraper
      annotations:
        seccomp.security.alpha.kubernetes.io/pod: "runtime/default"
    spec:
      containers:
        - name: dashboard-metrics-scraper
          image: kubernetesui/metrics-scraper:v1.0.4
          ports:
            - containerPort: 8000
              protocol: TCP
          livenessProbe:
            httpGet:
              scheme: HTTP
              path: /
              port: 8000
            initialDelaySeconds: 30
            timeoutSeconds: 30
          volumeMounts:
            - mountPath: /tmp
              name: tmp-volume
          securityContext:
            allowPrivilegeEscalation: false
            readOnlyRootFilesystem: true
            runAsUser: 1001
            runAsGroup: 2001
      serviceAccountName: kubernetes-dashboard
      nodeSelector:
        "kubernetes.io/os": linux
      # Comment the following tolerations if Dashboard must not be deployed on master
      tolerations:
        - key: node-role.kubernetes.io/master
          effect: NoSchedule
      volumes:
        - name: tmp-volume
          emptyDir: {}

EOF

kubectl apply -f << EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: admin-user
  namespace: kubernetes-dashboard
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: admin-user
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
  - kind: ServiceAccount
    name: admin-user
    namespace: kubernetes-dashboard
EOF

kubectl -n kubernetes-dashboard describe secret $(kubectl -n kubernetes-dashboard get secret | grep admin-user | awk '{print $1}')

https://10.0.0.5:7070/
```

##### 11.2.3.4 Ingress 配置

```shell
kubectl apply -f https://projectcontour.io/quickstart/contour.yaml

kubectl patch daemonsets -n projectcontour envoy -p '{"spec":{"template":{"spec":{"nodeSelector":{"ingress-ready":"true"},"tolerations":[{"key":"node-role.kubernetes.io/master","operator":"Equal","effect":"NoSchedule"}]}}}}'

kubectl apply -f https://bit.ly/k4k8s
```

## 12. 其他

### 12.1 添加启动服务

> [Systemd 入门教程：实战篇](https://www.ruanyifeng.com/blog/2016/03/systemd-tutorial-part-two.html)
>
> [Systemd 入门教程：命令篇](http://www.ruanyifeng.com/blog/2016/03/systemd-tutorial-commands.html)

```shell
tee -a /etc/systemd/system/sslvpn.service <<EOF
[Unit]
Description=SSLVPN Client Service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/bin/sslvpn.sh

[Install]
WantedBy=multi-user.target
EOF

systemctl enable /etc/systemd/system/sslvpn.service
```

### 12.2 theia

> [theia](https://github.com/eclipse-theia/theia)

```shell
docker run -it --init -p 3000:3000 -v "$(pwd):/home/project:cached" theiaide/theia-full
```

### 12.3 sonarqube

```shell
vim /etc/security/limits.conf
* soft nofile 300000
* hard nofile 300000
* soft nproc 102400
* soft memlock unlimited
* hard memlock unlimited
echo "vm.max_map_count=262144" > /etc/sysctl.conf
sudo sysctl -p

tee -a sonarqube-docker-compose.yml << EOF
version: "3"

services:
  sonarqube:
    image: sonarqube
    expose:
      - 9000
    ports:
      - "127.0.0.1:9000:9000"
    networks:
      - sonarnet
    environment:
      - SONARQUBE_JDBC_URL=jdbc:postgresql://db:5432/sonar
      - SONARQUBE_JDBC_USERNAME=sonar
      - SONARQUBE_JDBC_PASSWORD=sonar
    volumes:
      - sonarqube_conf:/opt/sonarqube/conf
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_bundled-plugins:/opt/sonarqube/lib/bundled-plugins

  db:
    image: postgres
    networks:
      - sonarnet
    environment:
      - POSTGRES_USER=sonar
      - POSTGRES_PASSWORD=sonar
    volumes:
      - postgresql:/var/lib/postgresql
      - postgresql_data:/var/lib/postgresql/data

networks:
  sonarnet:

volumes:
  sonarqube_conf:
  sonarqube_data:
  sonarqube_extensions:
  sonarqube_bundled-plugins:
  postgresql:
  postgresql_data:
EOF
```

### 12.4 Elasticsearch

> [elasticsearch reference](https://www.elastic.co/guide/en/elasticsearch/reference/current/docker.html)

#### 12.4.1 单节点

```shell
docker run -p 9200:9200 -p 9300:9300 -e "discovery.type=single-node" docker.elastic.co/elasticsearch/elasticsearch:7.7.0

```

#### 12.4.2 多节点

> [elastic-stack-get-started](https://www.elastic.co/guide/en/elastic-stack-get-started/current/get-started-docker.html#get-started-docker)

```shell
tee -a docker-compose.yml << EOF
version: '2.2'
services:
  es01:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.7.0
    container_name: es01
    environment:
      - node.name=es01
      - cluster.name=es-docker-cluster
      - discovery.seed_hosts=es02,es03
      - cluster.initial_master_nodes=es01,es02,es03
      - bootstrap.memory_lock=true
      - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
    ulimits:
      memlock:
        soft: -1
        hard: -1
    volumes:
      - data01:/usr/share/elasticsearch/data
    ports:
      - 9200:9200
    networks:
      - elastic

  es02:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.7.0
    container_name: es02
    environment:
      - node.name=es02
      - cluster.name=es-docker-cluster
      - discovery.seed_hosts=es01,es03
      - cluster.initial_master_nodes=es01,es02,es03
      - bootstrap.memory_lock=true
      - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
    ulimits:
      memlock:
        soft: -1
        hard: -1
    volumes:
      - data02:/usr/share/elasticsearch/data
    ports:
      - 9201:9201
    networks:
      - elastic

  es03:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.7.0
    container_name: es03
    environment:
      - node.name=es03
      - cluster.name=es-docker-cluster
      - discovery.seed_hosts=es01,es02
      - cluster.initial_master_nodes=es01,es02,es03
      - bootstrap.memory_lock=true
      - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
    ulimits:
      memlock:
        soft: -1
        hard: -1
    volumes:
      - data03:/usr/share/elasticsearch/data
    ports:
      - 9202:9202
    networks:
      - elastic

  kib01:
    image: docker.elastic.co/kibana/kibana:7.7.0
    container_name: kib01
    ports:
      - 5601:5601
    environment:
      ELASTICSEARCH_URL: http://es01:9200
      ELASTICSEARCH_HOSTS: http://es01:9200
    networks:
      - elastic

volumes:
  data01:
    driver: local
  data02:
    driver: local
  data03:
    driver: local

networks:
  elastic:
    driver: bridge
EOF
```

### 12.5 metabase

> [metabase guide](https://www.metabase.com/docs/latest/operations-guide/installing-metabase.html)

```shell
tee -a docker-compose.yml << EOF
version: "3.5"

services:
  postgres:
    image: postgres:12
    volumes:
      - "./db_data:/var/lib/postgresql/data"
    restart: always
    environment:
      POSTGRES_DB: metabase
      POSTGRES_USER: metabase_usr
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}

  metabase:
    depends_on:
      - postgres
    image: metabase/metabase
    ports:
      - "3000:3000"
    restart: always
    environment:
      JAVA_TIMEZONE: Europe/Istanbul
      MB_ENCRYPTION_SECRET_KEY: ${MB}
      MB_DB_TYPE: postgres
      MB_DB_DBNAME: metabase
      MB_DB_PORT: 5432
      MB_DB_USER: metabase_usr
      MB_DB_PASS: ${POSTGRES_PASSWORD}
      MB_DB_HOST: postgres

  pgadmin:
    depends_on:
      - postgres
    image: dpage/pgadmin4
    ports:
      - "3001:80"
    restart: always
    environment:
      PGADMIN_DEFAULT_EMAIL: mail@example.com
      PGADMIN_DEFAULT_PASSWORD: ${PGADMIN_PASSWORD}
EOF
```

### 12.6 drone

#### 12.6.1 server 安装

```shell
DRONE_RPC_SECRET=`openssl rand -hex 16`
DRONE_SERVER_HOST=www.yuchou87.com
DRONE_SERVER_PROTO=https
DRONE_TLS_AUTOCERT=true

docker run \
  --volume=/var/lib/drone:/data \
  --env=DRONE_GITLAB_SERVER=https://gitlab.com \
  --env=DRONE_GITLAB_CLIENT_ID={{DRONE_GITLAB_CLIENT_ID}} \
  --env=DRONE_GITLAB_CLIENT_SECRET={{DRONE_GITLAB_CLIENT_SECRET}} \
  --env=DRONE_RPC_SECRET=${DRONE_RPC_SECRET} \
  --env=DRONE_SERVER_HOST=${DRONE_SERVER_HOST} \
  --env=DRONE_SERVER_PROTO=${DRONE_SERVER_PROTO} \
  --env=DRONE_TLS_AUTOCERT=${DRONE_TLS_AUTOCERT} \
  --publish=80:80 \
  --publish=443:443 \
  --restart=always \
  --detach=true \
  --name=drone \
  drone/drone:1

docker logs drone
```

#### 12.6.2 runner

```shell
docker pull drone/drone-runner-docker:1

docker run -d \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -e DRONE_RPC_PROTO=${DRONE_SERVER_PROTO} \
  -e DRONE_RPC_HOST=${DRONE_SERVER_HOST} \
  -e DRONE_RPC_SECRET=${DRONE_RPC_SECRET} \
  -e DRONE_RUNNER_CAPACITY=2 \
  -e DRONE_RUNNER_NAME=${HOSTNAME} \
  -p 3000:3000 \
  --restart always \
  --name runner \
  drone/drone-runner-docker:1

# 校验
docker logs runner
```

#### 12.6.3 pipeline

> 注意：这里的 runner 类型需要和 pipeline 的类型要一致，如 docker

```shell
tee -a .drone.yml << EOF
kind: pipeline
type: docker
name: default

steps:
- name: greeting
  image: alpine
  commands:
  - echo hello
  - echo world
EOF
```

### 12.7 sitespeed

#### 12.7.1 命令使用

```shell
# output: json
docker run --rm -v "$(pwd)":/sitespeed.io sitespeedio/sitespeed.io https://www.sitespeed.io/ --plugins.add analysisstorer

# output: html
docker run --rm -v "$(pwd)":/sitespeed.io sitespeedio/sitespeed.io https://www.sitespeed.io/

# use mobile
docker run --rm -v "$(pwd)":/sitespeed.io sitespeedio/sitespeed.io https://www.baidu.com/ --plugins.add analysisstorer --mobile

# use request header
docker run --rm -v "$(pwd)":/sitespeed.io sitespeedio/sitespeed.io https://www.baidu.com/ --plugins.add analysisstorer -r key:value
```

#### 12.7.1 docker-compose

> [github](https://github.com/sitespeedio/sitespeed.io/blob/master/docker/docker-compose.yml)

```yaml
version: '3'
services:
  grafana:
    image: grafana/grafana:7.0.1
    depends_on:
      - graphite
    links:
      - graphite
    ports:
      - '3000:3000'
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=hdeAga76VG6ga7plZ1
      - GF_SECURITY_ADMIN_USER=sitespeedio
      - GF_AUTH_ANONYMOUS_ENABLED=true
      - GF_USERS_ALLOW_SIGN_UP=false
      - GF_USERS_ALLOW_ORG_CREATE=false
    volumes:
      - grafana:/var/lib/grafana
    restart: always
  graphite:
    image: sitespeedio/graphite:1.1.5-12
    ports:
      - '2003:2003'
      - '8080:80'
    restart: always
    volumes:
      # In production you should configure/map these to your container
      # Make sure whisper and graphite.db/grafana.db lives outside your containerr
      # https://www.sitespeed.io/documentation/sitespeed.io/graphite/#graphite-for-production-important
      - whisper:/opt/graphite/storage/whisper
      # Download an empty graphite.db from https://github.com/sitespeedio/sitespeed.io/tree/master/docker/graphite
      # - /absolute/path/to/graphite/graphite.db:/opt/graphite/storage/graphite.db
      #
      # And put the configuration files on your server, configure them as you need
      # Download from https://github.com/sitespeedio/docker-graphite-statsd/tree/master/conf/graphite
      # - /absolute/path/to/graphite/conf/storage-schemas.conf:/opt/graphite/conf/storage-schemas.conf
      # - /absolute/path/to/graphite/conf/storage-aggregation.conf:/opt/graphite/conf/storage-aggregation.conf
      # - /absolute/path/to/graphite/conf/carbon.conf:/opt/graphite/conf/carbon.conf
  grafana-setup:
    image: sitespeedio/grafana-bootstrap:13.1.0
    links:
      - grafana
    environment:
      - GF_PASSWORD=hdeAga76VG6ga7plZ1
      - GF_USER=sitespeedio
volumes:
  grafana:
  whisper:
```
