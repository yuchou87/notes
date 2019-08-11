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

```shell
# src 包含项目的源代码文件
# pkg 包含编译后生成的包/库文件
# bin 包含编译后生成的可执行文件
$ mkdir src
$ mkdir src/greet
package greet

import "fmt"

func Greet() {
	fmt.Println("Hello greet.")
}

$ mkdir src/hello
$ cat src/hello/hello.go
package hello

import (
	"fmt"
)

func Hello() {
	fmt.Println("Hello hello.")
}

```
