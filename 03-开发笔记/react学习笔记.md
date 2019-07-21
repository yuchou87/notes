# React学习笔记

## 创建项目

### 操作命令

```shell
yarn create react-app .
yarn add bootstrap
yarn add 
```

### 目录及命名规范

1. `components `存放所有的展示型组件
2. `containers `存放所有的容器型组件
3. `__test__` 存放所有组件测试文件 
4. 文件使用Pascal Case命名法

## 基础知识

### 展示型组件

1. 关心数据的展示方式
2. 不依赖app中的其他文件
3. 不关心数据是如何加载和变化的
4. 仅通过props接收数据和回调函数

### 容器型组件

1. 关心数据的运作方式
2. 为展示型组件提供数据和操作数据的方法
3. 为展示型组件提供回调函数
4. 通常是有状态的，并且作为数据源存在

### React理念

1. 把UI划分出组件层次
2. 创建应用的静态版本

3. 参考资料：https://react.docschina.org/docs/thinking-in-react.html

### State设计原则

1. 最小化State原则
2. DRY - Don‘t Repeat Yourself

### 函数组件/无状态组件

>  一个函数就是一个组件，return一份DOM解构
>
> 特点： 
>
> 1. 没有生命周期，也会被更新并挂载，但是没有生命周期函数 
> 2. 没有this(组件实例）
> 3. 没有内部状态（state） 
> 4. 优点 ：轻量，如果你的组件没有涉及到内部状态，只是用来渲染数据，那么就用函数式组件，性能较好。

```javascript
import React from 'react'
import PropTypes from 'prop-types'
import { LIST_VIEW, CHART_VIEW } from '../utility'

const ViewTab = ({ activeTab, onTabChange }) => (
  <ul className="nav nav-tabs nav-fill my-4">
    <li className="nav-item">
      <a
        className={generateLinkClass(activeTab, LIST_VIEW)}
        href="#"
        onClick={(event) => { event.preventDefault(); onTabChange(LIST_VIEW) }}
      >
        列表模式
      </a>
    </li>
    <li className="nav-item">
      <a
        className={generateLinkClass(activeTab, CHART_VIEW)}
        href="#"
        onClick={(event) => { event.preventDefault(); onTabChange(CHART_VIEW) }}
      >
        图表模式
      </a>
    </li>
  </ul>
)

ViewTab.propTypes = {
  activeTab: PropTypes.string.isRequired,
  onTabChange: PropTypes.func.isRequired,
}
export default ViewTab
```

### 类组件/有状态组件



```javascript

```

### Class组件

## 代码笔记

### 使用PropTypes检查属性类型

1. 类型检查可以帮助我们更好的发现Bug
2. react内置了PropTypes来完成这个任务
3. Props默认的值：defaultProps

```javascript
import React from "react";
import PropType from "prop-types";

PriceList.propTypes = {
  items: PropType.array.isRequired,
  onModifyItem: PropType.func.isRequired,
  onDeleteItem: PropType.func.isRequired
}; 

PriceList.defaultProps = {
    onModifyItem: () => {}
}
```

