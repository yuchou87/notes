# MeiliSearch 学习笔记

## 安装

```bash

```

## 快速入门

### 索引

#### 获取索引列表

```bash
curl \
  -X GET 'http://localhost:7700/indexes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 获取单个索引

```bash
curl \
  -X GET 'http://localhost:7700/indexes/movies' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 创建索引

```bash
curl \
  -X POST 'http://localhost:7700/indexes' \
  -H 'Content-Type: application/json' \
  --data-binary '{
    "uid": "movies",
    "primaryKey": "id"
  }'
```

#### 更新索引

```bash
curl \
  -X PATCH 'http://localhost:7700/indexes/movies' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{ "primaryKey": "id" }'
```

#### 删除索引

```bash
curl \
  -X DELETE 'http://localhost:7700/indexes/movies' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

### 文档

#### 创建文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/movies/documents?primaryKey=id' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary @movies.json
```

#### 列出文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/movies/documents/fetch' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{
    "offset": 0,
    "limit": 100
  }'
```

#### 查看单个文档

```bash
curl \
  -X GET 'http://localhost:7700/indexes/movies/documents/2' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 删除文档

```bash
curl \
  -X DELETE 'http://localhost:7700/indexes/movies/documents' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 删除单个文档

```bash
curl \
  -X DELETE 'http://localhost:7700/indexes/movies/documents/2' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 删除过滤的文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/movies/documents/delete' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{
    "filter": "genres = action OR genres = adventure"
  }'

```

#### 批量删除文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/movies/documents/delete-batch' \
  -H 'Content-Type: application/json' \
  --data-binary '[
    23488,
    153738,
    437035,
    363869
  ]'
```

### 搜索

#### 搜索文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/movies/search' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{ "q": "botman" }'
```

### 任务

#### 查看任务状态

```bash
curl \
  -X GET 'http://localhost:7700/tasks/0' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

## 使用案例

### 创建文档并配置 filterable-attributes

#### 创建 words 文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/words/documents?primaryKey=id' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary @all-words.json
```

#### 查看任务状态

```bash
curl \
  -X GET 'http://localhost:7700/tasks/0' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

#### 设置 filterable-attributes

```bash
curl \
  -X PUT 'http://localhost:7700/indexes/words/settings/filterable-attributes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '[
    "word",
    "metadata.frequency",
    "metadata.tags",
    "metadata.domains",
    "metadata.categories"
  ]'
```

#### 查看 filterable-attributes

```bash
curl \
  -X GET 'http://localhost:7700/indexes/words/settings/filterable-attributes' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

### 查询文档

#### 获取 words 文档所有记录

```bash
# 获取 words 文档列表
curl \
  -X POST 'http://localhost:7700/indexes/words/documents/fetch' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{
    "offset": 0,
    "limit": 100
  }'
```

#### 获取指定 filter 的 words 文档

```bash
# 获取 cet-4 词汇列表
curl \
  -X POST 'http://localhost:7700/indexes/words/documents/fetch' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{
    "offset": 0,
    "limit": 100,
    "fields":[
      "id",
      "word",
      "phonetics",
      "defs"
    ],
    "filter": "metadata.categories = 'cet-4'"
  }'
```

### 查看 word 详情(id)

```bash
curl \
  -X GET 'http://localhost:7700/indexes/words/documents/a' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```

### 搜索 words 文档

```bash
curl \
  -X POST 'http://localhost:7700/indexes/words/search' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey' \
  --data-binary '{
    "q": "aa",
    "showRankingScore": true
  }'
```

### 删除文档

```bash
curl \
  -X DELETE 'http://localhost:7700/indexes/words/documents' \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer aSampleMasterKey'
```
