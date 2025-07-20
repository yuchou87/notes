# turbo学习笔记

## 快速入门

```bash
# turbo安装
npm install turbo --global

# nextjs项目创建
npx create-turbo@latest

# 查看repo列表
turbo ls

# 生成repo
turbo gen workspace --name @repo/shared --type package

# 生成app
turbo gen workspace --name dashboard --type app

# 构建指定app
turbo build --filter=docs

# 构建指定app(不执行)
turbo build --filter=docs --dry

# 运行开发模式
turbo dev
```

## bun

```bash
# 安装依赖
bun add -d codemirror

# 移除依赖
bun remove codemirror

bun install @codemirror/theme-one-dark @codemirror/view @codemirror/autocomplete @codemirror/lint @codemirror/commands @codemirror/comment @codemirror/history @codemirror/lang-javascript @codemirror/lang-json @codemirror/search @codemirror/legacy-modes @codemirror/state
```
