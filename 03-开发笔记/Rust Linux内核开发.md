# Rust Linux内核开发

## 1. 开发环境安装

```shell
apt-get install -y llvm clang linux-headers-"$(uname -r)"

rustup update
rustup toolchain list
rustup toolchain install nightly-x86_64
rustup component add --toolchain=nightly rust-src rustfmt
```

## 2. Hello world

```shell
git clone git@github.com:fishinabarrel/linux-kernel-module-rust.git
cd linux-kernel-module-rust
cd hello-world
rustup override set nightly
make
```

