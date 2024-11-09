# ebpf开发

## 开发环境安装

> [参考](https://ebpf-go.dev/guides/getting-started/#whats-next)

```bash
# 安装基础开发依赖
sudo apt install -y build-essential clang flex bison g++ gawk \
gcc-multilib g++-multilib gettext git libncurses5-dev libssl-dev \
python3-setuptools rsync swig unzip zlib1g-dev file wget

# 安装bpf开发依赖
clang --version
sudo apt-get install -y make clang llvm libelf-dev libbpf-dev bpfcc-tools libbpfcc-dev linux-tools-$(uname -r) linux-headers-$(uname -r)
# sudo apt update -y && apt upgrade -y
# sudo apt install libbpf-dev -y
# sudo apt install llvm -y
# sudo apt install linux-headers-$(uname -r) -y

# 创建软链接
ln -sf /usr/include/asm-generic/ /usr/include/asm
```
