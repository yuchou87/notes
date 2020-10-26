# K8s+istio 使用过程

## 1. k8s 快速入门

### 1.1 使用 kubespray 安装 k8s

```bash
git clone git@github.com:kubernetes-sigs/kubespray.git
cd kubespray/
pip3 install -r requirements.txt
cp -r inventory/sample inventory/mycluster

declare -a IPS=(172.31.21.18 172.31.23.164 172.31.27.195)

CONFIG_FILE=inventory/mycluster/hosts.yml python3 contrib/inventory_builder/inventory.py ${IPS[@]}

/usr/local/bin/ansible-playbook -i inventory/mycluster/hosts.yml cluster.yml -b -v \
  --private-key=~/.ssh/id_rsa

pip3 install netaddr
```

### 1.2 使用 helm

```bash
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh
```

### 1.3 使用 kong 替换默认的 ingress

> [kubernetes-ingress-controller](https://github.com/Kong/kubernetes-ingress-controller)
>
> [etting-started](https://github.com/Kong/kubernetes-ingress-controller/blob/main/docs/guides/getting-started.md)
>
> [getting-started-istio](https://github.com/Kong/kubernetes-ingress-controller/blob/main/docs/guides/getting-started-istio.md)

#### 1.3.1 安装

```bash
helm repo add stable https://charts.helm.sh/stable
helm repo add kong https://charts.konghq.com
helm repo update
helm install kong/kong --generate-name --set ingressController.installCRDs=false

kubectl edit services kong-1603420353-kong-proxy

HOST=$(kubectl get svc --namespace default kong-1603420353-kong-proxy -o jsonpath='{.spec.clusterIP}')
PORT=$(kubectl get svc --namespace default kong-1603420353-kong-proxy -o jsonpath='{.spec.ports[0].port}')
export PROXY_IP=${HOST}:${PORT}
curl $PROXY_IP
```

#### 1.3.2 基础使用

```bash
kubectl apply -f https://bit.ly/echo-service

echo "
apiVersion: extensions/v1beta1
kind: Ingress
metadata:
  name: demo
  annotations:
    kubernetes.io/ingress.class: kong
spec:
  rules:
  - http:
      paths:
      - path: /foo
        backend:
          serviceName: echo
          servicePort: 80
" | kubectl apply -f -

curl -i $PROXY_IP/foo
```

#### 1.3.3 使用 kong 插件

```bash
# 创建kong插件配置
echo "
apiVersion: configuration.konghq.com/v1
kind: KongPlugin
metadata:
  name: request-id
config:
  header_name: my-request-id
plugin: correlation-id
" | kubectl apply -f -

# 创建使用request-id插件的ingress
echo "
apiVersion: extensions/v1beta1
kind: Ingress
metadata:
  name: demo-example-com
  annotations:
    konghq.com/plugins: request-id
    kubernetes.io/ingress.class: kong
spec:
  rules:
  - host: example.com
    http:
      paths:
      - path: /bar
        backend:
          serviceName: echo
          servicePort: 80
" | kubectl apply -f -

# 测试
curl -i -H "Host: example.com" $PROXY_IP/bar/sample
```

#### 1.3.4 服务使用 kong 插件

```bash

# 创建kong插件配置
echo "
apiVersion: configuration.konghq.com/v1
kind: KongPlugin
metadata:
  name: rl-by-ip
config:
  minute: 5
  limit_by: ip
  policy: local
plugin: rate-limiting
" | kubectl apply -f -

# 应用插件到服务
kubectl patch svc echo \
  -p '{"metadata":{"annotations":{"konghq.com/plugins": "rl-by-ip\n"}}}'

# 测试
curl -i $PROXY_IP/foo
curl -I -H "Host: example.com" $PROXY_IP/bar/sample
```

## 2. istio 快速入门

### 2.1 安装

```bash
curl -L https://istio.io/downloadIstio | env ISTIO_VERSION=1.6.10 sh -
cd istio-1.6.10
export PATH=$PWD/bin:$PATH

# 安装
istioctl manifest apply --set profile=demo
kubectl get pods -n istio-system
# 卸载
istioctl manifest generate --set profile=demo | kubectl delete -f -
```

### 2.2 部署示例

#### 2.2.1 部署应用

> [参考示例](https://istio.io/v1.6/zh/docs/examples/bookinfo/)

```bash
kubectl label namespace default istio-injection=enabled
kubectl apply -f samples/bookinfo/platform/kube/bookinfo.yaml

kubectl get services
kubectl get pods

kubectl exec -it $(kubectl get pod -l app=ratings -o jsonpath='{.items[0].metadata.name}') -c ratings -- curl productpage:9080/productpage | grep -o "<title>.*</title>"
```

#### 2.2.2 创建网关及测试

```bash
kubectl apply -f samples/bookinfo/networking/bookinfo-gateway.yaml

kubectl get gateway

# 获取ingress地址和端口（cluster）
export INGRESS_HOST=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.clusterIP}')
export INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="http2")].port}')
export SECURE_INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=="https")].port}')
export GATEWAY_URL=$INGRESS_HOST:$INGRESS_PORT

curl -s http://${GATEWAY_URL}/productpage | grep -o "<title>.*</title>"
```

#### 2.2.3 配置目标路由

```bash
kubectl apply -f samples/bookinfo/networking/destination-rule-all.yaml
kubectl get destinationrules -o yaml

```

#### 2.2.4 应用清理

```bash
samples/bookinfo/platform/kube/cleanup.sh

kubectl get virtualservices   #-- there should be no virtual services
kubectl get destinationrules  #-- there should be no destination rules
kubectl get gateway           #-- there should be no gateway
kubectl get pods              #-- the Bookinfo pods should be deleted
```

### 2.3 日志

#### 2.3.1 收集日志

```bash

watch -n 1 curl -o /dev/null -s -w %{http_code} $GATEWAY_URL/productpage
```

#### 2.3.2 收集 Envoy 日志

> [参考资料](https://istio.io/v1.6/zh/docs/tasks/observability/logs/access-log/)
>
> [日志格式](https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/access_log/usage#format-rules)

```bash
# 部署测试实例
kubectl apply -f samples/sleep/sleep.yaml
export SOURCE_POD=$(kubectl get pod -l app=sleep -o jsonpath={.items..metadata.name})
kubectl apply -f samples/httpbin/httpbin.yaml

# 开启 Envoy 访问日志
istioctl manifest apply --set values.global.proxy.accessLogFile="/dev/stdout"

# 访问测试
kubectl exec -it $(kubectl get pod -l app=sleep -o jsonpath='{.items[0].metadata.name}') -c sleep -- curl -v httpbin:8000/status/418

kubectl logs -l app=sleep -c istio-proxy
kubectl logs -l app=httpbin -c istio-proxy

# 清理应用
kubectl delete -f samples/sleep/sleep.yaml
kubectl delete -f samples/httpbin/httpbin.yaml

# 关闭 Envoy 的访问日志
istioctl manifest apply
```
