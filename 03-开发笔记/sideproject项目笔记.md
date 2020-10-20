# sideproject 项目笔记

## 1. 技术栈（python）

> [Tiny-Python-3.9-Notebook](https://github.com/mattharrison/Tiny-Python-3.9-Notebook)

### 1.1 alembic（数据库版本管理）

> [alembic](https://alembic.sqlalchemy.org/en/latest/index.html)

#### 1.1.1 安装

```bash
pip3 install alembic
alembic init .
```

#### 1.1.2 快速入门

### 1.2 cookiecutter（项目目录管理）

> [cookiecutter](https://cookiecutter.readthedocs.io/en/1.7.2/first_steps.html)
>
> [hooks](https://cookiecutter.readthedocs.io/en/1.7.2/advanced/hooks.html)

#### 1.2.1 安装

```bash
pip3 install cookiecutter
```

#### 1.2.2 快速入门

```bash
# 1. 创建项目目录
mkdir HelloCookieCutter1
cd HelloCookieCutter1

mkdir {{cookiecutter.directory_name}}
cd {{cookiecutter.directory_name}}

touch {{cookiecutter.file_name}}.py


# 2. 创建cookiecutter配置
tee -a cookiecutter.json << EOF
{
    "directory_name": "Hello",
    "file_name": "Howdy",
    "greeting_recipient": "Julie"
}
EOF

# 3. 根据配置生成项目
cookiecutter .
directory_name [Hello]:
file_name [Howdy]:
greeting_recipient [Julie]:

# 4. 测试
cd Hello
python3 Howdy.py
Hello, Julie!

# 5. github下载
cookiecutter https://github.com/BruceEckel/HelloCookieCutter1
```

### 1.3. flit（python 包管理）

> [flit](https://github.com/takluyver/flit)

#### 1.3.1 安装

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install flit
# flit install --deps develop --symlink
```

#### 1.3.2 基础使用

```bash
# 初始化项目
flit init

# 发布项目
flit push

# 本地安装
flit install --deps develop --symlink
```
