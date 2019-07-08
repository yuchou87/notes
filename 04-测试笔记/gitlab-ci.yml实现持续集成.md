#   gitlab实现持续集成

## Pipeling/Stages/Jobs的概念和关系

### Pipeline

一次 Pipeline 其实相当于一次构建任务，里面可以包含多个流程，如安装依赖、运行测试、编译、部署测试服务器、部署生产服务器等流程。

任何提交或者 Merge Request 的合并都可以触发 Pipeline，如下图所示：

```
+------------------+           +----------------+
|                  |  trigger  |                |
|   Commit / MR    +---------->+    Pipeline    |
|                  |           |                |
+------------------+           +----------------+
```

### Stages

Stages 表示构建阶段，类似流程。我们可以在一次 Pipeline 中定义多个 Stages，这些 Stages 会有以下特点：

- 所有 Stages 会按照顺序运行，即当一个 Stage 完成后，下一个 Stage 才会开始
- 只有当所有 Stages 完成后，该构建任务 (Pipeline) 才会成功
- 如果任何一个 Stage 失败，那么后面的 Stages 不会执行，该构建任务 (Pipeline) 失败

因此，Stages 和 Pipeline 的关系就是：

```
+--------------------------------------------------------+
|                                                        |
|  Pipeline                                              |
|                                                        |
|  +-----------+     +------------+      +------------+  |
|  |  Stage 1  |---->|   Stage 2  |----->|   Stage 3  |  |
|  +-----------+     +------------+      +------------+  |
|                                                        |
+--------------------------------------------------------+
```

### Jobs

Jobs 表示构建工作，表示某个 Stage 里面执行的工作。我们可以在 Stages 里面定义多个 Jobs，这些 Jobs 会有以下特点：

- 相同 Stage 中的 Jobs 会并行执行
- 相同 Stage 中的 Jobs 都执行成功时，该 Stage 才会成功
- 如果任何一个 Job 失败，那么该 Stage 失败，即该构建任务 (Pipeline) 失败

所以，Jobs 和 Stage 的关系图就是：

```
+------------------------------------------+
|                                          |
|  Stage 1                                 |
|                                          |
|  +---------+  +---------+  +---------+   |
|  |  Job 1  |  |  Job 2  |  |  Job 3  |   |
|  +---------+  +---------+  +---------+   |
|                                          |
+------------------------------------------+
```

## GitLab Runner

### 简介

由 GitLab Runner来执行这些构建任务 

想问为什么不是 GitLab CI 来运行那些构建任务？

一般来说，构建任务都会占用很多的系统资源 (譬如编译代码)，而 GitLab CI 又是 GitLab 的一部分，如果由 GitLab CI 来运行构建任务的话，在执行构建任务的时候，GitLab 的性能会大幅下降。

GitLab CI 最大的作用是管理各个项目的构建状态，因此，运行构建任务这种浪费资源的事情就交给 GitLab Runner 来做！

因为 GitLab Runner 可以安装到不同的机器上，所以在构建任务运行期间并不会影响到 GitLab 的性能

### 安装

1.安装gitlab-ci-multi-runner(centos)

```shell
$ curl -L https://packages.gitlab.com/install/repositories/runner/gitlab-ci-multi-runner/script.rpm.sh | sudo bash
$ sudo yum install gitlab-ci-multi-runner
```

```shell
$ vi /etc/yum.repos.d/gitlab-ci-multi-runner.repo  #for centos6
[gitlab-ci-multi-runner]
name=gitlab-ci-multi-runner
baseurl=https://mirrors.tuna.tsinghua.edu.cn/gitlab-ci-multi-runner/yum/el6
repo_gpgcheck=0
gpgcheck=0
enabled=1
gpgkey=https://packages.gitlab.com/gpg.key
```



2.配置

```shell
$ ssh-keygen        #先生成验证证书
$ gitlab-runner register
Running in system-mode.                            
Please enter the gitlab-ci coordinator URL (e.g. https://gitlab.com/):
http://10.10.0.3/ci 
Please enter the gitlab-ci token for this runner:
7FmMpUCCyGsv9D6ZCxtS
Please enter the gitlab-ci description for this runner:
[appmaster]: master
Please enter the gitlab-ci tags for this runner (comma separated):
Registering runner... succeeded                     runner=7FmMpUCC
Please enter the executor: docker, parallels, ssh, docker+machine, docker-ssh+machine, docker-ssh, shell, virtualbox, kubernetes:
ssh
Please enter the SSH server address (e.g. my.server.com): 
10.10.68.252
Please enter the SSH server port (e.g. 22):
22
Please enter the SSH user (e.g. root):
root
Please enter the SSH password (e.g. docker.io):
test123456
Please enter path to SSH identity file (e.g. /home/user/.ssh/id_rsa):
/root/.ssh/id_rsa
Runner registered successfully. Feel free to start it, but if it's running already the config should be automatically reloaded!
```

3.检查执行器

```shell
$ gitlab-ci-multi-runner list
Listing configured runners                          ConfigFile=/etc/gitlab-runner/config.toml
master                                              Executor=ssh Token=af2eb5773304bd72c38d7bde94aaa7 URL=http://10.10.0.3/ci
$ vi /etc/gitlab-runner/config.toml
concurrent = 1
check_interval = 0
[[runners]]
  name = "master"
  url = "http://10.10.0.3/ci"
  token = "af2eb5773304bd72c38d7bde94aaa7"
  executor = "ssh"
  [runners.ssh]
    user = "root"
    password = "test123456"
    host = "10.10.68.252"
    port = "22"
    identity_file = "/root/.ssh/id_rsa"
    builds_dir="/tmp/"          #默认保存在用户目录下
  [runners.cache]
```

## .gitlab-ci.yml

### 简介

配置好 Runner 之后，我们要做的事情就是在项目根目录中添加 `.gitlab-ci.yml` 文件了。当我们添加了 `.gitlab-ci.yml` 文件后，每次提交代码或者合并 MR 都会自动运行构建任务了。

其实 `.gitlab-ci.yml` 就是在定义 Pipeline 而已

### 基本写法

我们先来看看 `.gitlab-ci.yml` 是怎么写的：

```
# 定义 stages
stages:
  - build
  - test
# 定义 job
job1:
  stage: test
  script:
    - echo "I am job1"
    - echo "I am in test stage"
# 定义 job
job2:
  stage: build
  script:
    - echo "I am job2"
    - echo "I am in build stage"
```

用 `stages` 关键字来定义 Pipeline 中的各个构建阶段，然后用一些非关键字来定义 jobs。

每个 job 中可以可以再用 `stage` 关键字来指定该 job 对应哪个 stage。job 里面的 `script` 关键字是最关键的地方了，也是每个 job 中必须要包含的，它表示每个 job 要执行的命令。

```
I am job2
I am in build stage
I am job1
I am in test stage
```

根据我们在 `stages` 中的定义，`build` 阶段要在 `test` 阶段之前运行，所以 `stage:build` 的 jobs 会先运行，之后才会运行 `stage:test` 的 jobs。

### 实用例子

下面给出一个我自己在用的例子：

```shell
variables:
  zip_pwd: "bosspay666666"
  name: "bosspay"
  version: "3.0.1"
stages:
  - build
  - test
  - deploy_test
  - deploy_pro
build:
  stage: build
  only:
    - dev
    - master
  script:
    - echo "build"
    - cp -rf src/* /data/
test:
  stage: test
  only:
    - dev
  script:
    - echo "test"
    - sh /data/sbin/stopall.sh
deploy_test:
  stage: deploy_test
  only:
    - dev
  script:
    - echo "deploy_test"
    - sh /data/sbin/startall.sh
deploy_pro:
  stage: deploy_pro
  only:
    - master
  script:
    - echo "deploy_pro"
    - export BUILD_TIME=`date '+%Y%m%d_%H%M%S'`
    - mkdir -p pkg/${BUILD_TIME}
    - tar zcf pkg/${BUILD_TIME}/app.tgz src/*
    - zip -P "${zip_pwd}" "pkg/${BUILD_TIME}/${name}_${version}_${BUILD_TIME}.ssu" pkg/${BUILD_TIME}/app.tgz
    - git remote set-url --push origin http://zhoulin:test123456@10.10.0.3/zhoulin/test1.git
    - git pull
    - git add "pkg/${BUILD_TIME}/${name}_${version}_${BUILD_TIME}.ssu"
    - git commit -m "[A] autopkg"
    - git push -u origin master
```

上面的配置把一次 Pipeline 分成四个阶段：

- 编译(`build`)
- 运行测试(`test`)
- 部署测试服务器(`deploy_test`)
- 部署生产服务器(`deploy_pro`)



