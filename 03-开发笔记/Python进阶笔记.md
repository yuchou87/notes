# Python进阶笔记

## Python中一切皆对象

### Python中一切皆对象

> 函数和类都是对象
>
> 一等公民： 1. 赋值给一个变量 2. 可以添加到集合对象中 3. 可以作为参数传递给函数 4. 可以当作函数的返回值
>
> 函数没有return，默认返回None

#### 赋值给一个变量

```python
class Person:
    pass


def run():
    print('run')


v1 = run    # 赋值
v1()

```

#### 可以添加到集合对象中

```python
lst = []
lst.append(run)     # 添加到集合
lst.append(Person)

for item in lst:
    print(item)
```

#### 可以作为参数传递给函数

```python
def func_arg(func):
    return func()


func_arg(run)
```

#### 可以当作函数的返回值

```python
def return_func():
    return run

v2 = return_func()
v2()
```

### Type、Object和class之间的关系

```python
# type -> int -> 1
# type -> class -> obj
# Object是最顶层基类，type是一个类，同时也是一个对象 type.__bases__
```

### Python中的内置类型

> 对象的三个特征：身份(id)、类型(type)、值

#### None(全局只有一个)

```python
>>> a=None
>>> b=None
>>> type(a)
<class 'NoneType'>
>>> type(b)
<class 'NoneType'>
```

## 魔法函数

### 什么是魔法函数

>双下划线开头，双下滑线结尾称为魔法函数

```python
class Company(object):

    def __init__(self, employee_list):
        self.employee = employee_list

    def __getitem__(self, item):
        return self.employee[item]

company = Company(['tom', 'bob', 'jack'])
emploee = company.employee
for em in emploee:  # 使用__init__
    print(em)

for em in company:  # 使用__getitem__方法，可直接使用对象遍历和切片
    print(em)
```

### Python数据模型对python的影响



### Python魔法函数一览

> `__str__` 用于print调用；`__repr__` 用于直接调用对象本身或repr调用对象

```python
class Company(object):

    def __init__(self, employee_list):
        self.employee = employee_list

    def __str__(self):		# 用于print调用
        return ','.join(self.employee)

    def __repr__(self):
        return f'{self.__class__.__name__} {self.employee}'
    
company = Company(['tom', 'bob', 'jack'])
print(company)
company
repr(company)
```

### len函数的特殊性

> 内置类型使用cpython实现，效率会很高

## 深入类和对象

### 鸭子类型和多态

> 当看到一只鸟走起来像鸭子、游泳起来像鸭子、叫起来像鸭子，那么这只鸟就可以叫着鸭子
>
> 所有的类，都会实现一个共同的方法，可以认为是鸭子类型

```python
class Cat(object):

    def say(self):
        print('i am a cat')


class Dog(object):

    def say(self):
        print('i am a dog')


class Duck(object):

    def say(self):
        print('i am a duck')


animals = [Cat, Dog, Duck]
for animal in animals:
    animal().say()
```

### 抽象基类(abc模块)

```python
class Company(object):

    def __init__(self, employee_list):
        self.employee = employee_list

    def __len__(self):
        return len(self.employee)


company = Company(['tom', 'bob', 'jack'])
if hasattr(company, '__len__'):
    print(len(company))

# 在某些情况下，希望判定某个对象的类型
from collections.abc import Sized
isinstance(company, Sized)

# 强制某个子类必须实现某些方法，需要设计一个抽象基类，指定子类必须实现某些方法
import abc


class CacheBase(metaclass=abc.ABCMeta):

    @abc.abstractmethod
    def get(self):
        pass

    @abc.abstractmethod
    def set(self):
        pass


class RedisCache(CacheBase):

    def get(self):	# 必须实现该方法
        pass

    def set(self):
        pass


r = RedisCache
print(r())
```

### isinstance和type的区别

```python
class A:
    pass


class B(A):
    pass


b = B()
print(isinstance(b, B))
print(isinstance(b, A))

print(type(b) is B)     # is对比对象id是否相同， ==对比的是值是否相同
```

### 类变量和实列变量

```python
class A:
    aa = 1  # 类变量，所有实例共享

    def __init__(self, x, y):
        self.x = x  # 实列变量，针对具体实例的
        self.y = y


a = A(2, 3)
print(a.x, a.y, a.aa)
print(A.aa)
A.aa = 11
a.aa = 100
print(a.x, a.y, a.aa)
print(A.aa)
```

### 类和实例属性的查找顺序-MRO查找

```python
class A:
    name = 'A'  # 类变量

    # def __init__(self):
    #     self.name = 'obj'

a = A()
print(a.name)   # 如果实例对象存在name，则找self.name打印出来，否则找A.name打印出来

class D:
    pass


class C(D):
    pass


class B(D):
    pass


class A(B, C):
    pass


print(A.__mro__)
# (<class '__main__.A'>, <class '__main__.B'>, <class '__main__.C'>, <class '__main__.D'>, <class 'object'>)	# 使用c3算法查找
```

### 类方法、静态方法和实例方法

```python
class Date:

    def __init__(self, year, month, day):
        self.year = year
        self.month = month
        self.day = day

    def __str__(self):
        return f'{self.year}/{self.month}/{self.day}'

    def tomorrow(self):     # 实例方法
        self.day += 1

    @staticmethod
    def parse_from_string(string):
        year, month, day = tuple(string.split('-'))
        return Date(int(year), int(month), int(day))
    
    @staticmethod
    def valid_str(string):
        year, month, day = tuple(string.split('-'))
        if int(year) > 0 and (int(month) > 0 and int(month) <= 12) and (int(day) > 0 and int(day) <=31):
            return True
        else:
            return False

    @classmethod
    def from_string(cls, string):
        year, month, day = tuple(string.split('-'))
        return cls(int(year), int(month), int(day))


new_day = Date(2018, 9, 15)
# 实例方法
new_day.tomorrow()
print(new_day)

# 静态方法
print(new_day.parse_from_string('2018-9-16'))
# 类方法
print(Date.from_string('2018-9-16'))
```

### 数据封装和私有属性

### python对象的自省机制

```python


class Person:
    name = 'user'


class Student(Person):

    def __init__(self, school_name):
        self.school_name = school_name


user = Student('SZ')
print(user.__dict__)    # 通过__dict__查询属性
user.__dict__['school_addr'] = '深圳'     # 支持添加
print(user.school_addr)
print(Person.__dict__)  # 父类的__dict属性
print(user.name)        #

a = [1, 2]
print(dir(a))
```

### super真的是调用父类吗？

> super调用的是mor算法的下一个类

```python
class A:

    def __init__(self, x):
        self.x = x


class B(A):

    def __init__(self, x, y):
        super().__init__(x)
        self.y = y


b = B(x=10, y=20)
print(b.__dict__)
```

### mixin继承案例-django rest framework

### python中的with语句

> `__enter__` 和 `__exit__`

### contextlib简化上下文管理器

```python
import contextlib


@contextlib.contextmanager
def file_open(filename):
    print('file open')
    yield {}
    print('file end')


with file_open('text.txt') as f:
    print('file processing')

# file open
# file processing
# file end
```

## 自定义序列类

### python中的序列分类

> 1. 容器序列： list、tuple、deque	可以保持任意对象
> 2. 扁平序列： str、bytes、bytearray、 array.array
> 3. 可变序列： list、deque、bytearray、array
> 4. 不可变： str、tuple、bytes

### python中序列类型的abc继承关系

### list中的+、+=、extend方法区别

```python
# 直接加，只能是匹配的序列类型
a = [1, 2]
b = list(range(3, 5))
c = a + b
print(c)

# 就地加，支持任意的序列类型
# a += b
a += (3, 4)
print(a)

# extend 带for操作
a.extend(range(3))
print(a)

# append，不带for操作
a.append((1, 2))
print(a)

# [1, 2, 3, 4]
# [1, 2, 3, 4]
# [1, 2, 3, 4, 0, 1, 2]
# [1, 2, 3, 4, 0, 1, 2, (1, 2)]
```

### 实现可切片的对象

```python
# 模式[start:end:step]
lst = list(range(10))

print(lst[::])      # 返回包含原列表中所有元素的新列表，同lst[:]
print(lst[::-1])    # 返回包含原列表中所有元素的新列表(倒叙)
print(lst[::2])     # 隔一个取一个，获取偶数位置的元素
print(lst[1::2])    # 隔一个取一个，获取基数位置的元素
print(lst[3:6])     # 指定切片的开始和结束位置
print(lst[0:100])   # 切片结束位置大于列表长度时，从列表尾部截断
print(lst[100:])    # 切片开始位置大于列表长度时，返回空列表

lst[len(lst):] = [9]    # 在列表尾部增加元素
lst[:0] = [1, 2]        # 在列表头部插入元素
lst[3:3] = [4]          # 在列表中间位置插入元素
lst[:3] = [1, 2]        # 替换列表元素，等号两边的列表长度相等
lst[3:] = [4, 5, 6]     # 等号两边的列表长度也可以不相等
lst[::2] = ['a', 'b', 'c']  # 隔一个修改一个
lst[::2] = [1, 2]           # 左侧切片不连续，等号两边列表长度必须相等
lst[:3] = []            # 删除列表中前3个元素

del lst[:3]             # 切片元素连续删除
del lst[::2]            # 切片元素不连续，隔一个删除一个

# 切片函数 slice(stop) | slice(start, stop[, step])
s = slice(0, 5, 2)
print(lst[s])
```

### bisect维护已排列序列

```python
import bisect

# 二分查找，用例出来已排序的序列，用来维持已排序的序列，升序
lst = []
bisect.insort(lst, 3)
bisect.insort(lst, 1)
bisect.insort(lst, 2)
bisect.insort(lst, 5)
print(lst)
```

### 什么时候我们不该使用列表

> array和list的一个重要区别时，array只能存放指定的类型数据

```python
import array

arr = array.array('i')
arr.append(1)
arr.append(2)
print(arr)
```

### 列表推导式、生成器表达式、字典推导式

```python
# 列表推导式
>>> [i for i in range(21) if i % 2 == 1]
[1, 3, 5, 7, 9, 11, 13, 15, 17, 19]

# 生成器表达式
>>> (i for i in range(21) if i % 2 == 1)
<generator object <genexpr> at 0x000001C49A1091A8>
>>> list(i for i in range(21) if i % 2 == 1)
[1, 3, 5, 7, 9, 11, 13, 15, 17, 19]

# 集合推导式
>>> {i for i in range(21) if i % 2 == 1}
{1, 3, 5, 7, 9, 11, 13, 15, 17, 19}

# 字典推导式
>>> d = {'a': 1, 'b':2}
>>> {v: k for k, v in d.items()}
{1: 'a', 2: 'b'}
```

## 深入python的set和dict

### dict的abc继承关系

```python
from collections.abc import Mapping, MutableMapping


print(isinstance({}, MutableMapping))
```

### dict的常用方法

> 1. clear方法	
> 2. copy方法   返回浅拷贝
> 3. formkeys方法
> 4. setdefault方法
> 5. getdefault方法
> 6. update方法

### dict的子类

```python
# 自定义dict类时，是由UserDict
from collections import UserDict


class Mydict(UserDict):

    def __setitem__(self, key, value):
        super().__setitem__(key, value * 2)


a = Mydict(one=1)
print(a)
# {'one': 2}
```

### set和frozenset

> set集合 frozenset（不可变集合） 无序，不重复

```python
s = set('abcdee')
s.add('c')
print(s)

s1 = frozenset('abcde')  # 不可变的类型，可以作为dict的key
print(s1)

# 向s添加数据
s.add('b')

s2 = set(['a', 'b', 'f'])
s.update(s2)
print(s)

# 集合运算s
```

### dict和set的实现原理



## 对象引用、可变性和垃圾回收

### python中的变量是什么

### ==和is的区别

> ==对比的是值，is对比是同一个对象

### del语句和垃圾回收

> 垃圾回收算法采用引用计数，del操作会对计数减一，计数为0时，则进行垃圾回收

### 一个经典的参数错误

## 元类编程

### property动态属性

### __getarrt__ 、getattribute魔法函数

### 属性描述符和属性查找过程

### new和init的区别

### 自定义元类

### 通过元类实现ORM



## C10K问题



## C10M问题

> 如何利用8核心CPU、64G内存、在10gbps的网络上保持1000万并发连接
>
> a. 采用同步的方式去编写异步的代码
>
> b. 采用单线程去切换任务
>
> ​	1). 线程是由操作系统切换的，单线程切换意味着我们需要程序员自己去调度任务
> 	2). 不在需要锁，并发性高，如何单线程内切换函数，性能远高于线程切换，并发性更高



