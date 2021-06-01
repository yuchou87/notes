# Superset 使用笔记

## 1. 快速入门

### 1.1 安装

```yaml
docker-compose up -d
```

### 1.2 安装 mysql 驱动

> [database-drivers](https://superset.apache.org/docs/databases/installing-database-drivers)

```bash
touch ./docker/requirements-local.txt
echo "mysqlclient" >> ./docker/requirements-local.txt
docker-compose build --force-rm
docker-compose up -d

# 界面上添加 mysql://mysqluser:mysqluserpassword@localhost/example?charset=utf8
```
