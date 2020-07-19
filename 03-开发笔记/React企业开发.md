# React企业开发

## 1. 快速入门

### 1.1 安装

```shell
yarn create umi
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

