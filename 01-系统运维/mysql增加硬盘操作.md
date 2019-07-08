## 关闭mysql并备份mysql目录

```shell
$ /etc/init.d/mysqld stop
$ /etc/init.d/mysqld status
$ cd /data/
$ cp -a mysql mysql.bak
```

## fdisk新硬盘

```shell
$ fdisk /dev/sdb
Device contains neither a valid DOS partition table, nor Sun, SGI or OSF disklabel
Building a new DOS disklabel with disk identifier 0xa40566ec.
Changes will remain in memory only, until you decide to write them.
After that, of course, the previous content won't be recoverable.

Warning: invalid flag 0x0000 of partition table 4 will be corrected by w(rite)

WARNING: DOS-compatible mode is deprecated. It's strongly recommended to
         switch off the mode (command 'c') and change display units to
         sectors (command 'u').

Command (m for help): p

Disk /dev/sdb: 193.3 GB, 193273528320 bytes
255 heads, 63 sectors/track, 23497 cylinders
Units = cylinders of 16065 * 512 = 8225280 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk identifier: 0xa40566ec

   Device Boot      Start         End      Blocks   Id  System

Command (m for help): n  
Command action
   e   extended
   p   primary partition (1-4)
p
Partition number (1-4): 1
First cylinder (1-23497, default 1): 
Using default value 1
Last cylinder, +cylinders or +size{K,M,G} (1-23497, default 23497): 
Using default value 23497

Command (m for help): t
Selected partition 1
Hex code (type L to list codes): 8e
Changed system type of partition 1 to 8e (Linux LVM)

Command (m for help): p

Disk /dev/sdb: 193.3 GB, 193273528320 bytes
255 heads, 63 sectors/track, 23497 cylinders
Units = cylinders of 16065 * 512 = 8225280 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disk identifier: 0xa40566ec

   Device Boot      Start         End      Blocks   Id  System
/dev/sdb1               1       23497   188739621   8e  Linux LVM

Command (m for help): w
The partition table has been altered!

Calling ioctl() to re-read partition table.
Syncing disks.
```

## 创建物理卷组

```shell
$ pvdisplay 
  --- Physical volume ---
  PV Name               /dev/sda2
  VG Name               vl
  PV Size               599.90 GiB / not usable 3.00 MiB
  Allocatable           yes (but full)
  PE Size               4.00 MiB
  Total PE              153574
  Free PE               0
  Allocated PE          153574
  PV UUID               Vpr59k-L13V-i1rP-3nSF-BdPX-DyYw-7oRp2U
  
$ pvcreate /dev/sdb1
  Physical volume "/dev/sdb1" successfully created
 
$ pvdisplay 
  --- Physical volume ---
  PV Name               /dev/sda2
  VG Name               vl
  PV Size               599.90 GiB / not usable 3.00 MiB
  Allocatable           yes (but full)
  PE Size               4.00 MiB
  Total PE              153574
  Free PE               0
  Allocated PE          153574
  PV UUID               Vpr59k-L13V-i1rP-3nSF-BdPX-DyYw-7oRp2U
   
  "/dev/sdb1" is a new physical volume of "180.00 GiB"
  --- NEW Physical volume ---
  PV Name               /dev/sdb1
  VG Name               
  PV Size               180.00 GiB
  Allocatable           NO
  PE Size               0   
  Total PE              0
  Free PE               0
  Allocated PE          0
  PV UUID               TNVU4T-ylYw-hsal-5RRb-i9jr-j2vR-Q2w1pd
```

## 创建虚拟卷组

```shell
$ vgdisplay 
  --- Volume group ---
  VG Name               vl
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
  VG Size               599.90 GiB
  PE Size               4.00 MiB
  Total PE              153574
  Alloc PE / Size       153574 / 599.90 GiB
  Free  PE / Size       0 / 0   
  VG UUID               oKdk5Q-2NUE-h1KB-nEAw-a7ud-69N3-715W7f
  
$ vgcreate v2 /dev/sdb1
  Volume group "v2" successfully created
```

## 创建逻辑卷组

```shell
$ lvcreate -l 100%FREE -n mysql v2
  Logical volume "mysql" created
  
$ lvdisplay 
  --- Logical volume ---
  LV Path                /dev/v2/mysql
  LV Name                mysql
  VG Name                v2
  LV UUID                mPQmDO-WJfw-Vyu1-X1vs-vZyn-BpMJ-skvb6F
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-06-02 14:54:39 +0800
  LV Status              available
  # open                 0
  LV Size                179.99 GiB
  Current LE             46078
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:3
   
  --- Logical volume ---
  LV Path                /dev/vl/data
  LV Name                data
  VG Name                vl
  LV UUID                8zMfJx-Ax18-I1GK-IAsv-hA0w-nX9J-k8jsSI
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-01-17 09:42:58 +0800
  LV Status              available
  # open                 1
  LV Size                555.90 GiB
  Current LE             142310
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:2
   
  --- Logical volume ---
  LV Path                /dev/vl/root
  LV Name                root
  VG Name                vl
  LV UUID                ndzem5-pwgK-zUjK-nqhn-8HRu-VaFR-pehAqs
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-01-17 09:45:11 +0800
  LV Status              available
  # open                 1
  LV Size                40.00 GiB
  Current LE             10240
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:0
   
  --- Logical volume ---
  LV Path                /dev/vl/swap
  LV Name                swap
  VG Name                vl
  LV UUID                OcPq8P-wWiN-caEx-GmWt-TOcX-Soln-LjdNfl
  LV Write Access        read/write
  LV Creation host, time localhost.localdomain, 2017-01-17 09:45:21 +0800
  LV Status              available
  # open                 1
  LV Size                4.00 GiB
  Current LE             1024
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           253:1
```

## 格式化逻辑卷组

```shell
$ mkfs.ext4 /dev/v2/mysql
```

## 挂载逻辑卷组

```shell
$ mkdir m
$ mount /dev/v2/mysql /data/m
$ mv ../mysql/* .
$ umount /data/m
$ chown -R mysql.mysql /data/mysql/		#可选
$ cat /etc/fstab 
#
# /etc/fstab
# Created by anaconda on Tue Jan 17 09:46:25 2017
#
# Accessible filesystems, by reference, are maintained under '/dev/disk'
# See man pages fstab(5), findfs(8), mount(8) and/or blkid(8) for more info
#
/dev/mapper/vl-root     /                       ext4    defaults        1 1
UUID=06b0b0e8-e0ba-4af6-acbe-4ede3b94658b /boot                   ext4    defaults        1 2
/dev/mapper/vl-data     /data                   ext4    defaults        1 2
/dev/mapper/v2-mysql	/data/mysql             ext4    defaults        1 2

$ /etc/init.d/mysqld start
Starting mysqld:                                           [  OK  ]
$ /etc/init.d/mysqld status
mysqld (pid  3680) is running...
$ mysql -uroot -p
Enter password: 
Welcome to the MySQL monitor.  Commands end with ; or \g.
Your MySQL connection id is 6
Server version: 5.7.13-log MySQL Community Server (GPL)

Copyright (c) 2000, 2016, Oracle and/or its affiliates. All rights reserved.

Oracle is a registered trademark of Oracle Corporation and/or its
affiliates. Other names may be trademarks of their respective
owners.

Type 'help;' or '\h' for help. Type '\c' to clear the current input statement.

mysql> show slave status\G;
*************************** 1. row ***************************
               Slave_IO_State: Waiting for master to send event
                  Master_Host: 172.18.61.3
                  Master_User: mysync
                  Master_Port: 3306
                Connect_Retry: 60
              Master_Log_File: mysql-bin.000020
          Read_Master_Log_Pos: 62632203
               Relay_Log_File: localhost-relay-bin.000043
                Relay_Log_Pos: 367
        Relay_Master_Log_File: mysql-bin.000020
             Slave_IO_Running: Yes
            Slave_SQL_Running: Yes
```