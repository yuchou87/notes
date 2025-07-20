# hertz 使用笔记

## 1. 安装 hertz

```bash
# 安装hertz
go install github.com/cloudwego/hertz/cmd/hz@latest

# 创建项目
hz new -module hertz-demo
cd hertz-demo

# 创建proto代码
hz update -I idl -idl idl/hello/hello.proto

# 生成client代码
```
