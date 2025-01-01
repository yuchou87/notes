# unikraft使用笔记

## 安装

### kraftkit

```bash
curl --proto '=https' --tlsv1.2 -sSf https://get.kraftkit.sh | sh
```

### firecrack

```bash
cd /tmp
wget https://github.com/firecracker-microvm/firecracker/releases/download/v1.10.0/firecracker-v1.10.0-x86_64.tgz
tar xzf firecracker-v1.10.0-x86_64.tgz

sudo cp release-v1.10.0-x86_64/firecracker-v1.10.0-x86_64 /usr/local/bin/firecracker-x86_64
```

## 快速入门

```bash
git clone https://github.com/unikraft/catalog.git

# configure the BuildKit container
docker run -d --name buildkitd --privileged moby/buildkit:latest
export KRAFTKIT_BUILDKIT_HOST=docker-container://buildkitd

# Enter the NGINX binary-compatible director
cd catalog/library/nginx/1.25

# Build the application for the Firecracker (fc) platform:
kraft build --plat fc --arch x86_64

# create a network tap interface
ip tuntap add dev tap0 mode tap
ip address add 172.45.0.1/24 dev tap0
ip link set dev tap0 up
```

## 参考

[Using Firecracker in the Application Catalog](https://unikraft.org/guides/catalog-using-firecracker)
[Behind the Scenes with the Application Catalog](https://unikraft.org/guides/catalog-behind-the-scenes)
[Running unikernels locally](https://unikraft.org/docs/cli/running)
