# Flutter 学习笔记

## 1. 安装

> https://flutter.dev/docs/get-started/install/macos
>
> https://dart.dev/tools/pub/cmd

### 1.1 Linux

```shell
sudo apt-get update
sudo apt-get install apt-transport-https
sudo sh -c 'wget -qO- https://dl-ssl.google.com/linux/linux_signing_key.pub | apt-key add -'
sudo sh -c 'wget -qO- https://storage.googleapis.com/download.dartlang.org/linux/debian/dart_stable.list > /etc/apt/sources.list.d/dart_stable.list'

sudo apt-get update
sudo apt-get install dart

export PATH="$PATH:/usr/lib/dart/bin"
echo 'export PATH="$PATH:/usr/lib/dart/bin"' >> ~/.profile
```

### 1.2 macOS

```shell
brew tap dart-lang/dart
brew install dart
brew upgrade dart
brew switch dart 2.1.0
brew info dart

 cd ~/development
 unzip ~/Downloads/flutter_macos_1.17.1-stable.zip
 export PATH="$PATH:`pwd`/flutter/bin"
```

### 1.3 环境变量

```shell
# 国内源
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

# Windows
setx FLUTTER_STORAGE_BASE_URL "https://storage.flutter-io.cn"
setx PUB_HOSTED_URL "https://pub.flutter-io.cn"
refreshenv
Get-ChildItem Env:
```

## 2. 常用命令

### 2.1 flutter 命令

```shell
# 预下载环境包
flutter precache

# flutter开发环境检查
flutter doctor

# 升级flutter
flutter upgrade

# 创建flutter项目
flutter create --ios-language swift --android-language kotlin demo

# 下载依赖包
flutter pub get

# 运行flutter项目
flutter run
flutter run -d 'iPhone X'

# 发布flutter包
flutter packages pub publish --dry-run --server=https://pub.dartlang.org
```

### 2.2 pub 命令

> https://dart.cn/tools/pub/cmd

```shell

```
