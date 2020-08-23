# React企业开发

## 1. 快速入门

### 1.1 安装

```shell
yarn create umi
? Select the boilerplate type ant-design-pro
? 🧙 Be the first to experience the new umi@3 ? Pro V4
? 🤓 Which language do you want to use? TypeScript
? 🚀 Do you need all the blocks or a simple scaffold? simple
? 🦄 Time to use better, faster and latest antd@4! antd@4

yarn 
yarn start
```

### 1.2 配置修改

> 修改`\node_modules\@umijs\route-utils\es\transformRoute\transformRoute.js` 261行

```javascript
    var localeName = locale !== false && menuLocale !== false && formatMessage && !!locale ? formatMessage({
      id: locale,
      defaultMessage: name
    }) : name;
```

