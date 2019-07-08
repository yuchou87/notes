# Django常用命令

```shell
$ django-admin startproject blog	# django-admin startproject bbc .

$ python manage.py runserver

$ python manage.py startapp blogapp

$ python manage.py makemigrations
Migrations for 'blogapp':
  blogapp\migrations\0001_initial.py
    - Create model Category
    - Create model Post
    - Create model Tag
    - Add field tags to post

$ python manage.py migrate
Operations to perform:
  Apply all migrations: admin, auth, blogapp, contenttypes, sessions
Running migrations:
  Applying contenttypes.0001_initial... OK
  Applying auth.0001_initial... OK
  Applying admin.0001_initial... OK
  Applying admin.0002_logentry_remove_auto_add... OK
  Applying contenttypes.0002_remove_content_type_name... OK
  Applying auth.0002_alter_permission_name_max_length... OK
  Applying auth.0003_alter_user_email_max_length... OK
  Applying auth.0004_alter_user_username_opts... OK
  Applying auth.0005_alter_user_last_login_null... OK
  Applying auth.0006_require_contenttypes_0002... OK
  Applying auth.0007_alter_validators_add_error_messages... OK
  Applying auth.0008_alter_user_username_max_length... OK
  Applying blogapp.0001_initial... OK
  Applying sessions.0001_initial... OK
  
$ python manage.py sqlmigrate blogapp 0001	#查看0001sql语句
BEGIN;
--
-- Create model Category
--
CREATE TABLE "blogapp_category" ("id" integer NOT NULL PRIMARY KEY AUTOINCREMENT, "name" varchar(100) NOT NULL);
--
-- Create model Post
--
CREATE TABLE "blogapp_post" ("id" integer NOT NULL PRIMARY KEY AUTOINCREMENT, "title" varchar(100) NOT NULL, "body" text NOT NULL, "created_time" date NOT NULL, "modified_time" date NOT NULL, "excerpt" varchar(200) NOT NULL, "author_id" integer NOT NULL REFERENCES "auth_user" ("id"), "category_id" integer NOT NULL REFERENCES "blogapp_category" ("id"));
--
-- Create model Tag
--
CREATE TABLE "blogapp_tag" ("id" integer NOT NULL PRIMARY KEY AUTOINCREMENT, "name" varchar(100) NOT NULL);
--
-- Add field tags to post
--
CREATE TABLE "blogapp_post_tags" ("id" integer NOT NULL PRIMARY KEY AUTOINCREMENT, "post_id" integer NOT NULL REFERENCES "blogapp_post" ("id"), "tag_id" integer NOT NULL REFERENCES "blogapp_tag" ("id"));
CREATE INDEX "blogapp_post_author_id_5ec80b2c" ON "blogapp_post" ("author_id");
CREATE INDEX "blogapp_post_category_id_c475debb" ON "blogapp_post" ("category_id");
CREATE UNIQUE INDEX "blogapp_post_tags_post_id_tag_id_3c6dd183_uniq" ON "blogapp_post_tags" ("post_id", "tag_id");
CREATE INDEX "blogapp_post_tags_post_id_ac6aba5d" ON "blogapp_post_tags" ("post_id");
CREATE INDEX "blogapp_post_tags_tag_id_b6564bdf" ON "blogapp_post_tags" ("tag_id");
COMMIT;

$ python manage.py shell

$ python manage.py createsuperuser
```

# 数据库操作

## 存数据

```shell
$ python manage.py shell
>>> from blogapp.models import Category, Tag, Post
>>> c = Category(name='category test')
>>> c.save()
>>> t = Tag(name='tag test')
>>> t.save()

$ python manage.py shell
>>> from blogapp.models import Category, Tag, Post
>>> from django.utils import timezone
>>> from django.contrib.auth.models import User
>>> user = User.objects.get(username='admin')
>>> c = Category.objects.get(name='category test')
>>> p = Post(title='title test', body='body test', created_time=timezone.now(),modified_time=timezone.now(),category=c, author=user)
>>> p.save()
```

## 取数据

```shell
>>> from blogapp.models import Category, Tag, Post
>>> Category.objects.all()
<QuerySet [<Category: Category object>]>
>>> Tag.objects.all()
<QuerySet [<Tag: Tag object>]>
>>> Post.objects.all()
<QuerySet [<Post: Post object>]>
```

## 改数据

```shell
>>> from blogapp.models import Category, Tag, Post
>>> c = Category.objects.get(name='category test')
>>> c.name
'category test'
>>> c.name = 'category test new'
>>> c.save()
>>> Category.objects.all()
<QuerySet [<Category: category test new>]>
```

## 删数据

```she
>>> p = Post.objects.get(title='title test')
>>> p
<Post: title test>
>>> p.delete()
(1, {'blogapp.Post_tags': 0, 'blogapp.Post': 1})
>>> Post.objects.all()
<QuerySet []>
```

## EXAMPLE

```python
>>> from polls.models import Choice, Question
>>> Question.objects.all()
<QuerySet []>
>>> from django.utils import timezone
>>> q = Question(question_text="What's new?",pub_date=timezone.now())
>>> q.save()
>>> q.id
1
>>> q.question_text
"What's new?"
>>> q.pub_date
datetime.datetime(2018, 5, 24, 12, 33, 50, 245577, tzinfo=<UTC>)
>>> q.question_text = "What's up?"
>>> q.save()
>>> Question.objects.all()
<QuerySet [<Question: Question object (1)>]>

>>> from polls.models import Choice,Question
>>> Question.objects.all()
<QuerySet [<Question: What's up?>]>
>>> Question.objects.filter(id=1)
<QuerySet [<Question: What's up?>]>
>>> Question.objects.filter(question_text__startswith='What')
<QuerySet [<Question: What's up?>]>
>>> from django.utils import timezone
>>> current_year = timezone.now().year
>>> current_year
2018
>>> Question.objects.get(pub_date__year=current_year)
<Question: What's up?>
>>> q = Question.objects.get(pk=1)
>>> q.choice_set.all()
<QuerySet []>
>>> q.choice_set.create(choice_text='Not much', votes=0)
<Choice: Not much>
>>> q.choice_set.create(choice_text='The sky', votes=0)
<Choice: The sky>
>>> c = q.choice_set.create(choice_text='Just hacking again', votes=0)
>>> c.question
<Question: What's up?>
>>> q.choice_set.all()
<QuerySet [<Choice: Not much>, <Choice: The sky>, <Choice: Just hacking again>]>
>>> q.choice_set.count()
3
>>> Choice.objects.filter(question__pub_date__year=current_year)
<QuerySet [<Choice: Not much>, <Choice: The sky>, <Choice: Just hacking again>]>
>>> c = q.choice_set.filter(choice_text__startswith='Just hacking')
>>> c.delete()
(1, {'polls.Choice': 1})
```



# 常用技巧

## 修改数据表及数据库名为中文

```python
# blog/models.py
class Category(models.Model):
    name = models.CharField(max_length=100, verbose_name='类别名称')		#后台数据表名

    def __str__(self):
        return self.name

    class Meta:
        verbose_name = '类别'				#后台数据库名显示中文
        verbose_name_plural = '类别'		#后台数据库名显示中文
```

## 修改应用名称为中文

```python
# blog/apps.py
class BlogConfig(AppConfig):
    name = 'blog'
    verbose_name = '博客'		#后台应用显示名称
 
# 方式一：blog/__init__.py
default_app_config = 'blog.apps.BlogConfig'
# 方式二：xblog/settings.py	
INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'blog.apps.BlogConfig',					
]
```

# 使用xadmin

# 部署博客

```shell
$ git clone https://github.com/yuchou/xblog
$ vi settings.py
SECRET_KEY = ''

# SECURITY WARNING: don't run with debug turned on in production!
DEBUG = False

ALLOWED_HOSTS = ['127.0.0.1', 'localhost', '.yuchou87.com']

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql_psycopg2',
        'NAME': 'blog',
        'USER': 'blog',
        'PASSWORD': '',
        'HOST': '127.0.0.1',
        'PORT': '5432',
    }
}

$ pip install virtualenv
$ virtualenv --python=python3 .venv
$ source .venv/bin/activate
$ pip install gunicorn
$ pip install -r requirements.txt
$ python manage.py migrate
$ python manage.py createsuperuser
$ gunicorn --bind 127.0.0.1:9999 xblog.wsgi:application
```

# 参考资料

> http://www.cnblogs.com/shhnwangjian/p/6372503.html
>
> http://xadmin.readthedocs.io/en/docs-chinese/quickstart.html