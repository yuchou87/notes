# Java 学习笔记

## 1. 基础使用

## 2. 高级使用

```java
class DemoTest {

    @Test
    public void myDemoTest() {
        List<Integer> list = Arrays.asList(1, 2, 3, 4, 5, 6, 7, 8, 9, 10);

        // 循环输出
        list.forEach(System.out::println);

        // filter示例
        String f = list.stream().filter(e -> 0 == e % 2)
                .reduce(0, Integer::sum)
                .toString();
        System.out.println(f);

        // reduce示例
        String s = list.stream().reduce(0, Integer::sum).toString();
        System.out.println(s);
    }
}
```
