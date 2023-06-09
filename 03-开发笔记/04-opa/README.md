# Opa学习笔记

## 安装

```bash
docker run -it -d -p 8181:8181 openpolicyagent/opa run --server --addr :8181
```

## Opa 简介

- Query Input (JSON), 使用者所在的群组(user),使用者要执行的动作(action), 使用者要对什么资源做事情(object); 示例:[input.json](./rbac/input.json)

- Data (JSON), 用户数据给Opa; 示例:[data.json](./rbac/data.json)

- Policy (Rego), Opa策略;示例:[rbac.authz.rego](./rbac/rbac.authz.rego)

## Rest API使用

### 快速上手

```bash
# 上传data数据
curl -X PUT http://10.0.0.10:8181/v1/data/rbac/authz/acl \
  --data-binary @./rbac/data.json

# 上传rego策略
curl -X PUT http://10.0.0.10:8181/v1/policies/rbac.authz \
  --data-binary @./rbac/rbac.authz.rego

# 检查input
curl -X POST http://10.0.0.10:8181/v1/data/rbac/authz/allow \
  --data-binary @./rbac/input.json
```

### data api

#### 查看data

```bash
# 查看所有data
curl -X GET http://10.0.0.10:8181/v1/data

# 查看单个data
curl -X GET http://10.0.0.10:8181/v1/data/rbac/authz/acl
```

#### 上传data

```bash
curl -X PUT http://10.0.0.10:8181/v1/data/rbac/authz/acl \
  --data-binary @./rbac/data.json
```

#### 检查input

```bash
curl -X POST http://10.0.0.10:8181/v1/data/rbac/authz/allow \
  --data-binary @./rbac/input.json
```

#### 删除data

```bash
curl -X DELETE http://10.0.0.10:8181/v1/data/rbac/authz/acl
```

### policy api

#### 查看策略

```bash
curl -X GET http://10.0.0.10:8181/v1/policies

curl -X GET http://10.0.0.10:8181/v1/policies/rbac.authz
```

#### 上传策略

```bash
curl -X PUT http://10.0.0.10:8181/v1/policies/rbac.authz \
  --data-binary @./rbac/rbac.authz.rego
```

#### 删除策略

```bash
curl -X DELETE http://10.0.0.10:8181/v1/policies/rbac.authz
```
