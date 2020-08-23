# istio 使用笔记

## 1. 快速入门

### 1.1 安装 istio

```shell
curl -L https://istio.io/downloadIstio | sh -
export PATH=$PWD/bin:$PATH

istioctl install --set profile=demo

# 检查服务是否正确部署
kubectl get svc -n istio-system

# 检查pod是否正确部署
kubectl get pods -n istio-system

# 启用自动注入
kubectl label namespace default istio-injection=enabled
```

### 1.2 部署 sample 应用

```shell
cd istio-1.7.0
kubectl apply -f samples/bookinfo/platform/kube/bookinfo.yaml

# 检查服务状态
kubectl get services

# 检查pods状态
kubectl get pods

# 测试应用
kubectl exec "$(kubectl get pod -l app=ratings -o jsonpath='{.items[0].metadata.name}')" -c ratings -- curl -s productpage:9080/productpage | grep -o "<title>.*</title>"
```

### 1.3 配置网关

```shell
# 配置istio网关
kubectl apply -f samples/bookinfo/networking/bookinfo-gateway.yaml

# 配置检查
istioctl analyze
```

### 1.4 确定入口 IP 和端口

```shell
# 获取ingress 端口
export INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(@.name=
="http2")].nodePort}')
export SECURE_INGRESS_PORT=$(kubectl -n istio-system get service istio-ingressgateway -o jsonpath='{.spec.ports[?(
@.name=="https")].nodePort}')
echo "$INGRESS_PORT"
31534
echo "$SECURE_INGRESS_PORT"
32354

# 设置ingress ip
export INGRESS_HOST=10.0.0.5

# 设置gateway_url
export GATEWAY_URL=$INGRESS_HOST:$INGRESS_PORT

# 测试url，可以使用浏览器访问
curl http://"$GATEWAY_URL/productpage"
```

### 1.5 使用 dashboard

```shell
# 安装dashboard相关组件
kubectl apply -f samples/addons

while ! kubectl wait --for=condition=available --timeout=600s deployment/kiali -n istio-system; do sleep 1; done

# 检查组件运行状态
kubectl get pods -n istio-system

# 访问kiali
istioctl dashboard kiali
istioctl dashboard kiali --address 10.0.0.5 -p 20001
```

### 1.6 卸载

```shell
kubectl delete -f samples/addons
istioctl manifest generate --set profile=demo | kubectl delete --ignore-not-found=true -f -
kubectl delete namespace istio-system
```

## 2. 高级使用

### 2.1 流量镜像

#### 2.1.1 基础配置

```shell
# httpbin-v1
cat <<EOF | istioctl kube-inject -f - | kubectl create -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: httpbin-v1
spec:
  replicas: 1
  selector:
    matchLabels:
      app: httpbin
      version: v1
  template:
    metadata:
      labels:
        app: httpbin
        version: v1
    spec:
      containers:
      - image: docker.io/kennethreitz/httpbin
        imagePullPolicy: IfNotPresent
        name: httpbin
        command: ["gunicorn", "--access-logfile", "-", "-b", "0.0.0.0:80", "httpbin:app"]
        ports:
        - containerPort: 80
EOF

# httpbin-v2
cat <<EOF | istioctl kube-inject -f - | kubectl create -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: httpbin-v2
spec:
  replicas: 1
  selector:
    matchLabels:
      app: httpbin
      version: v2
  template:
    metadata:
      labels:
        app: httpbin
        version: v2
    spec:
      containers:
      - image: docker.io/kennethreitz/httpbin
        imagePullPolicy: IfNotPresent
        name: httpbin
        command: ["gunicorn", "--access-logfile", "-", "-b", "0.0.0.0:80", "httpbin:app"]
        ports:
        - containerPort: 80
EOF

# 配置httpbin服务
kubectl create -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: httpbin
  labels:
    app: httpbin
spec:
  ports:
  - name: http
    port: 8000
    targetPort: 80
  selector:
    app: httpbin
EOF

# sleep服务用于测试
cat <<EOF | istioctl kube-inject -f - | kubectl create -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: sleep
spec:
  replicas: 1
  selector:
    matchLabels:
      app: sleep
  template:
    metadata:
      labels:
        app: sleep
    spec:
      containers:
      - name: sleep
        image: tutum/curl
        command: ["/bin/sleep","infinity"]
        imagePullPolicy: IfNotPresent
EOF
```

#### 2.1.2 配置默认路由策略

```shell
# 配置默认路由规则到v1服务
kubectl apply -f - <<EOF
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: httpbin
spec:
  hosts:
    - httpbin
  http:
  - route:
    - destination:
        host: httpbin
        subset: v1
      weight: 100
---
apiVersion: networking.istio.io/v1alpha3
kind: DestinationRule
metadata:
  name: httpbin
spec:
  host: httpbin
  subsets:
  - name: v1
    labels:
      version: v1
  - name: v2
    labels:
      version: v2
EOF

# 发送请求到v1服务
export SLEEP_POD=$(kubectl get pod -l app=sleep -o jsonpath={.items..metadata.name})
kubectl exec "${SLEEP_POD}" -c sleep -- curl -s http://httpbin:8000/headers

# httpbin-v1日志
export V1_POD=$(kubectl get pod -l app=httpbin,version=v1 -o jsonpath={.items..metadata.name})
kubectl logs "$V1_POD" -c httpbin

# httpbin-v2日志
export V2_POD=$(kubectl get pod -l app=httpbin,version=v2 -o jsonpath={.items..metadata.name})
kubectl logs "$V2_POD" -c httpbin

```

#### 2.1.3 镜像到 v2

```shell
# 配置镜像路由规则到v2
kubectl apply -f - <<EOF
apiVersion: networking.istio.io/v1alpha3
kind: VirtualService
metadata:
  name: httpbin
spec:
  hosts:
    - httpbin
  http:
  - route:
    - destination:
        host: httpbin
        subset: v1
      weight: 100
    mirror:
      host: httpbin
      subset: v2
    mirror_percent: 100
EOF

# 测试
kubectl exec "${SLEEP_POD}" -c sleep -- curl -s http://httpbin:8000/headers

# v1日志
kubectl logs "$V1_POD" -c httpbin

# v2日志
kubectl logs "$V2_POD" -c httpbin
```

#### 2.1.4 清理

```shell
# 删除路由规则
kubectl delete virtualservice httpbin
kubectl delete destinationrule httpbin

# 删除deploy和service
kubectl delete deploy httpbin-v1 httpbin-v2 sleep
kubectl delete svc httpbin

```
