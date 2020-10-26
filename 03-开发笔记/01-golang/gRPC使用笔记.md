# gRPC 使用笔记

## 1. 快速入门

### 1.1 安装

```bash
go get google.golang.org/protobuf/cmd/protoc-gen-go \
         google.golang.org/grpc/cmd/protoc-gen-go-grpc

export PATH="$(go env GOPATH)/bin:$PATH"
```

### 1.2 编写 proto

```proto
syntax = "proto3";

option go_package = "gitlab.com/yuchou/golang-demo/grpc-demo/proto/hello";
option java_multiple_files = true;
option java_package = "io.grpc.yuchou.hello";
option java_outer_classname = "HelloProto";

package hello;

service Greeter {
    rpc SayHello (HelloRequest) returns (HelloResponse){};
}

message HelloRequest {
    string name = 1;
}

message HelloResponse {
    string message = 1;
}
```

### 1.3 编译 proto

```bash
protoc --go_out=. --go_opt=paths=source_relative \
--go-grpc_out=. --go-grpc_opt=paths=source_relative \
grpc-demo/proto/hello.proto
```
