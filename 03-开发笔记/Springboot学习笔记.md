# Springboot相关

## 1. 知识点

### @Component 组件/类/bean 类的实例化 new

> 没有明确指向或意义的，使用@Component注解

### @Autowired被动注入方式

> 1. bytype(默认) 
>    - 找不到任何一个bean，保持
>    - 一个直接注入
>    - 找到多个并不一定会报错，按照字段名字推断选择哪个bean
> 2.  byname
> 3. 如果存在多个bean，则根据字段名字去推断

```java
// 根据类型
@Autowired
private TService tservice

// 根据字段名
@Autowired
private TService tserviceimpl
```

### @Qualifier主动注入方式

> 1. 通过@Qualifier，主动注入字段
> 2. 同一个interface，有多个实现的情况下，可以使用主动注入方式

```java
@Autowired
@Qualifier("tservice1")
private TService tservice
```

### 面向对象中变化的应对方案

> 1. 制定一个interface，然后用多个类实现同一个interface。类似`策略模式`
> 2. 一个类，属性解决变化。如果通过更改属性或配置，则不需要使用interface。使用interface，适应未来的`防御性编程`

### @Configuration - 编程模式

```java
@Configuration
public class TestConfig {
    @Bean
    public ITest test1() {
        return new test1();  //test1类不需要增加@Component注解
    }
}
```

### 几种注入方式

> 1. 字段注入 / 成员变量注入
> 2. setter注入
> 3. 构造注入

### @ComponentScan

> 默认扫描与main平级、及子目录的`Component`

### 策略模式的变化方案

> 1. byname 切换bean name
> 2. @Qualifier指定bean
> 3. 有选择的只注入一个bean，注释掉某个bean上的@Component注解
> 4. 使用@Primary
> 5. 使用条件注解

### 条件注解

#### 自定义注解

> @Conditional + Condition

#### 内置成品条件注解

> 1. @ConditionalOnProperty
> 2. @ConditionalOnBean

### 自动配置 / 装配

> 1. 原理是什么
> 2. 为什么要有自动装配

