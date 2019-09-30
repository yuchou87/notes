# Ceph 搭建

> Ceph OSDs(ceph-osd)，主要用于数据存储、数据副本及恢复。搭建集群至少 2 个 Ceph OSD 服务器
>
> Ceph Monitor(ceph-mon)，主要用于监控集群状态，OSD 映射及 CRUSH 映射
>
> Ceph Meta Data Server(ceph-mds)，主要用于把 Ceph 作为文件系统

## 环境规划

| 角色     | IP 地址    | 主机名 |
| -------- | ---------- | ------ |
| ceph-mon | 10.10.0.61 | public |
| osd1     | 10.10.0.62 | agent1 |
| osd2     | 10.10.0.63 | agent2 |

## 增加硬盘

```shell
# 直接格式化硬盘，无需分区
$ mkfs.xfs -f /dev/sdb
```

## 增加分区(删除项)

### fdisk 操作(设置为 xfs,类型为 83,不使用 lvm)

```shell
$ fdisk /dev/sdb
Welcome to fdisk (util-linux 2.23.2).

Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table
Building a new DOS disklabel with disk identifier 0xbe56e707.

Command (m for help): p

Disk /dev/sdb: 128.8 GB, 128849018880 bytes, 251658240 sectors
Units = sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk label type: dos
Disk identifier: 0xbe56e707

   Device Boot      Start         End      Blocks   Id  System

Command (m for help): n
Partition type:
   p   primary (0 primary, 0 extended, 4 free)
   e   extended
Select (default p): p
Partition number (1-4, default 1):
First sector (2048-251658239, default 2048):
Using default value 2048
Last sector, +sectors or +size{K,M,G} (2048-251658239, default 251658239):
Using default value 251658239
Partition 1 of type Linux and of size 120 GiB is set

Command (m for help): p

Disk /dev/sdb: 128.8 GB, 128849018880 bytes, 251658240 sectors
Units = sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk label type: dos
Disk identifier: 0xbe56e707

   Device Boot      Start         End      Blocks   Id  System
/dev/sdb1            2048   251658239   125828096   83  Linux

Command (m for help): t
Selected partition 1
Hex code (type L to list all codes): L

 0  Empty           24  NEC DOS         81  Minix / old Lin bf  Solaris
 1  FAT12           27  Hidden NTFS Win 82  Linux swap / So c1  DRDOS/sec (FAT-
 2  XENIX root      39  Plan 9          83  Linux           c4  DRDOS/sec (FAT-
 3  XENIX usr       3c  PartitionMagic  84  OS/2 hidden C:  c6  DRDOS/sec (FAT-
 4  FAT16 <32M      40  Venix 80286     85  Linux extended  c7  Syrinx
 5  Extended        41  PPC PReP Boot   86  NTFS volume set da  Non-FS data
 6  FAT16           42  SFS             87  NTFS volume set db  CP/M / CTOS / .
 7  HPFS/NTFS/exFAT 4d  QNX4.x          88  Linux plaintext de  Dell Utility
 8  AIX             4e  QNX4.x 2nd part 8e  Linux LVM       df  BootIt
 9  AIX bootable    4f  QNX4.x 3rd part 93  Amoeba          e1  DOS access
 a  OS/2 Boot Manag 50  OnTrack DM      94  Amoeba BBT      e3  DOS R/O
 b  W95 FAT32       51  OnTrack DM6 Aux 9f  BSD/OS          e4  SpeedStor
 c  W95 FAT32 (LBA) 52  CP/M            a0  IBM Thinkpad hi eb  BeOS fs
 e  W95 FAT16 (LBA) 53  OnTrack DM6 Aux a5  FreeBSD         ee  GPT
 f  W95 Ext'd (LBA) 54  OnTrackDM6      a6  OpenBSD         ef  EFI (FAT-12/16/
10  OPUS            55  EZ-Drive        a7  NeXTSTEP        f0  Linux/PA-RISC b
11  Hidden FAT12    56  Golden Bow      a8  Darwin UFS      f1  SpeedStor
12  Compaq diagnost 5c  Priam Edisk     a9  NetBSD          f4  SpeedStor
14  Hidden FAT16 <3 61  SpeedStor       ab  Darwin boot     f2  DOS secondary
16  Hidden FAT16    63  GNU HURD or Sys af  HFS / HFS+      fb  VMware VMFS
17  Hidden HPFS/NTF 64  Novell Netware  b7  BSDI fs         fc  VMware VMKCORE
18  AST SmartSleep  65  Novell Netware  b8  BSDI swap       fd  Linux raid auto
1b  Hidden W95 FAT3 70  DiskSecure Mult bb  Boot Wizard hid fe  LANstep
1c  Hidden W95 FAT3 75  PC/IX           be  Solaris boot    ff  BBT
1e  Hidden W95 FAT1 80  Old Minix
Hex code (type L to list all codes): 8e
Changed type of partition 'Linux' to 'Linux LVM'

Command (m for help): w
The partition table has been altered!

Calling ioctl() to re-read partition table.
Syncing disks.
```

### 创建物理卷组

```shell
$ pvdisplay
  --- Physical volume ---
  PV Name               /dev/sda2
  VG Name               cl
  PV Size               119.00 GiB / not usable 3.00 MiB
  Allocatable           yes
  PE Size               4.00 MiB
  Total PE              30463
  Free PE               1
  Allocated PE          30462
  PV UUID               WowOtH-kQn4-pIex-Oq8A-d56r-TneZ-QdvyJw

$ pvcreate /dev/sdb1
  Physical volume "/dev/sdb1" successfully created.
```

### 创建虚拟卷组

```shell
$ vgdisplay
  --- Volume group ---
  VG Name               cl
  System ID
  Format                lvm2
  Metadata Areas        1
  Metadata Sequence No  4
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                3
  Open LV               3
  Max PV                0
  Cur PV                1
  Act PV                1
  VG Size               119.00 GiB
  PE Size               4.00 MiB
  Total PE              30463
  Alloc PE / Size       30462 / 118.99 GiB
  Free  PE / Size       1 / 4.00 MiB
  VG UUID               GONqjj-v1By-Lks8-c3so-OQHc-bXxC-XBdnFE

$ vgcreate ceph /dev/sdb1
  Volume group "ceph" successfully created
```

### 创建逻辑卷组

```shell
$ lvcreate -l 100%FREE -n dat ceph
  Logical volume "dat" created.
$ lvdisplay
  --- Logical volume ---
  LV Path                /dev/ceph/dat
  LV Name                dat
  VG Name                ceph
  LV UUID                tSsOqu-dec6-UxNo-36tN-fjfA-mnTa-7snmxz
  LV Write Access        read/write
  LV Creation host, time public, 2017-09-19 16:05:48 +0800
  LV Status              available
  # open                 0
  LV Size                120.00 GiB
  Current LE             30719
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     8192
  Block device           253:3

  --- Logical volume ---
  LV Path                /dev/cl/swap
  LV Name                swap
  VG Name                cl
  LV UUID                W3HlxI-Yb9e-d1HB-EgEw-M8mK-Iud3-mS5jfR
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-08-14 11:29:17 +0800
  LV Status              available
  # open                 2
  LV Size                4.00 GiB
  Current LE             1024
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     8192
  Block device           253:1

  --- Logical volume ---
  LV Path                /dev/cl/root
  LV Name                root
  VG Name                cl
  LV UUID                kHGnhf-oH02-fog7-j3NS-BUFE-Wj8m-2daUMH
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-08-14 11:29:17 +0800
  LV Status              available
  # open                 1
  LV Size                40.00 GiB
  Current LE             10240
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     8192
  Block device           253:0

  --- Logical volume ---
  LV Path                /dev/cl/data
  LV Name                data
  VG Name                cl
  LV UUID                vKvKha-Rzp9-eAnr-Iw5r-pkHm-HuqK-wdxJ6H
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-08-14 11:29:18 +0800
  LV Status              available
  # open                 1
  LV Size                74.99 GiB
  Current LE             19198
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     8192
  Block device           253:2
```

### 格式化及挂载分区

```shell
$ mkfs.xfs /dev/ceph/dat
meta-data=/dev/ceph/dat          isize=512    agcount=4, agsize=7864064 blks
         =                       sectsz=512   attr=2, projid32bit=1
         =                       crc=1        finobt=0, sparse=0
data     =                       bsize=4096   blocks=31456256, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0 ftype=1
log      =internal log           bsize=4096   blocks=15359, version=2
         =                       sectsz=512   sunit=0 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
$ mkdir /dat
$ cat /etc/fstab

#
# /etc/fstab
# Created by anaconda on Mon Aug 14 11:29:20 2017
#
# Accessible filesystems, by reference, are maintained under '/dev/disk'
# See man pages fstab(5), findfs(8), mount(8) and/or blkid(8) for more info
#
/dev/mapper/cl-root     /                       xfs     defaults        0 0
UUID=41382b6f-3557-4393-bbd3-3961c0d2b8e0 /boot                   xfs     defaults        0 0
/dev/mapper/cl-data     /data                   xfs     defaults        0 0
/dev/mapper/cl-swap     swap                    swap    defaults        0 0
/dev/mapper/ceph-dat     /dat                   xfs     defaults        0 0
```

### 卸载 LVM 卷组

```shell
$ umount /dat
$ lvremove /dev/ceph/dat
$ vgremove /dev/ceph
$ pvremove /dev/sdb1
```

### 缩小 LVM 卷组

```shell
$ umount /data/
$ lvremove /dev/centos/data
$ lvcreate -L 300G -n data centos
$ lvdisplay
$ lvcreate -l 100%FREE -n ceph centos
$ lvdisplay
$ mkfs.xfs /dev/centos/ceph
$ mkfs.xfs /dev/centos/data
$ vi /etc/fstab
$ mkdir /ceph
$ mount /dev/mapper/centos-ceph /ceph
$ mount /dev/mapper/centos-data /data
```

## 添加主机名(all)

```shell
$ cat /etc/hosts
127.0.0.1   localhost localhost.localdomain localhost4 localhost4.localdomain4
::1         localhost localhost.localdomain localhost6 localhost6.localdomain6
10.10.0.61  public
10.10.0.62  agent1
10.10.0.63  agent2
$ cat << "EOF" >> /etc/hosts
172.22.1.1  public
172.22.1.2  agent1
172.22.1.3  agent2
EOF
$ hostnamectl --static set-hostname public
$ hostnamectl --static set-hostname agent1
$ hostnamectl --static set-hostname agent2
```

## 用户及权限设置

```shell
$ useradd -d /home/cephuser -m cephuser
$ passwd cephuser
$ echo "cephuser ALL = (root) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/cephuser
$ chmod 0440 /etc/sudoers.d/cephuser
$ sed -i s'/Defaults requiretty/#Defaults requiretty'/g /etc/sudoers
```

## 时间同步及基础安装

```shell
$ yum -y install ntp
$ yum install -y open-vm-tools		# vmware推荐安装
$ systemctl stop firewalld && systemctl disable firewalld	# 关闭防火墙
$ sed -i 's/SELINUX=enforcing/SELINUX=disabled/g' /etc/selinux/config	# 关闭selinux
$ setenforce 0
$ systemctl start ntpd && systemctl enable ntpd				# 启用ntp
$ timedatectl
```

## SSH 免登陆配置(public)

```shell
$ su - cephuser
$ ssh-keygen -t RSA
$ ssh-copy-id cephuser@public
$ ssh-copy-id cephuser@agent1
$ ssh-copy-id cephuser@agent2
$ ssh public
$ ssh agent1
$ ssh agent2
$ scp .ssh/id_rsa .ssh/id_rsa.pub cephuser@agent1:/home/cephuser/.ssh/
$ scp .ssh/id_rsa .ssh/id_rsa.pub cephuser@agent2:/home/cephuser/.ssh/
```

## ceph-admin 安装(public)

### ceph 安装源

```shell
$ sudo su - cephuser
# 不使用官方源
$ sudo rpm -Uhv http://download.ceph.com/rpm-jewel/el7/noarch/ceph-release-1-1.el7.noarch.rpm
$ sudo yum update -y && sudo yum install ceph-deploy -y

# 更换ceph源为163
$ sudo yum install -y wget
$ sudo wget -O /etc/yum.repos.d/CentOS-Base.repo http://mirrors.163.com/.help/CentOS7-Base-163.repo
$ sudo rpm -Uvh http://ftp.sjtu.edu.cn/fedora/epel/7/x86_64/e/epel-release-7-10.noarch.rpm
$ sudo rpm --import /etc/pki/rpm-gpg/RPM-GPG-KEY-EPEL-7
$ export CEPH_DEPLOY_REPO_URL=http://mirrors.163.com/ceph/rpm-jewel/el7
$ export CEPH_DEPLOY_GPG_URL=http://mirrors.163.com/ceph/keys/release.asc
$ sudo yum clean all
$ sudo yum makecache
$ sudo yum update -y
```

### 安装 ceph-deploy

```shell
$ sudo yum install python-devel -y
$ sudo yum install python-pip -y
$ ceph-deploy --version
$ sudo pip install --upgrade ceph-deploy -i https://pypi.douban.com/simple/
$ ceph-deploy --version
```

### 创建 Monitor

```shell
$ mkdir cluster
$ cd cluster/
$ ceph-deploy new public agent1 agent2
[ceph_deploy.conf][DEBUG ] found configuration file at: /home/cephuser/.cephdeploy.conf
[ceph_deploy.cli][INFO  ] Invoked (1.5.38): /bin/ceph-deploy new public
[ceph_deploy.cli][INFO  ] ceph-deploy options:
[ceph_deploy.cli][INFO  ]  username                      : None
[ceph_deploy.cli][INFO  ]  func                          : <function new at 0x1c29578>
[ceph_deploy.cli][INFO  ]  verbose                       : False
[ceph_deploy.cli][INFO  ]  overwrite_conf                : False
[ceph_deploy.cli][INFO  ]  quiet                         : False
[ceph_deploy.cli][INFO  ]  cd_conf                       : <ceph_deploy.conf.cephdeploy.Conf instance at 0x1c97758>
[ceph_deploy.cli][INFO  ]  cluster                       : ceph
[ceph_deploy.cli][INFO  ]  ssh_copykey                   : True
[ceph_deploy.cli][INFO  ]  mon                           : ['public']
[ceph_deploy.cli][INFO  ]  public_network                : None
[ceph_deploy.cli][INFO  ]  ceph_conf                     : None
[ceph_deploy.cli][INFO  ]  cluster_network               : None
[ceph_deploy.cli][INFO  ]  default_release               : False
[ceph_deploy.cli][INFO  ]  fsid                          : None
[ceph_deploy.new][DEBUG ] Creating new cluster named ceph
[ceph_deploy.new][INFO  ] making sure passwordless SSH succeeds
[public][DEBUG ] connection detected need for sudo
[public][DEBUG ] connected to host: public
[public][DEBUG ] detect platform information from remote host
[public][DEBUG ] detect machine type
[public][DEBUG ] find the location of an executable
[public][INFO  ] Running command: sudo /usr/sbin/ip link show
[public][INFO  ] Running command: sudo /usr/sbin/ip addr show
[public][DEBUG ] IP addresses found: [u'172.17.0.1', u'10.10.0.61']
[ceph_deploy.new][DEBUG ] Resolving host public
[ceph_deploy.new][DEBUG ] Monitor public at 10.10.0.61
[ceph_deploy.new][DEBUG ] Monitor initial members are ['public']
[ceph_deploy.new][DEBUG ] Monitor addrs are ['10.10.0.61']
[ceph_deploy.new][DEBUG ] Creating a random mon key...
[ceph_deploy.new][DEBUG ] Writing monitor keyring to ceph.mon.keyring...
[ceph_deploy.new][DEBUG ] Writing initial config to ceph.conf...
$ vi ceph.conf
public network = 10.10.0.0/16
osd pool default size = 2
```

## 安装 ceph

```shell
# public主机操作
$ ceph-deploy install public agent1 agent2
```

## 安装 ceph-mon(public)

```shell
$ ceph-deploy mon create-initial
$ ceph-deploy --overwrite-conf mon create-initial	# 如提示ceph.conf已存在的情况
$ ceph-deploy gatherkeys public		# 去掉不操作
```

## 添加 osd(public)

### 分区方式

#### 查看分区信息

```shell
$ ceph-deploy disk list agent1 agent2
[ceph_deploy.conf][DEBUG ] found configuration file at: /home/cephuser/.cephdeploy.conf
[ceph_deploy.cli][INFO  ] Invoked (1.5.38): /bin/ceph-deploy disk list agent1 agent2
[ceph_deploy.cli][INFO  ] ceph-deploy options:
[ceph_deploy.cli][INFO  ]  username                      : None
[ceph_deploy.cli][INFO  ]  verbose                       : False
[ceph_deploy.cli][INFO  ]  overwrite_conf                : False
[ceph_deploy.cli][INFO  ]  subcommand                    : list
[ceph_deploy.cli][INFO  ]  quiet                         : False
[ceph_deploy.cli][INFO  ]  cd_conf                       : <ceph_deploy.conf.cephdeploy.Conf instance at 0xe37fc8>
[ceph_deploy.cli][INFO  ]  cluster                       : ceph
[ceph_deploy.cli][INFO  ]  func                          : <function disk at 0xe2cf50>
[ceph_deploy.cli][INFO  ]  ceph_conf                     : None
[ceph_deploy.cli][INFO  ]  default_release               : False
[ceph_deploy.cli][INFO  ]  disk                          : [('agent1', None, None), ('agent2', None, None)]
[agent1][DEBUG ] connection detected need for sudo
[agent1][DEBUG ] connected to host: agent1
[agent1][DEBUG ] detect platform information from remote host
[agent1][DEBUG ] detect machine type
[agent1][DEBUG ] find the location of an executable
[ceph_deploy.osd][INFO  ] Distro info: CentOS Linux 7.4.1708 Core
[ceph_deploy.osd][DEBUG ] Listing disks on agent1...
[agent1][DEBUG ] find the location of an executable
[agent1][INFO  ] Running command: sudo /usr/sbin/ceph-disk list
[agent1][DEBUG ] /dev/dm-0 other, xfs, mounted on /
[agent1][DEBUG ] /dev/dm-1 swap, swap
[agent1][DEBUG ] /dev/dm-2 other, xfs, mounted on /data
[agent1][DEBUG ] /dev/sda :
[agent1][DEBUG ]  /dev/sda2 other, LVM2_member
[agent1][DEBUG ]  /dev/sda1 other, xfs, mounted on /boot
[agent1][DEBUG ] /dev/sdb other, xfs
[agent1][DEBUG ] /dev/sr0 other, unknown
[agent2][DEBUG ] connection detected need for sudo
[agent2][DEBUG ] connected to host: agent2
[agent2][DEBUG ] detect platform information from remote host
[agent2][DEBUG ] detect machine type
[agent2][DEBUG ] find the location of an executable
[ceph_deploy.osd][INFO  ] Distro info: CentOS Linux 7.4.1708 Core
[ceph_deploy.osd][DEBUG ] Listing disks on agent2...
[agent2][DEBUG ] find the location of an executable
[agent2][INFO  ] Running command: sudo /usr/sbin/ceph-disk list
[agent2][DEBUG ] /dev/dm-0 other, xfs, mounted on /
[agent2][DEBUG ] /dev/dm-1 swap, swap
[agent2][DEBUG ] /dev/dm-2 other, xfs, mounted on /data
[agent2][DEBUG ] /dev/sda :
[agent2][DEBUG ]  /dev/sda2 other, LVM2_member
[agent2][DEBUG ]  /dev/sda1 other, xfs, mounted on /boot
[agent2][DEBUG ] /dev/sdb other, xfs
[agent2][DEBUG ] /dev/sr0 other, unknown
```

#### 删除分区信息

```shell
$ ceph-deploy disk zap agent1:/dev/sdb agent2:/dev/sdb
[ceph_deploy.conf][DEBUG ] found configuration file at: /home/cephuser/.cephdeploy.conf
[ceph_deploy.cli][INFO  ] Invoked (1.5.38): /bin/ceph-deploy disk zap agent1:/dev/sdb agent2:/dev/sdb
[ceph_deploy.cli][INFO  ] ceph-deploy options:
[ceph_deploy.cli][INFO  ]  username                      : None
[ceph_deploy.cli][INFO  ]  verbose                       : False
[ceph_deploy.cli][INFO  ]  overwrite_conf                : False
[ceph_deploy.cli][INFO  ]  subcommand                    : zap
[ceph_deploy.cli][INFO  ]  quiet                         : False
[ceph_deploy.cli][INFO  ]  cd_conf                       : <ceph_deploy.conf.cephdeploy.Conf instance at 0x16c2fc8>
[ceph_deploy.cli][INFO  ]  cluster                       : ceph
[ceph_deploy.cli][INFO  ]  func                          : <function disk at 0x16b7f50>
[ceph_deploy.cli][INFO  ]  ceph_conf                     : None
[ceph_deploy.cli][INFO  ]  default_release               : False
[ceph_deploy.cli][INFO  ]  disk                          : [('agent1', '/dev/sdb', None), ('agent2', '/dev/sdb', None)]
[ceph_deploy.osd][DEBUG ] zapping /dev/sdb on agent1
[agent1][DEBUG ] connection detected need for sudo
[agent1][DEBUG ] connected to host: agent1
[agent1][DEBUG ] detect platform information from remote host
[agent1][DEBUG ] detect machine type
[agent1][DEBUG ] find the location of an executable
[ceph_deploy.osd][INFO  ] Distro info: CentOS Linux 7.4.1708 Core
[agent1][DEBUG ] zeroing last few blocks of device
[agent1][DEBUG ] find the location of an executable
[agent1][INFO  ] Running command: sudo /usr/sbin/ceph-disk zap /dev/sdb
[agent1][DEBUG ] Creating new GPT entries.
[agent1][DEBUG ] GPT data structures destroyed! You may now partition the disk using fdisk or
[agent1][DEBUG ] other utilities.
[agent1][DEBUG ] Creating new GPT entries.
[agent1][DEBUG ] The operation has completed successfully.
[ceph_deploy.osd][DEBUG ] zapping /dev/sdb on agent2
[agent2][DEBUG ] connection detected need for sudo
[agent2][DEBUG ] connected to host: agent2
[agent2][DEBUG ] detect platform information from remote host
[agent2][DEBUG ] detect machine type
[agent2][DEBUG ] find the location of an executable
[ceph_deploy.osd][INFO  ] Distro info: CentOS Linux 7.4.1708 Core
[agent2][DEBUG ] zeroing last few blocks of device
[agent2][DEBUG ] find the location of an executable
[agent2][INFO  ] Running command: sudo /usr/sbin/ceph-disk zap /dev/sdb
[agent2][DEBUG ] Creating new GPT entries.
[agent2][DEBUG ] GPT data structures destroyed! You may now partition the disk using fdisk or
[agent2][DEBUG ] other utilities.
[agent2][DEBUG ] Creating new GPT entries.
[agent2][DEBUG ] The operation has completed successfully.
```

#### 预分配及激活 OSD

```shell
$ ceph-deploy osd prepare agent1:/dev/sdb agent2:/dev/sdb
$ ceph-deploy osd activate agent1:/dev/sdb1 agent2:/dev/sdb1
$ ceph-deploy disk list agent1 agent2
[agent1][DEBUG ] find the location of an executable
[agent1][INFO  ] Running command: sudo /usr/sbin/ceph-disk list
[agent1][DEBUG ] /dev/dm-0 other, xfs, mounted on /
[agent1][DEBUG ] /dev/dm-1 swap, swap
[agent1][DEBUG ] /dev/dm-2 other, xfs, mounted on /data
[agent1][DEBUG ] /dev/sda :
[agent1][DEBUG ]  /dev/sda2 other, LVM2_member
[agent1][DEBUG ]  /dev/sda1 other, xfs, mounted on /boot
[agent1][DEBUG ] /dev/sdb :
[agent1][DEBUG ]  /dev/sdb2 ceph journal, for /dev/sdb1
[agent1][DEBUG ]  /dev/sdb1 ceph data, active, cluster ceph, osd.0, journal /dev/sdb2
[agent1][DEBUG ] /dev/sr0 other, unknown
```

#### 检查 agent1 和 agent2 的分区

```shell
$ fdisk -l /dev/sdb
WARNING: fdisk GPT support is currently new, and therefore in an experimental phase. Use at your own discretion.

Disk /dev/sdb: 128.8 GB, 128849018880 bytes, 251658240 sectors
Units = sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk label type: gpt
Disk identifier: EE071D06-B310-490F-B0A0-C7E28CEF30E9


#         Start          End    Size  Type            Name
 1     10487808    251658206    115G  unknown         ceph data
 2         2048     10487807      5G  unknown         ceph journal
```

### 目录方式

#### 创建目录

```shell
$ ssh agent1
$ sudo mkdir /ceph/osd1
$ cd /ceph/
$ sudo chown -R ceph.ceph osd1/
$ ssh agent2
$ sudo mkdir /ceph/osd1
$ cd /ceph/
$ sudo chown -R ceph.ceph osd1/
```

#### 初始化 osd

```shell
$ ceph-deploy osd prepare agent1:/ceph/osd1 agent2:/ceph/osd1
```

#### 激活 osd

```shell
$ ceph-deploy osd activate agent1:/ceph/osd1 agent2:/ceph/osd1
```

## 配置管理 key(all)

```shell
$ ceph-deploy admin public agent1 agent2

# all nodes with cephuser
$ sudo chmod 644 /etc/ceph/ceph.client.admin.keyring
```

## 测试安装

```shell
# public
$ ceph health
HEALTH_OK
$ ceph -s
    cluster c41913f8-9437-4454-a592-ff4b932ddee2
     health HEALTH_OK
     monmap e1: 1 mons at {public=10.10.0.61:6789/0}
            election epoch 3, quorum 0 public
     osdmap e9: 2 osds: 2 up, 2 in
            flags sortbitwise,require_jewel_osds
      pgmap v17: 64 pgs, 1 pools, 0 bytes data, 0 objects
            68556 kB used, 229 GB / 229 GB avail
                  64 active+clean
```

## 卸载重装

```shell
$ ceph-deploy purge {ceph-node} [{ceph-node}]
$ ceph-deploy purge public agent1 agent2
$ ceph-deploy forgetkeys
$ ceph-deploy purgedata public agent1 agent2
```

# Rancher 安装

## Rancher 安装

### 基础环境配置

```shell
$ systemctl disable NetworkManager.service
$ vi /etc/sysconfig/network-scripts/ifcfg-ens32		# 删除DNS，所有网卡均设置PEERDNS=no
$ vi /etc/hostname 		# 修改hostname
$ vi /etc/hosts			# 添加hosts
$ cat /etc/resolv.conf	# 确认域名
$ cat /etc/sysconfig/network	# 多IP地址配置，网关丢失，可在这里设置
GATEWAY=172.23.2.253

```

### docker 安装

```shell
$ yum -y remove docker docker-common container-selinux
$ curl https://releases.rancher.com/install-docker/17.06.sh | sh
$ systemctl start docker.service && systemctl enable docker.service

# step 1: 安装必要的一些系统工具
$ sudo yum install -y yum-utils device-mapper-persistent-data lvm2
# Step 2: 添加软件源信息
$ sudo yum-config-manager --add-repo http://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo
# Step 3: 更新并安装 Docker-CE
$ sudo yum makecache fast
$ sudo yum -y install docker-ce
# Step 4: 开启Docker服务
$ sudo service docker start

# 国内源安装
$ curl -fsSL https://mirrors.ustc.edu.cn/docker-ce/linux/ubuntu/gpg | sudo apt-key add -
$ sudo add-apt-repository "deb [arch=amd64] https://mirrors.ustc.edu.cn/docker-ce/linux/ubuntu \
$(lsb_release -cs) stable"

$ sudo apt update
$ sudo apt install docker-ce

```

### docker 远程配置

```shell
$ vim /usr/lib/systemd/system/docker.service
[Service]
Type=notify
ExecStart=/usr/bin/dockerd -H fd:// `-H 0.0.0.0:5555` --containerd=/run/containerd/containerd.sock
$ systemctl daemon-reload
$ systemctl start docker.service
$ netstat -antp | grep 5555

# 访问

$ docker -H 10.0.0.2:5555 ps
```

### docker 镜像目录修改

```shell
$ systemctl stop docker.service
$ mv /var/lib/docker /data/docker
$ ln -s /data/docker /var/lib/docker
$ systemctl start docker.service
```

### rancher 安装(public)

```shell
$ docker run -d -v /data/mysql:/var/lib/mysql --restart=unless-stopped -p 80:8080 rancher/server
```

### rancher Agent 安装

```shell
$ docker run --rm --privileged -v /var/run/docker.sock:/var/run/docker.sock -v /var/lib/rancher:/var/lib/rancher rancher/agent:v1.2.6 http://10.10.0.61/v1/scripts/31357A3C458DA4E0F019:1483142400000:oGJgoB6VuWO9vlLaa3uhBANZvzE

# 指定hosts安装
$ sudo docker run --rm --privileged --add-host="public:172.22.1.1" -v /var/run/docker.sock:/var/run/docker.sock -v /var/lib/rancher:/var/lib/rancher rancher/agent:v1.2.6 http://public/v1/scripts/E35F6B17DDF70B002DA8:1483142400000:GnfFgjy89NqGsY9JBtpZ9o8zVhY

```

## RDB 驱动安装

> 系统管理-系统配置-添加应用商店
>
> 名称：Ceph
> 地址：https://github.com/niusmallnan/rancher-rbd-catalog.git
> 分支：master

```shell
$ vi /etc/rc.local
/usr/sbin/modprobe rbd
```

## Rancher 命令行安装

```shell
$ tar zxvf rancher-compose-linux-amd64-v0.12.5.tar.gz
$ tar zxvf rancher-linux-amd64-v0.6.4.tar.gz
$ cp rancher-v0.6.4/rancher /usr/local/bin/
$ cp rancher-compose-v0.12.5/rancher-compose /usr/local/bin/
$ rancher config
URL []: http://10.10.0.51:8080/
Access Key []: EC8A5D44EA65E6B73D97
Secret Key []: NGyZhrLj1ECVpU7jxJc3xaVEieLQZ6w6CzGxYpyB
$ cat .rancher/cli.json
{"accessKey":"EC8A5D44EA65E6B73D97","secretKey":"NGyZhrLj1ECVpU7jxJc3xaVEieLQZ6w6CzGxYpyB","url":"http://10.10.0.51:8080/v2-beta/schemas","environment":"1a5"}
$ rancher config --print
{"accessKey":"EC8A5D44EA65E6B73D97","secretKey":"NGyZhrLj1ECVpU7jxJc3xaVEieLQZ6w6CzGxYpyB","url":"http://10.10.0.51:8080/v2-beta/schemas","environment":"1a5","path":"/root/.rancher/cli.json"}
```

> Access Key (用户名)
> EC8A5D44EA65E6B73D97
> Secret Key (密码)
> NGyZhrLj1ECVpU7jxJc3xaVEieLQZ6w6CzGxYpyB

## Rancher yaml 文件定义

### docker-compose.yml

```yaml
version: "2"
services:
  nginx:
    ports:
      - 8004:80/tcp
    labels:
      io.rancher.container.pull_image: always
    tty: true
    stdin_open: true
    image: nginx:latest
  gunicorn:
    labels:
      io.rancher.container.pull_image: always
    tty: true
    stdin_open: true
    links:
      - nginx:nginx
      - syslog:syslog
    image: elidaian/edsudoku-gunicorn
  syslog:
    labels:
      io.rancher.container.pull_image: always
    tty: true
    stdin_open: true
    image: balabit/syslog-ng:latest
```

### rancher-compose.yml

```yaml
version: "2"
services:
  nginx:
    scale: 1
  gunicorn:
    scale: 2
  syslog:
    scale: 1
```

### 启动服务

```shell
$ rancher up -d -s order
$ rancher stacks ls
ID        NAME       STATE      CATALOG   SERVICES   SYSTEM    DETAIL
1st6      kelvin     degraded             3          false
1st8      kong       healthy              4          false
1st9      zouyu      degraded             2          false
1st10     registry   healthy              1          false
1st13     Default    healthy              0          false
1st14     order      healthy              3          false
$ rancher rm 1st14
1st14
$ rancher stacks ls
ID        NAME       STATE      CATALOG   SERVICES   SYSTEM    DETAIL
1st6      kelvin     degraded             3          false
1st8      kong       healthy              4          false
1st9      zouyu      degraded             2          false
1st10     registry   healthy              1          false
1st13     Default    healthy              0          false
```

# Rancher 升级

```shell
$ docker ps -a
CONTAINER ID        IMAGE               COMMAND                  CREATED             STATUS              PORTS                            NAMES
431c5806adcc        breezes             "supervisord"            2 months ago        Up 3 days                                            breezes
afab9abe4a71        registry            "/entrypoint.sh /e..."   2 months ago        Up 3 days           0.0.0.0:5000->5000/tcp           registry
115ebb62661e        rancher/server      "/usr/bin/entry /u..."   2 months ago        Up 3 days           3306/tcp, 0.0.0.0:80->8080/tcp   dazzling_brown
$ docker stop 115ebb62661e
$ cd /data/
$ cp -rfp mysql/ mysqlbak_20180105
$ docker pull rancher/server:latest
$ docker run -d -v /data/mysql:/var/lib/mysql --restart=unless-stopped -p 80:8080 rancher/server
5cad33b9191e77610175fa7d3f1c6748cc2f8d829431b1711c137c6ee709fa42
$ docker ps -a
CONTAINER ID        IMAGE               COMMAND                  CREATED             STATUS                     PORTS                            NAMES
5cad33b9191e        rancher/server      "/usr/bin/entry /u..."   5 seconds ago       Up 3 seconds               3306/tcp, 0.0.0.0:80->8080/tcp   eager_nightingale
431c5806adcc        breezes             "supervisord"            2 months ago        Up 3 days                                                   breezes
afab9abe4a71        registry            "/entrypoint.sh /e..."   2 months ago        Up 3 days                  0.0.0.0:5000->5000/tcp           registry
115ebb62661e        9a70784067b7        "/usr/bin/entry /u..."   2 months ago        Exited (0) 7 minutes ago                                    dazzling_brown
$ docker rm -f 115ebb62661e
```

# 私有仓库搭建

## 仓库搭建

```shell
$ curl https://releases.rancher.com/install-docker/17.06.sh | sh
$ docker run -d -p 5000:5000 -v /data/registry:/var/lib/registry --name registry --restart='always' registry
$ curl http://registry.registry:5000/v2/		# 测试仓库
{}
$ curl -XGET http://registry.registry:5000/v2/_catalog

# 支持http方式提交
$ vi /etc/docker/daemon.json
{
"registry-mirrors": ["https://registry.docker-cn.com"],
"insecure-registries":["registry.registry:5000"]
}
$ service docker restart
```

## Web 管理界面

```shell
$ yum install -y git
$ yum install -y gcc gcc-c++ python-devel
$ git clone https://github.com/staugur/Breezes
$ cat Dockerfile

FROM python:2

MAINTAINER Mr.tao staugur@saintic.com

RUN apt-get -yqq update && apt-get install -yqq wget subversion supervisor && apt-get clean

RUN ln -sf /usr/share/zoneinfo/Asia/Shanghai  /etc/localtime

ADD src /Breezes

ADD misc/supervisord.conf /etc/supervisord.conf

ADD requirements.txt /tmp

WORKDIR /Breezes

RUN pip install --timeout 30 --index https://pypi.douban.com/simple/ -r /tmp/requirements.txt

EXPOSE 10210

ENTRYPOINT ["supervisord"]

$ docker build -t breezes .
$ docker run -d --name breezes --net="host" --restart='always' -p 800:10210 breezes
$ docker tag breezes registry.registry:5000/breezes
$ docker push registry.registry:5000/breezes
$ wget http://10.10.0.53:800/ui/
```

## 私有镜像操作

```shell
# 使用代理build
$ docker build --build-arg http_proxy=http://10.10.68.2:1080 -t registry.registry:5000/nginx3:v1 .
$ docker build -t registry.registry:5000/nginx:v0.1 .
$ docker push registry.registry:5000/nginx
$ docker tag registry.registry:5000/nginx:v0.1 registry.registry:5000/nginx:latest
$ docker push registry.registry:5000/nginx:latest

$ curl http://registry.registry:5000/v2/_catalog
{"repositories":["nginx"]}
$ docker build -t registry.registry:5000/nginx:v1.13 -t registry.registry:5000/nginx:latest .
```

## docker-compose 使用

```shell
$ cat docker-compose.yml
version: '2'
services:
  python:
    image: python
    command: /bin/sh /usr/src/app/init.sh
    ports:
      - "9000:8009"
    volumes:
      - ./:/usr/src/app
$ docker-compose up -d
```

# Kong 管理 api

## 基本操作

### 添加操作

```shell
$ curl -i -X POST --url http://localhost:8001/apis/ --data 'name=dm-api' --data 'hosts=dm.test.com' --data 'upstream_url=http://cp2nginx.zouyu'

$ curl -X POST http://localhost:8001/apis \
  -d "name=test-zouyu" \
  -d "hosts=zouyu.test.com" \
  -d "https_only=true" \
  -d "uris=/api/charge" \
  -d "upstream_url=http://cp2xcxapi.zouyu:8000"
```

### 更新操作

```shell
$ curl -X PATCH http://localhost:8001/apis/test-zouyu \
  -d "name=test-zouyu" \
  -d "hosts=zouyu.test.com" \
  -d "https_only=true" \
  -d "uris=/api/charge" \
  -d "upstream_url=http://cp2xcxapi.zouyu:8000"
```

### 查看操作

```shell
$ curl -i -X GET -url http://localhost:8001/apis/
$ curl -X GET http://localhost:8001/apis/test-zouyu
```

### 删除操作

```shell
$ curl -i -X DELETE --url http://localhost:8001/apis/dm-api
HTTP/1.1 204 No Content
Date: Mon, 23 Oct 2017 07:57:43 GMT
Connection: keep-alive
Access-Control-Allow-Origin: *
Server: kong/0.11.0
```

### 管理 upstream

```shell
# https://docs.konghq.com/1.3.x/loadbalancing/
# create an upstream
$ curl -X POST http://kong:8001/upstreams \
    --data "name=address.v1.service"

# add two targets to the upstream
$ curl -X POST http://kong:8001/upstreams/address.v1.service/targets \
    --data "target=192.168.34.15:80"
    --data "weight=100"
$ curl -X POST http://kong:8001/upstreams/address.v1.service/targets \
    --data "target=192.168.34.16:80"
    --data "weight=50"

# create a Service targeting the Blue upstream
$ curl -X POST http://kong:8001/services/ \
    --data "name=address-service" \
    --data "host=address.v1.service" \
    --data "path=/address"

# finally, add a Route as an entry-point into the Service
$ curl -X POST http://kong:8001/services/address-service/routes/ \
    --data "hosts[]=address.mydomain.com"
```

### 测试操作

```shell
# 测试
$ curl -i -X GET --url http://localhost:8000/ --header 'Host: dm.test.com'

# 1.修改hosts 2.浏览器使用dm.test.com:8000端口访问
# 默认http使用8000端口访问，https使用8443端口

$ curl -X GET https://zouyu.test.com:8443/api/charge -k
{"msg": "页面不存在", "total": 0, "code": 1, "data": []}
```

## 证书操作

### 查看操作

```shell
$ curl -i -X GET --url http://localhost:8001/certificates/
```

### 添加操作

```shell
$ curl -X POST http://localhost:8001/certificates \
  -d "cert=`cat /opt/fullchain.pem`" \
  -d "key=`cat /opt/privkey.pem`" \
  -d "snis=test.com,zouyu.test.com"
```

### 更新操作

```shell
$ curl -i -X PATCH http://localhost:8001/certificates/zouyu.test.com \
  -d "cert=`cat /opt/fullchain.pem`" \
  -d "key=`cat /opt/privkey.pem`"
```

## HTTPS 示例

### 生成测试证书

```shell
# Let's create the private server key
openssl genrsa -des3 -out server.key 2048

# Now we create a certificate signing request
openssl req -new -key server.key -out server.csr -sha256

# Remove the passphrase
cp server.key server.key.org
openssl rsa -in server.key.org -out server.key

# Signing the SSL certificate
openssl x509 -req -in server.csr -signkey server.key -out server.crt -sha256
```

### 添加接口信息

```shell
$ curl -X POST http://localhost:8001/certificates \
  -F "cert=@fullchain.pem" \
  -F "key=@privkey.pem" \
  -F "snis=yuchou87.com,www.yuchou87.com"

$ curl -X POST http://localhost:8001/apis \
  -d "name=yuchou87" \
  -d "hosts=www.yuchou87.com" \
  -d "uris=/index"\
  -d "https_only=true" \
  -d "upstream_url=http://gtest.test:8000"
```

### 测试接口

```shell
$ curl -i -k -v https://www.yuchou87.com:8443/index -H "Host: www.yuchou87.com"
* About to connect() to www.yuchou87.com port 8443 (#0)
*   Trying 10.10.0.62...
* Connected to www.yuchou87.com (10.10.0.62) port 8443 (#0)
* Initializing NSS with certpath: sql:/etc/pki/nssdb
* skipping SSL peer certificate verification
* SSL connection using TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384
* Server certificate:
* 	subject: CN=yuchou87.com
* 	start date: Sep 25 02:15:00 2017 GMT
* 	expire date: Dec 24 02:15:00 2017 GMT
* 	common name: yuchou87.com
* 	issuer: CN=Let's Encrypt Authority X3,O=Let's Encrypt,C=US
> GET /index HTTP/1.1
> User-Agent: curl/7.29.0
> Accept: */*
> Host: www.yuchou87.com
>
< HTTP/1.1 200 OK
HTTP/1.1 200 OK
```

# Rancher 常用命令

## 常用操作

### 查看工作环境

```shell
$ rancher env ls
ID        NAME      ORCHESTRATION   STATE     CREATED
1a5       Default   cattle          active    2017-09-06T01:37:38Z
```

### 查看工作主机

```shell
$ rancher hosts

ID        HOSTNAME   STATE     CONTAINERS   IP           LABELS    DETAIL

1h2       server53   active    11           10.10.0.53

1h3       server52   active    17           10.10.0.52
```

### 查看所有服务

```shell
$ rancher ps -a

ID        TYPE      NAME                       IMAGE                 STATE          SCALE     SYSTEM    ENDPOINTS   DETAIL

1s18      service   kong/kong-database         cassandra:latest      healthy        1/1       false

1s19      service   kong/cassandra-migration   kong:latest           started-once   1/1       false

1s20      service   kong/kong                  kong:latest           healthy        1/1       false

1s23      service   kelvin/nginx8988           nginx:latest          healthy        1/1       false

1s26      service   kong/kong-dashboard        pgbi/kong-dashboard   healthy        1/1       false

1s27      service   zouyu/test                 ubuntu:14.04.3        inactive       1/1       false

1s28      service   kelvin/nginx8987           nginx:latest          healthy        1/1       false

1s38      service   zouyu/nginx8004            nginx                 healthy        1/1       false

1s39      service   registry/registry          registry:2            healthy        1/1       false
```

### 查看所有容器

```shell
$ rancher ps -c

ID        NAME                    IMAGE                  STATE     HOST      IP              DOCKER         DETAIL

1i10      rancher-agent           rancher/agent:v1.2.6   running   1h2                       6d0a385b1a71

1i1226    rancher-agent           rancher/agent:v1.2.6   running   1h3                       25bd45aaa8a0

1i1236    kong-kong-database-1    cassandra:latest       running   1h3       10.42.202.96    54e9f30c5993

1i1237    kong-kong-1             kong:latest            running   1h3       10.42.177.160   54bdc439457d

1i1241    kong-kong-dashboard-1   pgbi/kong-dashboard    running   1h3       10.42.16.66     92da2ef27167

1i1289    kelvin-nginx8988-1      nginx:latest           running   1h3       10.42.170.157   2a63bad8d43d

1i1290    zouyu-nginx8004-1       nginx                  running   1h3       10.42.67.254    a7efe4bffd34

1i1291    kelvin-nginx8987-1      nginx:latest           running   1h3       10.42.205.79    602eb8166aa8

1i1298    registry-registry-1     registry:2             healthy   1h2       10.42.176.105   4bba309ccb1d

1i1300    c7                      centos                 running   1h3       10.42.22.50     392e1e35ae0d
```

### 查看指定服务的容器

```shell
$ rancher ps 1s5

ID        NAME                                 IMAGE                            STATE     HOST      IP        DOCKER         DETAIL

1i1223    network-services-network-manager-1   rancher/network-manager:v0.7.8   running   1h3                 97194bd338b5

1i1295    network-services-network-manager-2   rancher/network-manager:v0.7.8   running   1h2                 cdd786fe6583
```

### 查看服务或容器 logs

```shell
$ rancher logs --tail 50 1i10
$ rancher logs -f <stackName>/<serviceName>
```

### 重启容器或主机

```shell
# Restart by ID of service, container, host
$ rancher restart <ID>
# Restart by name of service, container, host
$ rancher restart <stackName>/<serviceName>
```

### 启动容器或主机

```shell
# Start by ID of service, container, host
$ rancher start <ID>
# Start by name of service, container, host
$ rancher start <stackName>/<serviceName>
```

### 停止容器/服务

```shell
# Stop by ID of service, container, host
$ rancher stop <ID>
# Stop by name of service, container, host
$ rancher stop <stackName>/<serviceName>
```

### 删除容器/服务

```shell
$ rancher rm <ID>
```

### 查看/创建 stack

```shell
#List all stacks
$ rancher stacks ls
ID        NAME        STATE      CATALOG                           SYSTEM    DETAIL
1e1       zookeeper   healthy    catalog://community:zookeeper:1   false
1e2       Default     degraded                                     false
1e3       App1        healthy                                      false

# List only stack IDs
$ rancher stacks ls -q
1e1
1e2
1e3

# Create an empty stack
$ rancher stacks create NewStack -e

# Create a stack from a docker-compose and rancher-compose files
# Also, start the stack upon creation
$ rancher stacks create NewStack -f dc.yml -r rc.yml --start
```

### 启动 stack

```shell
# Add in -d at the end to not block and log
$ rancher up -s <stackName> -d
```

## catalog 操作

### ls

```shell
# Lists all catalog templates
$ rancher catalog ls

# Lists all catalog templates in an environment that is running kubernetes
$ rancher --env k8sEnv catalog ls

# Lists the catalog templates that are system templates
$ rancher catalog ls --system
```

### install

```shell
# Install a catalog
$ rancher catalog install library/route53:v0.6.0-rancher1 --name route53

# Install a catalog and label it as a system template
$ rancher catalog install library/route53:v0.6.0-rancher1 --name route53 --system
```

## config 操作

```shell
$ rancher config
URL []: http://<server_ip>:8080
Access Key []: <accessKey_of_account_api_key>
Secret Key []:  <secretKey_of_account_api_key>
# If there are more than one environment,
# you will be asked to select which environment to work with
Environments:
[1] Default(1a5)
[2] k8s(1a10)
Select: 1
INFO[0017] Saving config to /Users/<username>/.rancher/cli.json

# Clear out the existing Rancher configuration
$ rancher config --print
```

## docker 操作

```shell
$ rancher --host 1h1 docker ps
```

## environment 操作

### ls

```shell
$ rancher env ls
ID        NAME      ORCHESTRATION   STATE     CREATED
1a5       Default   Cattle          active    2016-08-15T19:20:46Z
1a6       k8sEnv    Kubernetes      active    2016-08-17T03:25:04Z

# List only the IDs of the environments
$ rancher env ls -q
1a5
1a6
```

### create

```shell
# Create a environement
$ rancher env create newCattleEnv

# Create a kubernetes environment
$ rancher env create -t kubernetes newk8sEnv
```

### rm

```shell
# Remove environment by name
$ rancher env rm newk8sEnv

# Remove environment by ID
$ rancher env rm 1a20
```

## exec 操作

```shell
# Exec into a container
$ rancher exec -i -t 1i10
```

## export 操作

```shell
# Provide the docker-compose.yml and rancher-compose.yml for
# all services in a stack as a tar archive
$ rancher export mystack > files.tar
$ rancher export -f files.tar mystack
```

## host 操作

```shell
$ rancher hosts ls
ID        HOSTNAME      STATE     IP
1h1       host-1        active    111.222.333.444
1h2       host-3        active    111.222.333.555
1h3       host-2        active    111.222.333.666
1h4       host-4        active    111.222.333.777
1h5       host-5        active    111.222.333.888
1h6       host-6        active    111.222.333.999
# Only display the host IDs
$ rancher hosts ls -q
1h1
1h2
1h3
1h4
1h5
1h6
```

## logs 操作

```shell
# Get the logs for the last 50 lines using container ID
$ rancher logs --tail 50 <ID>

# Tail the logs using container name
$ rancher logs -f <stackName>/<serviceName>
```

## ps 操作

```shell
# List all the services
$ rancher ps
ID        TYPE      NAME           IMAGE     STATE        SCALE     ENDPOINTS   DETAIL
1s1       service   Default/blog   ghost     activating   3                     Waiting for [instance:Default_blog_3]. Instance status: Storage : Downloading

# List all the containers instead of services
$ rancher ps -c
ID        NAME             IMAGE                           STATE     HOST      DETAIL
1i1       Default_blog_1   ghost                           running   1h1
1i2       Default_blog_2   ghost                           running   1h2
1i3       Default_blog_3   ghost                           running   1h3
```

### RESTART 操作

```shell
# Restart by ID of service, container, host
$ rancher restart <ID>

# Restart by name of service, container, host
$ rancher restart <stackName>/<serviceName>
```

## rm 操作

```shell
$ rancher rm <ID>
```

## run 操作

```shell
$ rancher run --name App2/app nginx
# CLI returns the service ID of the newly created service
1s3
$ rancher -i -t --name serviceA ubuntu:14.04.3
1s4
$ rancher -p 2368:2368 --name blog ghost
1s5
```

## scale 操作

```shell
$ rancher scale <stackName>/<serviceName>=5 <serviceID>=3
```

## volume 操作

```shell
$ rancher volumes ls
ID        NAME                       STATE      DRIVER        DETAIL
1v1                                  active
1v2                                  active
1v3                                  detached
1v4                                  active
1v5                                  detached
1v6                                  detached
1v7       rancher-agent-state        active     local

$ rancher volumes rm <VOLUME_ID>

# Create a new volume in the Rancher NFS driver
$ rancher volume create NewVolume --driver rancher-nfs
```

## inspect 操作

```shell
# Inspect by ID of service, container, host
$ rancher inspect <ID>

# Inspect by name of service, container, host
$ rancher inspect <stackName>/<serviceName>
```

## wait 操作

```shell
$ rancher start 1i1
$ rancher wait 1i1
```

# 参考资料

> ceph 安装:https://www.howtoforge.com/tutorial/how-to-build-a-ceph-cluster-on-centos-7/#adding-osds-to-the-cluster
