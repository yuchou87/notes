
## 安装
```shell
$ minikube config set memory 8192           # 配置minikube内存大小
$ minikube config set disk-size 40g         # 配置minikube硬盘大小
$ minikube config view                      # 显示config配置
$ minikube config set WantReportErrorPrompt false       # 关闭错误报告提示

$ minikube start --registry-mirror=https://registry.docker-cn.com   # 启动集群，默认使用virtualbox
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

$ minikube status       # 查看集群状态
minikube: Running
cluster: Running
kubectl: Correctly Configured: pointing to minikube-vm at 192.168.99.100

$ minikube stop         # 停止集群

$ minikube delete       # 删除集群

$ minikube ip           # 获取IP地址
192.168.99.100

$ minikube dashboard    # 打开webUI控制台
```

## 部署示例
```shell
$ cat << "EOF" >> server.js         # 创建服务源文件
var http = require('http');

var handleRequest = function(request, response) {
 console.log('Received request for URL: ' + request.url);
 response.writeHead(200);
 response.end('Hello World!');
};
var www = http.createServer(handleRequest);
www.listen(8080);
EOF

$ cat << "EOF" >> Dockerfile        # 创建Dockerfile
FROM node:latest
EXPOSE 8080
COPY server.js .
CMD node server.js
EOF

$ eval $(minikube docker-env)   # 导入docker环境变量

$ docker build -t hello-node:v1 .
$ kubectl run hello-node --image=hello-node:v1 --port=8080
kubectl run --generator=deployment/apps.v1beta1 is DEPRECATED and will be removed in a future version. Use kubectl create instead.
deployment.apps/hello-node created
$ kubectl get pods
NAME                          READY   STATUS    RESTARTS   AGE
hello-node-658d8f6754-h86gc   1/1     Running   0          36s
$ kubectl delete pods,services --all # 删除所有的资源和服务
```
