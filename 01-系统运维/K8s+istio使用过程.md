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

# Centos
/usr/local/bin/ansible-playbook -i inventory/mycluster/hosts.yml cluster.yml -b -v \
  --private-key=~/.ssh/id_rsa

# ubuntu
~/.local/bin/ansible-playbook -i inventory/mycluster/hosts.yml cluster.yml -b -v \
  --private-key=~/.ssh/id_rsa --ask-become-pass

pip3 install netaddr
```

### 1.2 使用 helm

```bash
# 方法1
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh

# 方法2
curl 'https://raw.githubusercontent.com/helm/helm/master/scripts/get-helm-3' | bash
```

### 1.3 使用 kong 替换默认的 ingress

> [kubernetes-ingress-controller](https://github.com/Kong/kubernetes-ingress-controller)
>
> [etting-started](https://github.com/Kong/kubernetes-ingress-controller/blob/main/docs/guides/getting-started.md)
>
> [getting-started-istio](https://github.com/Kong/kubernetes-ingress-controller/blob/main/docs/guides/getting-started-istio.md)
>
> [using-kongplugin-resource](https://docs.konghq.com/kubernetes-ingress-controller/1.2.x/guides/using-kongplugin-resource/)

#### 1.3.1 安装

```bash
helm repo add stable https://charts.helm.sh/stable
helm repo add kong https://charts.konghq.com
helm repo update
helm install kong/kong --generate-name --set ingressController.installCRDs=false

# 避免使用default命名空间，被istio注入proxy
kubectl create namespace kong
helm install kong/kong --generate-name --set ingressController.installCRDs=false -n kong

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

#### 1.3.5 修改 kong 默认配置

> [kong cli](https://docs.konghq.com/2.2.x/cli/)
>
> [custom-nginx-templates](https://docs.konghq.com/2.2.x/configuration/#custom-nginx-templates--embedding-kong)
>
> [nginx http 变量](https://nginx.org/en/docs/http/ngx_http_core_module.html#variables)
>
> [log_format](http://nginx.org/en/docs/http/ngx_http_log_module.html#log_format)

```bash
kubectl exec -it kong-1603420353-kong-6c4c7694bc-sh9w5 -c proxy bash
cd /kong_prefix

tee -a custom_nginx.template << EOF
pid pids/nginx.pid;
error_log /dev/stderr notice;

# injected nginx_main_* directives
daemon off;
worker_processes 1;
worker_rlimit_nofile 16384;

events {
    # injected nginx_events_* directives
    multi_accept on;
    worker_connections 16384;
}

http {
    log_format json_combined escape=json  '{'
                                          '"time_local":"$time_iso8601",'
                                          '"remote_addr":"$remote_addr",'
                                          '"request":"$request",'
                                          '"status":"$status",'
                                          '"request_time":"$request_time",'
                                          '"connection_requests":"$connection_requests",'
                                          '"http_user_agent":"$http_user_agent"'
                                          '}';

    access_log ${{PROXY_ACCESS_LOG}} json_combined;
    include 'nginx-kong.conf';
}
EOF

# 重启加载配置
kong reload -p /kong_prefix/ --nginx-conf custom_nginx.template

# 启动
kong start -p /kong_prefix/ --nginx-conf custom_nginx.template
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
watch -n 1 curl -o /dev/null -s -w %{http_code} $GATEWAY_URL/productpage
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

#### 2.3.1 部署 EFK

##### 2.3.1.1 创建 logging 命名空间

```bash
echo "
apiVersion: v1
kind: Namespace
metadata:
  name: logging
" | kubectl apply -f -
```

##### 2.3.1.2 部署 Elasticsearch

> [docker](https://www.elastic.co/guide/en/elasticsearch/reference/7.9/docker.html)

```bash
# 部署Service
echo "
apiVersion: v1
kind: Service
metadata:
 name: elasticsearch
 namespace: logging
 labels:
   app: elasticsearch
spec:
 ports:
 - port: 9200
   protocol: TCP
   targetPort: db
 selector:
   app: elasticsearch
" | kubectl apply -f -

# 部署Deployment
echo '
apiVersion: apps/v1
kind: Deployment
metadata:
 name: elasticsearch
 namespace: logging
 labels:
   app: elasticsearch
spec:
 replicas: 1
 selector:
   matchLabels:
     app: elasticsearch
 template:
   metadata:
     labels:
       app: elasticsearch
     annotations:
       sidecar.istio.io/inject: "false"
   spec:
     containers:
     - image: docker.elastic.co/elasticsearch/elasticsearch:7.9.3
       name: elasticsearch
       resources:
         # need more cpu upon initialization, therefore burstable class
         limits:
           cpu: 1000m
         requests:
           cpu: 100m
       env:
         - name: discovery.type
           value: single-node
       ports:
       - containerPort: 9200
         name: db
         protocol: TCP
       - containerPort: 9300
         name: transport
         protocol: TCP
       volumeMounts:
       - name: elasticsearch
         mountPath: /data
     volumes:
     - name: elasticsearch
       emptyDir: {}
' | kubectl apply -f -
```

##### 2.3.1.3 部署 Fluentd

> [fluentd-kubernetes-daemonset](https://github.com/fluent/fluentd-kubernetes-daemonset)

```bash
# 部署 Fluentd Service
echo '
apiVersion: v1
kind: Service
metadata:
 name: fluentd-es
 namespace: logging
 labels:
   app: fluentd-es
spec:
 ports:
 - name: fluentd-tcp
   port: 24224
   protocol: TCP
   targetPort: 24224
 - name: fluentd-udp
   port: 24224
   protocol: UDP
   targetPort: 24224
 selector:
   app: fluentd-es
' | kubectl apply -f -

# 生成 Fluentd ConfigMap
echo '
kind: ConfigMap
apiVersion: v1
data:
 forward.input.conf: |-
   # Takes the messages sent over TCP
   <source>
     @id fluentd-containers.log
     @type tail
     path /var/log/containers/*.log
     pos_file /var/log/es-containers.log.pos
     time_format %Y-%m-%dT%H:%M:%S.%NZ
     tag raw.kubernetes.*
     format json
     read_from_head false
   </source>
   <filter **>
     @id filter_concat
     @type concat
     key message
     multiline_end_regexp /\n$/
     separator ""
   </filter>
   <filter **>
     @type parser
     format json # apache2, nginx, etc...
     key_name log
     reserve_data false
   </filter>
 output.conf: |-
   <match **>
     type elasticsearch
     log_level info
     include_tag_key true
     host elasticsearch
     port 9200
     logstash_format true
     # Set the chunk limits.
     buffer_chunk_limit 2M
     buffer_queue_limit 8
     flush_interval 5s
     # Never wait longer than 5 minutes between retries.
     max_retry_wait 30
     # Disable the limit on the number of retries (retry forever).
     disable_retry_limit
     # Use multiple threads for processing.
     num_threads 2
   </match>
metadata:
 name: fluentd-es-config
 namespace: logging
' | kubectl apply -f -

# 配置RBAC
echo '
apiVersion: v1
kind: ServiceAccount
metadata:
  name: fluentd
  namespace: logging
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: fluentd
  namespace: logging
rules:
- apiGroups:
  - ""
  resources:
  - pods
  - namespaces
  verbs:
  - get
  - list
  - watch
---
kind: ClusterRoleBinding
apiVersion: rbac.authorization.k8s.io/v1
metadata:
  name: fluentd
roleRef:
  kind: ClusterRole
  name: fluentd
  apiGroup: rbac.authorization.k8s.io
subjects:
- kind: ServiceAccount
  name: fluentd
  namespace: logging
' | kubectl apply -f -

# 使用 DaemonSet 方式创建 Fluentd 服务
echo '
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: fluentd-es
  namespace: logging
  labels:
    app: fluentd-es
spec:
  selector:
    matchLabels:
      app: fluentd-es
  template:
    metadata:
      labels:
        app: fluentd-es
      annotations:
       sidecar.istio.io/inject: "false"
    spec:
      serviceAccount: fluentd
      serviceAccountName: fluentd
      tolerations:
      - key: node-role.kubernetes.io/master
        effect: NoSchedule
      containers:
      - name: fluentd-es
        image: fluent/fluentd-kubernetes-daemonset:v1-debian-elasticsearch
        env:
          - name:  FLUENT_ELASTICSEARCH_HOST
            value: "elasticsearch"
          - name:  FLUENT_ELASTICSEARCH_PORT
            value: "9200"
          - name: FLUENT_ELASTICSEARCH_SCHEME
            value: "http"
          - name: FLUENT_ELASTICSEARCH_SSL_VERIFY
            value: "true"
          - name: FLUENT_ELASTICSEARCH_SSL_VERSION
            value: "TLSv1_2"
        resources:
          limits:
            memory: 200Mi
          requests:
            cpu: 100m
            memory: 200Mi
        volumeMounts:
        - name: varlog
          mountPath: /var/log
        - name: varlibdockercontainers
          mountPath: /var/lib/docker/containers
          readOnly: true
        - name: config-volume
          mountPath: /etc/fluent/config.d
      terminationGracePeriodSeconds: 30
      volumes:
      - name: varlog
        hostPath:
          path: /var/log
      - name: varlibdockercontainers
        hostPath:
          path: /var/lib/docker/containers
      - name: config-volume
        configMap:
         name: fluentd-es-config
' | kubectl apply -f -
```

`forward.input.conf：`

id：日志的唯一标识。
type：tail 代表从上次的读取位置不断 tail 读取数据。
path：采集日志的位置，这里采集了该目录下所有的日志，如果只需要采集 Envoy 的日志，可以将 path 修改为 /var/log/containers/\*istio-proxy\*.log
pos_file：检查点记录文件，用于恢复日志收集。
filter：对 Log 内容重新进行处理，以便将日志内容以 key 和 value 的形式发送到 elasticsearch。
concat：这里使用 concat 插件对多行日志进行处理。
reserve_data：发送日志时，仅保留处理后的日志，不保留原日志信息。

`output.conf`

match：\*\* 代表发送所有的日志到 Elasticsearch。
type：插件标识，这里配置成 elasticsearch。
host/port：配置部署的 elasticsearch 服务的地址和端口。
logstash_format：是否以 logstash 格式转发日志数据。
buffer：当日志数据发送到目标方失败的时进行缓存，同时也有助于降低磁盘 IO。

##### 2.3.1.4 部署 Kibana

```bash
# 创建 Kibana Service
echo '
# Kibana Service
apiVersion: v1
kind: Service
metadata:
 name: kibana
 namespace: logging
 labels:
   app: kibana
spec:
 ports:
 - port: 5601
   protocol: TCP
   targetPort: ui
 selector:
   app: kibana
' | kubectl apply -f -

# 部署 Kibana Deployment
echo '
apiVersion: apps/v1
kind: Deployment
metadata:
 name: kibana
 namespace: logging
 labels:
   app: kibana
spec:
 replicas: 1
 selector:
   matchLabels:
     app: kibana
 template:
   metadata:
     labels:
       app: kibana
     annotations:
       sidecar.istio.io/inject: "false"
   spec:
     containers:
     - name: kibana
       image: docker.elastic.co/kibana/kibana:7.9.3
       resources:
         # need more cpu upon initialization, therefore burstable class
         limits:
           cpu: 1000m
         requests:
           cpu: 100m
       env:
         - name: ELASTICSEARCH_URL
           value: http://elasticsearch:9200
       ports:
       - containerPort: 5601
         name: ui
         protocol: TCP
' | kubectl apply -f -

# 暴露端口
kubectl -n logging port-forward $(kubectl -n logging get pod -l app=kibana -o jsonpath='{.items[0].metadata.name}') --address 0.0.0.0 9443:5601
```

#### 2.3.2 收集 Envoy 日志

> [参考资料](https://istio.io/v1.6/zh/docs/tasks/observability/logs/access-log/)
>
> [日志格式](https://www.envoyproxy.io/docs/envoy/latest/configuration/observability/access_log/usage#format-rules)
>
> [EFK](https://www.servicemesher.com/istio-handbook/practice/efk.html)
>
> [istio 1.7](https://istio.io/latest/docs/tasks/observability/logs/access-log/)

```bash
# 部署测试实例
kubectl apply -f samples/sleep/sleep.yaml
export SOURCE_POD=$(kubectl get pod -l app=sleep -o jsonpath={.items..metadata.name})
kubectl apply -f samples/httpbin/httpbin.yaml

# 开启 Envoy 访问日志
istioctl manifest apply --set values.global.proxy.accessLogFile="/dev/stdout" --set values.global.proxy.accessLogEncoding=JSON --set values.global.proxy.accessLogFormat=""

# 开启Envoy 访问日志（1.7）
istioctl install --set meshConfig.accessLogEncoding=JSON --set meshConfig.accessLogFile=/dev/stdout
kubectl describe configmaps -n istio-system istio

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
