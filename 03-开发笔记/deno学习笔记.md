# deno 学习笔记

## 1. 安装

```shell
curl -fsSL https://deno.land/x/install/install.sh | sh
```

## 2. 示例

```typescript
import { serve } from 'https://deno.land/std@0.50.0/http/server.ts'
const s = serve({ port: 8000 })
console.log('http://localhost:8000/')
for await (const req of s) {
  req.respond({ body: 'Hello World\n' })
}

deno run https://deno.land/std/examples/welcome.ts
deno run --allow-net demo.ts
```
