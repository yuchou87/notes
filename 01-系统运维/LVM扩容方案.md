# LVM扩容方案

## 测试数据

```shell
$  dd if=/dev/zero bs=1G count=10 of=/data/testfile 
10+0 records in
10+0 records out
10737418240 bytes (11 GB) copied, 9.1892 s, 1.2 GB/s
```

## LVM扩容

### 新增硬盘修改为LVM(8e)

```shell
$ fdisk /dev/sda

Command (m for help): n
Partition type:
   p   primary (0 primary, 0 extended, 4 free)
   e   extended
Select (default p): 
Using default response p
Partition number (1-4, default 1): 
First sector (2048-1951170559, default 2048): 
Using default value 2048
Last sector, +sectors or +size{K,M,G} (2048-1951170559, default 1951170559): 
Using default value 1951170559
Partition 1 of type Linux and of size 930.4 GiB is set

Command (m for help): t
Selected partition 1
Hex code (type L to list all codes): 8e
Changed type of partition 'Linux' to 'Linux LVM'

Command (m for help): p

Disk /dev/sda: 999.0 GB, 998999326720 bytes, 1951170560 sectors
Units = sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk label type: dos
Disk identifier: 0x6b9c0762

   Device Boot      Start         End      Blocks   Id  System
/dev/sda1            2048  1951170559   975584256   8e  Linux LVM

Command (m for help): w
The partition table has been altered!
```

### 查看物理卷组

```shell
$ pvdisplay 
  --- Physical volume ---
  PV Name               /dev/sdb3
  VG Name               centos
  PV Size               928.00 GiB / not usable 4.00 MiB
  Allocatable           yes 
  PE Size               4.00 MiB
  Total PE              237568
  Free PE               1
  Allocated PE          237567
  PV UUID               RSpctF-dZI2-9SDA-ph91-B8WZ-SQhI-b6bGsF
```

### 查看逻辑卷组，并添加/dev/sda1到centos卷组

```shell
$ vgdisplay 
  --- Volume group ---
  VG Name               centos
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
  VG Size               928.00 GiB
  PE Size               4.00 MiB
  Total PE              237568
  Alloc PE / Size       237567 / 928.00 GiB
  Free  PE / Size       1 / 4.00 MiB
  VG UUID               KaBoIv-zoa4-D7wY-oJMN-TSho-Fs1u-jwtIE5
$ vgextend centos /dev/sda1
$ vgdisplay 
  --- Volume group ---
  VG Name               centos
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  5
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                3
  Open LV               3
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               1.81 TiB
  PE Size               4.00 MiB
  Total PE              475747
  Alloc PE / Size       237567 / 928.00 GiB
  Free  PE / Size       238180 / 930.39 GiB
  VG UUID               KaBoIv-zoa4-D7wY-oJMN-TSho-Fs1u-jwtIE5
```

### 分配所有空闲硬盘到/dev/centos/data

```shell
 $ lvdisplay 
  --- Logical volume ---
  LV Path                /dev/centos/data
  LV Name                data
  VG Name                centos
  LV UUID                le8Agq-5fNQ-504n-0UsA-3319-q49V-CBXoRz
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:12 +0800
  LV Status              available
  # open                 1
  LV Size                833.00 GiB
  Current LE             213248
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:2
   
  --- Logical volume ---
  LV Path                /dev/centos/root
  LV Name                root
  VG Name                centos
  LV UUID                h2Xz4h-ivhO-vr21-WTYy-1Yhw-Sq1B-pr7j5f
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:40 +0800
  LV Status              available
  # open                 1
  LV Size                93.13 GiB
  Current LE             23842
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:0
   
  --- Logical volume ---
  LV Path                /dev/centos/swap
  LV Name                swap
  VG Name                centos
  LV UUID                LcN2q1-d1w0-p6zf-d8gy-fHa6-xYuj-FcBmm1
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:46 +0800
  LV Status              available
  # open                 2
  LV Size                1.86 GiB
  Current LE             477
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:1
 
$ df -h
Filesystem               Size  Used Avail Use% Mounted on
/dev/mapper/centos-root   94G  1.1G   93G   2% /
devtmpfs                  32G     0   32G   0% /dev
tmpfs                     32G     0   32G   0% /dev/shm
tmpfs                     32G  9.0M   32G   1% /run
tmpfs                     32G     0   32G   0% /sys/fs/cgroup
/dev/mapper/centos-data  833G   33M  833G   1% /data
/dev/sdb2                497M  119M  379M  24% /boot
/dev/sdb1                500M  9.5M  491M   2% /boot/efi
tmpfs                    6.3G     0  6.3G   0% /run/user/0
$ lvextend -l +100%FREE /dev/centos/data
  Size of logical volume centos/data changed from 833.00 GiB (213248 extents) to 1.72 TiB (451428 extents).
  Logical volume data successfully resized.
$ xfs_growfs /dev/centos/data
$ df -h
Filesystem               Size  Used Avail Use% Mounted on
/dev/mapper/centos-root   94G  1.1G   93G   2% /
devtmpfs                  32G     0   32G   0% /dev
tmpfs                     32G     0   32G   0% /dev/shm
tmpfs                     32G  9.0M   32G   1% /run
tmpfs                     32G     0   32G   0% /sys/fs/cgroup
/dev/mapper/centos-data  1.8T   33M  1.8T   1% /data
/dev/sdb2                497M  119M  379M  24% /boot
/dev/sdb1                500M  9.5M  491M   2% /boot/efi
tmpfs                    6.3G     0  6.3G   0% /run/user/0
[root@localhost ~]# pvdisplay 
  --- Physical volume ---
  PV Name               /dev/sdb3
  VG Name               centos
  PV Size               928.00 GiB / not usable 4.00 MiB
  Allocatable           yes (but full)
  PE Size               4.00 MiB
  Total PE              237568
  Free PE               0
  Allocated PE          237568
  PV UUID               RSpctF-dZI2-9SDA-ph91-B8WZ-SQhI-b6bGsF
   
  --- Physical volume ---
  PV Name               /dev/sda1
  VG Name               centos
  PV Size               930.39 GiB / not usable 3.00 MiB
  Allocatable           yes (but full)
  PE Size               4.00 MiB
  Total PE              238179
  Free PE               0
  Allocated PE          238179
  PV UUID               CBEokZ-84bL-O6IK-QzXP-UMDO-SRWd-k2NcLF
```

## LVM缩小(删除pv并重建data分区)

### 卸载/data分区并移除/dev/centos/data

```shell
$ vgdisplay -v
    Using volume group(s) on command line.
  --- Volume group ---
  VG Name               centos
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  6
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                3
  Open LV               3
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               1.81 TiB
  PE Size               4.00 MiB
  Total PE              475747
  Alloc PE / Size       475747 / 1.81 TiB
  Free  PE / Size       0 / 0   
  VG UUID               KaBoIv-zoa4-D7wY-oJMN-TSho-Fs1u-jwtIE5
   
  --- Logical volume ---
  LV Path                /dev/centos/data
  LV Name                data
  VG Name                centos
  LV UUID                le8Agq-5fNQ-504n-0UsA-3319-q49V-CBXoRz
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:12 +0800
  LV Status              available
  # open                 1
  LV Size                1.72 TiB
  Current LE             451428
  Segments               3
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:2
   
  --- Logical volume ---
  LV Path                /dev/centos/root
  LV Name                root
  VG Name                centos
  LV UUID                h2Xz4h-ivhO-vr21-WTYy-1Yhw-Sq1B-pr7j5f
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:40 +0800
  LV Status              available
  # open                 1
  LV Size                93.13 GiB
  Current LE             23842
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:0
   
  --- Logical volume ---
  LV Path                /dev/centos/swap
  LV Name                swap
  VG Name                centos
  LV UUID                LcN2q1-d1w0-p6zf-d8gy-fHa6-xYuj-FcBmm1
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:46 +0800
  LV Status              available
  # open                 2
  LV Size                1.86 GiB
  Current LE             477
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:1
   
  --- Physical volumes ---
  PV Name               /dev/sdb3     
  PV UUID               RSpctF-dZI2-9SDA-ph91-B8WZ-SQhI-b6bGsF
  PV Status             allocatable
  Total PE / Free PE    237568 / 0
   
  PV Name               /dev/sda1     
  PV UUID               CBEokZ-84bL-O6IK-QzXP-UMDO-SRWd-k2NcLF
  PV Status             allocatable
  Total PE / Free PE    238179 / 0
$ umount /data
$ lvremove /dev/centos/data 
Do you really want to remove active logical volume data? [y/n]: y
  Logical volume "data" successfully removed
$ vgdisplay -v
    Using volume group(s) on command line.
  --- Volume group ---
  VG Name               centos
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  7
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                2
  Open LV               2
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               1.81 TiB
  PE Size               4.00 MiB
  Total PE              475747
  Alloc PE / Size       24319 / 95.00 GiB
  Free  PE / Size       451428 / 1.72 TiB
  VG UUID               KaBoIv-zoa4-D7wY-oJMN-TSho-Fs1u-jwtIE5
   
  --- Logical volume ---
  LV Path                /dev/centos/root
  LV Name                root
  VG Name                centos
  LV UUID                h2Xz4h-ivhO-vr21-WTYy-1Yhw-Sq1B-pr7j5f
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:40 +0800
  LV Status              available
  # open                 1
  LV Size                93.13 GiB
  Current LE             23842
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:0
   
  --- Logical volume ---
  LV Path                /dev/centos/swap
  LV Name                swap
  VG Name                centos
  LV UUID                LcN2q1-d1w0-p6zf-d8gy-fHa6-xYuj-FcBmm1
  LV Write Access        read/write
  LV Creation host, time localhost, 2016-10-19 18:15:46 +0800
  LV Status              available
  # open                 2
  LV Size                1.86 GiB
  Current LE             477
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:1
   
  --- Physical volumes ---
  PV Name               /dev/sdb3     
  PV UUID               RSpctF-dZI2-9SDA-ph91-B8WZ-SQhI-b6bGsF
  PV Status             allocatable
  Total PE / Free PE    237568 / 213249
   
  PV Name               /dev/sda1     
  PV UUID               CBEokZ-84bL-O6IK-QzXP-UMDO-SRWd-k2NcLF
  PV Status             allocatable
  Total PE / Free PE    238179 / 238179
```

### 移除vg卷组中的/dev/sda1

```shell
$ vgreduce centos /dev/sda1
  Removed "/dev/sda1" from volume group "centos"
```

### 移除pv卷组中的/dev/sda1

```shell
$ pvremove /dev/sda1
  Labels on physical volume "/dev/sda1" successfully wiped
```

### 删除/dev/sda1的分区

```shell
$ fdisk /dev/sda1
Welcome to fdisk (util-linux 2.23.2).

Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table
Building a new DOS disklabel with disk identifier 0xe345e63f.

Command (m for help): d
No partition is defined yet!

Command (m for help): p

Disk /dev/sda1: 999.0 GB, 998998278144 bytes, 1951168512 sectors
Units = sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk label type: dos
Disk identifier: 0xe345e63f

     Device Boot      Start         End      Blocks   Id  System

Command (m for help): w
The partition table has been altered!

Calling ioctl() to re-read partition table.

WARNING: Re-reading the partition table failed with error 22: Invalid argument.
The kernel still uses the old table. The new table will be used at
the next reboot or after you run partprobe(8) or kpartx(8)
Syncing disks.
$ partprobe
```

### 重新创建/dev/centos/data卷组

```shell
$ lvcreate -l 100%FREE -n data centos
WARNING: xfs signature detected on /dev/centos/data at offset 0. Wipe it? [y/n]: y
  Wiping xfs signature on /dev/centos/data.
  Logical volume "data" created.

$ mkfs.xfs /dev/centos/data(不做这个操作)
meta-data=/dev/centos/data       isize=256    agcount=4, agsize=54591744 blks
         =                       sectsz=512   attr=2, projid32bit=1
         =                       crc=0        finobt=0
data     =                       bsize=4096   blocks=218366976, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0 ftype=0
log      =internal log           bsize=4096   blocks=106624, version=2
         =                       sectsz=512   sunit=0 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
```

### 挂在/dev/centos/data卷组

```shell
$ mount /dev/centos/data /data
$ xfs_growfs /dev/centos/data 
meta-data=/dev/mapper/centos-data isize=256    agcount=4, agsize=54591744 blks
         =                       sectsz=512   attr=2, projid32bit=1
         =                       crc=0        finobt=0
data     =                       bsize=4096   blocks=218366976, imaxpct=25
         =                       sunit=0      swidth=0 blks
naming   =version 2              bsize=4096   ascii-ci=0 ftype=0
log      =internal               bsize=4096   blocks=106624, version=2
         =                       sectsz=512   sunit=0 blks, lazy-count=1
realtime =none                   extsz=4096   blocks=0, rtextents=0
```

### 查看分区挂在信息

```shell
$ df -h
Filesystem               Size  Used Avail Use% Mounted on
/dev/mapper/centos-root   94G  1.1G   93G   2% /
devtmpfs                  32G     0   32G   0% /dev
tmpfs                     32G     0   32G   0% /dev/shm
tmpfs                     32G  8.9M   32G   1% /run
tmpfs                     32G     0   32G   0% /sys/fs/cgroup
/dev/sdb2                497M  119M  379M  24% /boot
/dev/sdb1                500M  9.5M  491M   2% /boot/efi
/dev/mapper/centos-data  833G   33M  833G   1% /data
tmpfs                    6.3G     0  6.3G   0% /run/user/0
```



