# Git使用笔记

## 配置更新

```shell
$ git config --system --list
$ git config --global --list
$ git config --local --list

$ git config --local user.name "Yuchou zou"
$ git config --local user.email "yuchou.zou@klook.com"

$ git config --global --unset user.name "Yuchou zou"
$ git config --global --unset user.email "yuchou.zou@klook.com"

$ git config --global user.name "yuchou87"
$ git config --global user.email "yuchou87@gmail.com"

```

## Githug开源项目管理

### 保持和源仓库代码同步

```shell
$ git remote -v
origin	git@github.com:yuchou87/cli.git (fetch)
origin	git@github.com:yuchou87/cli.git (push)

# 配置源仓库项目路径
$ git remote add upstream git@github.com:rancher/cli.git  
$ git remote -v                                         
origin	git@github.com:yuchou87/cli.git (fetch)
origin	git@github.com:yuchou87/cli.git (push)
upstream	git@github.com:rancher/cli.git (fetch)
upstream	git@github.com:rancher/cli.git (push)

# 同步源仓库的提交更变
$ git fetch upstream

# 合并源仓库master分支到当前本地分支
$ git merge upstream/master

# 提交本地仓库到Github
$ git push origin master
```

### tag分支管理

```shell
$ git ls-remote --heads origin
$ git ls-remote --tags origin
$ git checkout -b v2.2.93 tags/v2.2.93
```

