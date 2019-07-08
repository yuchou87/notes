# 开发环境配置

```shell
$ npm install -g vue-cli
$ npm install node-sass -s
$ npm install sass-loader -s
```

# Django初始化

```powershell
$ django-admin.exe startproject autosub	#创建工程
$ django-admin.exe startapp app		#创建网站
```

> app/views.py

```python
from django.shortcuts import render


def index(request):
    welcome = "Hello, World!"
    context = {'welcome': welcome}
    return render(request, 'index.html', context)
```

> app/urls.py

```python
from django.urls import path
from . import views

urlpatterns = [
    path('', views.index, name='index'),
]
```

> app/templates/index.html

```html
{% if welcome %}
<p>{{ welcome }}</p>
{% else %}
    <p>Hello!</p>
{% endif %}
```

> autosub/urls.py

```python
from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path('', include('app.urls')),
    path('admin/', admin.site.urls),
]
```

> autosub/settings.py

```python
# Application definition

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'app',
]
```

> python manage.py runserver
>
> python manage.py migrate

# Vuejs代码编写

```shell
$ npm install -g vue-cli
$ vue init webpack frontend | [.]
$ npm run dev
$ npm run build

$ git add .
$ git commit -m '[A] init project'
$ git push -u origin master
$ git checkout -b develop
$ git push -u origin develop
```

