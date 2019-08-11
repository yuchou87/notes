# go 项目笔记

## go 包管理使用

### go mod init 使用

```shell
# 项目有使用git，直接使用本命令即可自动生成mod文件
$ go mod init
# 手动生成mod文件
$ go mod init github.com/yuchou87/golang-docker
```

### go get 使用

```shell
# use Git tags
$ go get github.com/yuchou87/golang-docker@v4.0.1
# or Git branch name
$ go get github.com/yuchou87/golang-docker@master
# or Git commit hash
$ go get github.com/yuchou87/golang-docker@08c92af
```

### go mod tidy 使用

```shell
# 添加遗漏和删除不必要的包
$ go mod tidy
```

### go mod download 使用

```shell
# 预下载依赖的包，位置$GOPATH/pkg/mod，或者直接使用go build和go test也可以
$ go mod download
```

### go edit 管理库

```shell
# 使用本地包替换
$ go mod edit -replace github.com/yuchou87/golang-docker=./packages/hello
# 删除包
$ go mod edit -dropreplace github.com/yuchou87/golang-docker
```

### go mod vendor 使用

```shell
# 生成项目vendor
$ go mod vendor
```

## go 项目结构

### 目录说明

```shell
# src 包含项目的源代码文件
# pkg 包含编译后生成的包/库文件
# bin 包含编译后生成的可执行文件
$ git clone git@github.com:yuchou87/golang-docker.git
# 初始化mod
$ go mod init
$ mkdir src
$ mkdir src/greet
$ mkdir src/hello
$ tree
.
├── go.mod
├── README.md
└── src
    ├── greet
    │   └── greet.go
    ├── hello
    │   └── hello.go
    └── main.go

3 directories, 5 files

```

### greet.go

```go
package greet

import "fmt"

func Greet() {
    fmt.Println("Hello greet.")
}
```

### hello.go

```go
package hello

import (
    "fmt"
)

func Hello() {
    fmt.Println("Hello hello.")
}
```

### main.go

```shell
package main

import (
    "github.com/yuchou87/golang-docker/src/greet"
    "github.com/yuchou87/golang-docker/src/hello"
)

func main() {
    greet.Greet()
    hello.Hello()
}
```

## go install 使用

```shell
# 默认安装在$GOBIN目录，echo $GOPATH/bin
$ go install
# 安装过程详情
$ go install -a -v -work
```
