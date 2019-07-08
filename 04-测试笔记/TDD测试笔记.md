# 常规软件安装

>1. python3.6
>2. Firefox
>3. Git
>4. Virtualenv、Django、Selenium3
>5. Geckodriver

```shell
$ geckodriver --version
   geckodriver 0.19.0
   The source code of this program is available from
   testing/geckodriver in https://hg.mozilla.org/mozilla-central.
   This program is subject to the terms of the Mozilla Public License 2.0.
   You can obtain a copy of the license at https://mozilla.org/MPL/2.0/.
   
$ pip install virtualenv
$ pip install django
$ pip install "selenium<4"
```

# 第一部分：Django TDD基础

## 第一章 使用Functional Test开始Django

> functional_tests.py

```python
from selenium import webdriver

browser = webdriver.Firefox()
browser.get('http://localhost:8000')

assert 'Django' in browser.title
```

```shell
$ python functional_tests.py
Traceback (most recent call last):
  File "D:/work/github/tdd_study/functional_tests.py", line 11, in <module>
    browser.get('http://localhost:8000')
  File "D:\work\github\tdd_study\.venv\lib\site-packages\selenium\webdriver\remote\webdriver.py", line 320, in get
    self.execute(Command.GET, {'url': url})
  File "D:\work\github\tdd_study\.venv\lib\site-packages\selenium\webdriver\remote\webdriver.py", line 308, in execute
    self.error_handler.check_response(response)
  File "D:\work\github\tdd_study\.venv\lib\site-packages\selenium\webdriver\remote\errorhandler.py", line 194, in check_response
    raise exception_class(message, screen, stacktrace)
selenium.common.exceptions.WebDriverException: Message: Reached error page: about:neterror?e=connectionFailure&u=http%3A//localhost%3A8000/&c=UTF-8&f=regular&d=Firefox%20%E6%97%A0%E6%B3%95%E5%BB%BA%E7%AB%8B%E5%88%B0%20localhost%3A8000%20%E6%9C%8D%E5%8A%A1%E5%99%A8%E7%9A%84%E8%BF%9E%E6%8E%A5%E3%80%82
```

```shell
$ django-admin.exe startproject superlists
$ cd superlists
$ python manage.py runserver
```



