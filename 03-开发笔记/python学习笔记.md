##Python的魔法函数之 - __len__,__getitem__,__setitem__,__delitem__
```python
# 对象作为len()函数的参数是必须实现该方法
__len__
# 使用类似字典方式访问成员时必须实现 dic['pro_name']
__getitem__
# 使用类似字典方式设置成员时必须实现 dic['pro_name']='asdf'
__setitem__
# 使用类似字典方式删除成员时必须实现 delete dic['pro_name']
__delitem__

>>> class DictDemo:  
    def __init__(self,key,value):  
        self.dict = {}  
        self.dict[key] = value  
    def __getitem__(self,key):  
        return self.dict[key]  
    def __setitem__(self,key,value):  
        self.dict[key] = value  
    def __len__(self):  
        return len(self.dict)  
>>> dictDemo = DictDemo('key0','value0')  
>>> print(dictDemo['key0']) #value0  
>>> dictDemo['key1'] = 'value1'  
>>> print(dictDemo['key1']) #value1  
>>> print(len(dictDemo)) #2  
```
## Python属性(property)

```python
#将类方法转换为只读属性
#重新实现一个属性的setter和getter方法
>>> class Person(object):
...     def __init__(self, f_name, l_name):
...             self.f_name = f_name
...             self.l_name = l_name
...     def full_name(self):
...             return "%s %s" %(self.f_name, self.l_name)
...
>>> p = Person('zou','yu')
>>> p.full_name()
'zou yu'
>>> p.f_name
'zou'
>>> p.l_name
'yu'


>>> class Person(object):
...     def __init__(self, f_name, l_name):
...             self.f_name = f_name
...             self.l_name = l_name
...     @property
...     def full_name(self):
...             return "%s %s" %(self.f_name, self.l_name)
... 
>>> p = Person('zou', 'yu')
>>> p.full_name
'zou yu'
>>> p.f_name
'zou'
>>> p.l_name
'yu'
```

## Python Super函数

```python
#!/usr/bin/env python
# -*- coding: utf-8 -*-


class Person(object):

    def __init__(self, name, gender, age):
        self.name = name
        self.gender = gender
        self.age = age


class Student(Person):

    def __init__(self, name, gender, age, school, score):
        super(Student, self).__init__(name, gender, age)
        self.school = school
        self.score = score

    
    def stu_info(self):
        return (("name:%s gender:%s age:%s school:%s score:%s") % (self.name, self.gender, self.age, self.school, self.score))


s = Student('Alice', 'female', 18, 'Middle school', 87)
print(s.stu_info())
```

## Python join函数

```python
>>> text = ['hello', 'good', 'boy']
>>> print ':'.join(text)
hello:good:boy

>>> import os
>>> os.path.join('/var/', 'log/')
'/var/log/'
```

## Python-list/set/dict操作

```python
>>> symbols = '$￠￡￥�¤'
>>> codes = [ord(symbol) for symbol in symbols]
>>> codes
[36, 162, 163, 165, 8364, 164]
>>> type(codes)
<class 'list'>

>>> codes = (ord(symbol) for symbol in symbols)
>>> codes
<generator object <genexpr> at 0x00000160DDBB5258>
>>> type(codes)
<class 'generator'>

>>> codes = {ord(symbol) for symbol in symbols}
>>> codes
{162, 163, 164, 36, 165, 8364}
>>> type(codes)
<class 'set'>

>>> codes = {symbol:ord(symbol) for symbol in symbols for symbol in symbols}
>>> codes
{'$': 36, '￥': 165, '�': 8364, '¤': 164, '￡': 163, '￠': 162}
>>> type(codes)
<class 'dict'>
```

## Python-*args和**kwargs

```python
# *args和**kwargs主要用于函数定义，你可以将不定数量的参数传递给一个函数
# *args是用来发送一个非键值对的可变数量的参数列表给一个函数
>>> def test_var_args(f_arg, *argv):
...     print("first normal arg:", f_arg)
...     for arg in argv:
...             print("another arg through *argv:", arg)
...
>>> t2 = ("a","b","c")
>>> t2 = ["a","b","c"]
>>> test_var_args('test1',*t1)
first normal arg: test1
another arg through *argv: 1
another arg through *argv: 2
another arg through *argv: 3
>>> test_var_args('test1',*t2)
first normal arg: test1
another arg through *argv: a
another arg through *argv: b
another arg through *argv: c

# **kwargs允许你将不定长度的键值对，作为参数传递给一个函数。如果需要在一个函数里处理带名字的参数，你应该使用**kwargs
>>> def greet_me(**kwargs):
...     for key, value in kwargs.items():
...             print("{0} == {1}".format(key, value))
...
>>> t3 = {"name":"test","age":20}
>>> greet_me(**t3)
age == 20
name == test

# 使用*args和**kwargs来调用函数
>>> def test_args_kwargs(arg1, arg2, arg3):      
...     print("arg1:",arg1)                      
...     print("arg2:",arg2)                      
...     print("arg3:",arg3)                      
...                                              
>>> args = ("two", 3, 5)                         
>>> test_args_kwargs(*args)                      
arg1: two                                        
arg2: 3                                          
arg3: 5                                          
>>> kwargs = {"arg3":3,"arg2":"two","arg1":5}    
>>> test_args_kwargs(**kwargs)                   
arg1: 5                                          
arg2: two                                        
arg3: 3                                          

# 标准参数与*args、**kwargs在使用时的顺序
>>> func(fargs, *args, **kwargs)
```

## Python-调试

```python
# 从命令行运行
$ python -m pdb my_script.py

# 从脚本内部运行
import pdb


def make_bread():
    pdb.set_trace()
    return "I don't have time"

print(make_bread())

# 常用命令列表
c: 继续执行
w: 显示当前正在执行的代码行的上下文信息
a: 打印当前函数的参数列表
s: 执行当前代码行，并停在第一个能停的地方（相当于单步进入）
n: 继续执行到当前函数的下一行，或者当前行直接返回（单步跳过）
```

## Python-生成器

```python
# 可迭代对象
# Python中任意的对象，只要它定义了可以返回一个迭代器的__iter__方法，或者定义了可以支持下标的索引的__getitem__方法，那么它就是一个可迭代对象。简单说，可迭代对象就是能提供迭代器的任意对象。

# 迭代器
# 任意对象，只要定义了next(Python2)或者__next__方法，它就是一个迭代器。

# 迭代
# 用简单的话讲，它就是从某个地方（比如一个列表）取出一个元素的过程。当我们使用一个循环来遍历某个东西时，这个过程本身就叫迭代。

>>> def generator_function():
...     for i in range(3):
...             yield i
...
>>> gen = generator_function()
>>> next(gen)
0
>>> next(gen)
1
>>> next(gen)
2
>>> next(gen)
Traceback (most recent call last):
  File "<stdin>", line 1, in <module>
StopIteration
# for循环会自动捕捉到这个异常并停止调用next()
```

## Python-Map/Filter/Reduce

```python
# Map 
# Map会将一个函数映射到一个输入列表的所有元素上
# 规范 map(function_to_apply, list_of_inputs)

>>> items = [1, 2, 3, 4, 5]
>>> squared = []
>>> for i in items:
...     squared.append(i**2)
...
>>> squared
[1, 4, 9, 16, 25]

>>> items = [1, 2, 3, 4, 5]
>>> squared = list(map(lambda x: x**2, items))
>>> squared
[1, 4, 9, 16, 25]

>>> items = [1, 2, 3, 4, 5]
>>> [squared**2 for squared in items]
[1, 4, 9, 16, 25]

# Filter
# 顾名思义，filter过滤列表中的元素，并返回一个由所有符合要求的元素锁构成的列表，符合要求即函数映射到该元素时返回值为True
>>> number_list = range(-5, 5)
>>> less_than_zero = filter(lambda x: x < 0, number_list)
>>> print(list(less_than_zero))
[-5, -4, -3, -2, -1]

# Reduce
# 当需要对一个列表进行一些计算并返回结果时，Reduce是个非常有用的函数

>>> from functools import reduce
>>> product = reduce((lambda x,y:x*y),[1,2,3,4])
>>> product
24
```

## Python-set数据结构

```python
# set集合是一个非常有用的数据结构，与列表(list)不同在于，它不能包含重复值

>>> some_list = ['a', 'b', 'c', 'b', 'd', 'm', 'n', 'n']
>>> duplicates = set([x for x in some_list if some_list.count(x) > 1])
>>> print(duplicates)
{'n', 'b'}

# 交集
>>> valid = set(['yellow', 'red', 'blue', 'green', 'black'])
>>> input_set = set(['red', 'brown'])
>>> print(input_set.intersection(valid))
{'red'}

# 差集
>>> valid = set(['yellow', 'red', 'blue', 'green', 'black'])
>>> input_set = set(['red', 'brown'])
>>> print(input_set.difference(valid))
{'brown'}
```

## Python-三元运算符

```python
>>> is_fat = True
>>> state = "fat" if is_fat else "not fat"
>>> state
'fat'
```

## Python-装饰器

```python
# 一切皆对象，包括函数
>>> def hi(name="yasoob"):               
...     return "hi " + name              
...                                      
>>> print(hi())                          
hi yasoob                                
>>> greet = hi                           
>>> print(greet())                       
hi yasoob                                
>>> del hi                               
>>> print(hi())                          
Traceback (most recent call last):       
  File "<stdin>", line 1, in <module>    
NameError: name 'hi' is not defined      
>>> print(greet())                       
hi yasoob    

# 在函数中定义函数(嵌套函数)
>>> def hi(name="yasoob"):
...     print("now you are inside the hi() function")
...     def greet():
...             return ("now you are in the greet() function")
...     def welcome():
...             return "now you are in the welcome() function"
...     print(greet())
...     print(welcome())
...     print("now you are back in the hi() function")
...
>>> hi()
now you are inside the hi() function
now you are in the greet() function
now you are in the welcome() function
now you are back in the hi() function

# 从函数中返回函数
>>> def hi(name="yasoob"):
...     def greet():
...             return "now you are in the greet() function"
...     def welcome():
...             return "now you are in the welcome() function"
...     if name == "yasoob":
...             return greet
...     else:
...             return welcome
...
>>> a = hi
>>> a()
<function hi.<locals>.greet at 0x00000273C8A7EE18>
>>> a()()
'now you are in the greet() function'

>>> b = hi()	#赋值
>>> print(b)
<function hi.<locals>.greet at 0x00000273C8A7EE18>
>>> print(b())	#使用()调用/执行函数
now you are in the greet() function

# 将函数作为参数传给另一个函数
>>> def hi():
...     return "hi yassob!"
...
>>> def doSomethingBeforeHi(func):
...     print("I am doing some boring work before executing hi()")
...     print(func())
...
>>> doSomethingBeforeHi(hi)
I am doing some boring work before executing hi()
hi yassob!

# 第一个装饰器示例
>>> def a_new_decorator(a_func):
...     def wrapTheFunction():
...             print("I am doing some boring work before executing a_func()")
...             a_func()
...             print("I am doing some boring work after executing a_func()")
...     return wrapTheFunction
...
>>> def a_function_requiring_decoration():
...     print("I am the function which needs some decoration to remove my foul smell")
...
>>> a_function_requiring_decoration()
I am the function which needs some decoration to remove my foul smell
>>> a_function_requiring_decoration = a_new_decorator(a_function_requiring_decoration)
>>> a_function_requiring_decoration()
I am doing some boring work before executing a_func()
I am the function which needs some decoration to remove my foul smell
I am doing some boring work after executing a_func()

# 修改示例装饰器
>>> def a_new_decorator(a_func):
...     def wrapTheFunction():
...             print("I am doing some boring work before executing a_func()")
...             a_func()
...             print("I am doing some boring work after executing a_func()")
...     return wrapTheFunction
...
>>> @a_new_decorator
... def a_function_requiring_decoration():
...     """Hey yo! Decorate me!"""
...     print("I am the function which needs some decoration to " "remove my foul smell")
...
>>> a_function_requiring_decoration()
I am doing some boring work before executing a_func()
I am the function which needs some decoration to remove my foul smell
I am doing some boring work after executing a_func()
>>> a_function_requiring_decoration = a_new_decorator(a_function_requiring_decoration)
>>> print(a_function_requiring_decoration.__name__)
wrapTheFunction

# 修改示例装饰器2
>>> import functools
>>> def a_new_decorator(a_func):
...     @functools.wraps(a_func)
...     def wrapTheFunction():
...             print("I am doing some boring work before executing a_func()")
...             a_func()
...             print("I am doing some boring work after executing a_func()")
...     return wrapTheFunction
...
>>> @a_new_decorator
... def a_function_requiring_decoration():
...     """Hey yo! Decorate me!"""
...     print("I am the function which needs some decoration to " "remove my foul smell")
...
>>> print(a_function_requiring_decoration.__name__)
a_function_requiring_decoration

# 装饰器蓝本规范
>>> import functools
>>> def decorator_name(f):
...     @functools.wraps(f)
...     def decorated(*args, **kwargs):
...             if not can_run:
...                     return "Function will not run"
...             return f(*args, **kwargs)
...     return decorated
...
>>> @decorator_name
... def func():
...     return("Function is running")
...
>>> can_run = True
>>> print(func())
Function is running

>>> can_run = False
>>> print(func())
Function will not run

# 使用场景
>>> import functools
>>> def logit(func):
...     @functools.wraps(func)
...     def with_logging(*args, **kwargs):
...             print(func.__name__ + "was called")
...             return func(*args, **kwargs)
...     return with_logging
...
>>> @logit
... def addition_func(x):
...     """Do some math."""
...     return x+x
...
>>> result = addition_func(4)
addition_funcwas called
>>> result
8
>>>

# 在函数中嵌入装饰器
from functools import wraps

def logit(logfile='out.log'):
    def logging_decorator(func):
        @wraps(func)
        def wrapped_function(*args, **kwargs):
            log_string = func.__name__ + " was called"
            print(log_string)
            # 打开logfile，并写入内容
            with open(logfile, 'a') as opened_file:
                # 现在将日志打到指定的logfile
                opened_file.write(log_string + '\n')
            return func(*args, **kwargs)
        return wrapped_function
    return logging_decorator

@logit()
def myfunc1():
    pass

myfunc1()
# Output: myfunc1 was called
# 现在一个叫做 out.log 的文件出现了，里面的内容就是上面的字符串

@logit(logfile='func2.log')
def myfunc2():
    pass

myfunc2()
# Output: myfunc2 was called
# 现在一个叫做 func2.log 的文件出现了，里面的内容就是上面的字符串
```

