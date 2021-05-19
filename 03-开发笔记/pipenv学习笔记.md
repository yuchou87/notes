# pipenv & pyenv 使用笔记

## 1. pipenv

### 1.1 安装

```shell
brew install pipenv
```

### 1.2 使用

```shell
echo 'eval "$(pipenv --completion)"' >> .bashrc

# 使用指定版本创建虚拟环境(有则创建，无则安装python并创建)
pipenv --python 3.7

# 查看虚拟环境路径
pipenv --venv

pipenv install requests
pipenv shell
pipenv run

# 删除虚拟环境
pipenv --rm
rm .
```

## 2. pyenv

### 2.1 安装

```bash
brew install pyenv
brew install pyenv-virtualenv

echo 'export PYENV_ROOT="$HOME/.pyenv"' >> ~/.zshrc
echo 'export PATH="$PYENV_ROOT/bin:$PATH"' >> ~/.zshrc
echo 'eval "$(pyenv init -)"' >> ~/.zshrc
```

### 2.2 使用

```bash

```

## 3. 参考资料

[pipenv 使用指南](https://crazygit.wiseturtles.com/2018/01/08/pipenv-tour/)
