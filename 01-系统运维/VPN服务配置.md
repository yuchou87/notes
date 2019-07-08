# VPN服务配置

## Centos7配置过程

### 安装

```shell
yum -y install openvpn easy-rsa
cp -r /usr/share/easy-rsa/ /etc/openvpn/
cd /etc/openvpn/easy-rsa/3
```

### 服务端证书配置

```shell
$ cat vars
export KEY_SIZE=2048
export CA_EXPIRE=3650
export KEY_EXPIRE=3650

export KEY_COUNTRY="CN"
export KEY_PROVINCE="GD"
export KEY_CITY="SZ"
export KEY_ORG="YC"
export KEY_EMAIL="yuchou87@gmail.com"
export KEY_OU="YC"

export KEY_NAME="EasyRSA"

$ source vars

$ ./easyrsa init-pki

Note: using Easy-RSA configuration from: ./vars

init-pki complete; you may now create a CA or requests.
Your newly created PKI dir is: /etc/openvpn/easy-rsa/3/pki


$ ./easyrsa build-ca

Note: using Easy-RSA configuration from: ./vars
Generating a 2048 bit RSA private key
..........................................................................................................+++
.........................................+++
writing new private key to '/etc/openvpn/easy-rsa/3/pki/private/ca.key.Tb7ZIsb7dl'
Enter PEM pass phrase:
Verifying - Enter PEM pass phrase:
-----
You are about to be asked to enter information that will be incorporated
into your certificate request.
What you are about to enter is what is called a Distinguished Name or a DN.
There are quite a few fields but you can leave some blank
For some fields there will be a default value,
If you enter '.', the field will be left blank.
-----
Common Name (eg: your user, host, or server name) [Easy-RSA CA]:server

CA creation complete and you may now import and sign cert requests.
Your new CA certificate file for publishing is at:
/etc/openvpn/easy-rsa/3/pki/ca.crt

$ ./easyrsa build-server-full server

Note: using Easy-RSA configuration from: ./vars
Generating a 2048 bit RSA private key
............................................................+++
.................................................+++
writing new private key to '/etc/openvpn/easy-rsa/3/pki/private/server.key.yMgSFRiv8V'
Enter PEM pass phrase:
Verifying - Enter PEM pass phrase:
-----
Using configuration from ./openssl-1.0.cnf
Enter pass phrase for /etc/openvpn/easy-rsa/3/pki/private/ca.key:
Check that the request matches the signature
Signature ok
The Subject's Distinguished Name is as follows
commonName            :ASN.1 12:'server'
Certificate is to be certified until Feb 27 13:16:19 2029 GMT (3650 days)

Write out database with 1 new entries
Data Base Updated

$ ./easyrsa gen-dh

Note: using Easy-RSA configuration from: ./vars
Generating DH parameters, 2048 bit long safe prime, generator 2
This is going to take a long time
................+............................................................................+.........................+..........................................+.....................................................................................+..................................................................................................................................................................................................................................................+......................................................................................................................++*++*

DH parameters of size 2048 created at /etc/openvpn/easy-rsa/3/pki/dh.pem


$ ./easyrsa build-client-full client1

Note: using Easy-RSA configuration from: ./vars
Generating a 2048 bit RSA private key
............................+++
...........................+++
writing new private key to '/etc/openvpn/easy-rsa/3/pki/private/client1.key.k0gkKmNj9K'
Enter PEM pass phrase:
Verifying - Enter PEM pass phrase:
-----
Using configuration from ./openssl-1.0.cnf
Enter pass phrase for /etc/openvpn/easy-rsa/3/pki/private/ca.key:
Check that the request matches the signature
Signature ok
The Subject's Distinguished Name is as follows
commonName            :ASN.1 12:'client1'
Certificate is to be certified until Feb 27 13:19:52 2029 GMT (3650 days)

Write out database with 1 new entries
Data Base Updated

$ openvpn --genkey --secret ta.key
$ cp -r pki/ /etc/openvpn/pki
```

### 服务端openvpn配置

```shell
$ cp /usr/share/doc/openvpn-2.4.6/sample/sample-config-files/server.conf /etc/openvpn/

$ vim /etc/openvpn/service.conf
port 1337
proto tcp
dev tun
tun-mtu 1500
tls-server
ca /etc/openvpn/pki/ca.crt
cert /etc/openvpn/pki/issued/server.crt
key /etc/openvpn/pki/private/server.key
dh /etc/openvpn/pki/dh.pem
tls-auth /etc/openvpn/ta.key 0
server 192.168.200.0 255.255.255.0
push "redirect-gateway def1"
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"
duplicate-cn
keepalive 20 60
cipher AES-128-CBC
comp-lzo
persist-key
persist-tun
log-append /var/log/myvpn/openvpn.log
verb 3

$ sudo systemd-tty-ask-password-agent --query
$ systemctl status openvpn@server
```

## Ubuntu配置过程

### 安装

```shell
sudo apt install openvpn easy-rsa -y
```

### 服务端配置

```shell

$ sudo cp -r /usr/share/easy-rsa/ ~
$ cd ~/easy-rsa/

# 这里需要手动生成下openssl.cnf文件，否则证书生成时，有报错
$ cp openssl-1.0.0.cnf openssl.cnf

# 导入证书的一些常用环境变量
$ source ./vars 

$ ./clean-all 

# 生成CA证书
$ ./build-ca 

# 生成server证书
$ ./build-key-server server

# 生成dh证书
$ ./build-dh

# 生成tls-auth证书，ta.key应该保持在当前目录
$ sudo openvpn --genkey --secret ta.key

# 生成客户端接入证书
$ ./build-key client

$ sudo cp -r keys/ /etc/openvpn/
```

### 服务端conf配置

```shell
$ cd /etc/openvpn

$ ls -la
total 28
drwxr-xr-x   5 root root 4096 Mar  3 00:57 .
drwxr-xr-x 118 root root 4096 Mar  3 00:35 ..
drwxr-xr-x   2 root root 4096 Oct 15 04:55 client
drwx------   2 root root 4096 Mar  3 00:56 keys
drwxr-xr-x   2 root root 4096 Oct 15 04:55 server
-rw-r--r--   1 root root  467 Mar  3 00:57 service.conf
-rwxr-xr-x   1 root root 1301 Oct 15 04:55 update-resolv-conf

$ sudo ls -la keys/
total 96
drwx------ 2 root root 4096 Mar  3 00:56 .
drwxr-xr-x 5 root root 4096 Mar  3 00:57 ..
-rw-r--r-- 1 root root 5728 Mar  3 00:49 01.pem
-rw-r--r-- 1 root root 5606 Mar  3 00:49 02.pem
-rw-r--r-- 1 root root 1818 Mar  3 00:49 `ca.crt`
-rw------- 1 root root 1704 Mar  3 00:49 `ca.key`
-rw-r--r-- 1 root root 5606 Mar  3 00:49 `client.crt`
-rw-r--r-- 1 root root 1135 Mar  3 00:49 client.csr
-rw------- 1 root root 1704 Mar  3 00:49 `client.key`
-rw-r--r-- 1 root root  424 Mar  3 00:49 `dh2048.pem`
-rw-r--r-- 1 root root  298 Mar  3 00:49 index.txt
-rw-r--r-- 1 root root   21 Mar  3 00:49 index.txt.attr
-rw-r--r-- 1 root root   21 Mar  3 00:49 index.txt.attr.old
-rw-r--r-- 1 root root  149 Mar  3 00:49 index.txt.old
-rw-r--r-- 1 root root    3 Mar  3 00:49 serial
-rw-r--r-- 1 root root    3 Mar  3 00:49 serial.old
-rw-r--r-- 1 root root 5728 Mar  3 00:49 `server.crt`
-rw-r--r-- 1 root root 1135 Mar  3 00:49 server.csr
-rw------- 1 root root 1704 Mar  3 00:49 `server.key`
-rw------- 1 root root  636 Mar  3 00:56 `ta.key`

$ cat service.conf 
port 1337
proto tcp
dev tun
tun-mtu 1500
tls-server
ca /etc/openvpn/keys/ca.crt
cert /etc/openvpn/keys/server.crt
key /etc/openvpn/keys/server.key
dh /etc/openvpn/keys/dh2048.pem
tls-auth /etc/openvpn/keys/ta.key 0
# 这里是vpn的网段
server 192.168.200.0 255.255.255.0
push "redirect-gateway def1"
push "dhcp-option DNS 8.8.8.8"
push "dhcp-option DNS 8.8.4.4"
duplicate-cn
keepalive 20 60
cipher AES-128-CBC
comp-lzo
persist-key
persist-tun
log-append /var/log/myvpn/openvpn.log
verb 3

$ sudo mkdir /var/log/myvpn

$ /usr/sbin/openvpn --config service.conf

# 服务器日志文件，可看到客户端接入情况
$ sudo tail -f /var/log/myvpn/openvpn.log -n100
```

## 客户端配置

> 客户端需要使用到的证书文件有ca.crt、client.crt、client.key和ta.key，需要放到/etc/openvpn/keys/

```shell
$ opkg install openvpn-openssl
$ opkg install luci-app-openvpn
$ opkg install luci-i18n-openvpn-zh-cn

$ vim client.conf
client
dev tun
proto tcp
tun-mtu 1500
# 这里的ip地址替换为实际服务器的地址
remote 10.0.0.2 1337
resolv-retry infinite
tls-client
nobind
persist-key
persist-tun
mute-replay-warnings
ca /etc/openvpn/keys/ca.crt
cert /etc/openvpn/keys/client.crt
key /etc/openvpn/keys/client.key
tls-auth /etc/openvpn/keys/ta.key 1
cipher AES-128-CBC
comp-lzo

$ sudo openvpn --config client.conf
```

## VPN密码认证

### 服务器配置

```shell
$ cat server.conf
script-security 3
auth-user-pass-verify /etc/openvpn/checkpsw.sh via-env 

$ cat checkpsw.sh 
#!/bin/sh
###########################################################
# checkpsw.sh (C) 2004 Mathias Sundman <mathias@openvpn.se>
#
# This script will authenticate OpenVPN users against
# a plain text file. The passfile should simply contain
# one row per user with the username first followed by
# one or more space(s) or tab(s) and then the password.
PASSFILE="/etc/openvpn/psw-file"
LOG_FILE="/var/log/openvpn-password.log"
TIME_STAMP=`date "+%Y-%m-%d %T"`
###########################################################
if [ ! -r "${PASSFILE}" ]; then
echo "${TIME_STAMP}: Could not open password file \"${PASSFILE}\" for reading." >> ${LOG_FILE}
exit 1
fi
CORRECT_PASSWORD=`awk '!/^;/&&!/^#/&&$1=="'${username}'"{print $2;exit}' ${PASSFILE}`
if [ "${CORRECT_PASSWORD}" = "" ]; then
echo "${TIME_STAMP}: User does not exist: username=\"${username}\", password=\"${password}\"." >> ${LOG_FILE}
exit 1
fi
if [ "${password}" = "${CORRECT_PASSWORD}" ]; then
echo "${TIME_STAMP}: Successful authentication: username=\"${username}\"." >> ${LOG_FILE}
exit 0
fi
echo "${TIME_STAMP}: Incorrect password: username=\"${username}\", password=\"${password}\"." >> ${LOG_FILE}
exit 1
$ cat psw-file 
admin admin1234
test test123456
```

### 客户端配置(Linux)

```shell
$ cd /etc/openvpn
$ cat userpwd 
test
test123456
$ /usr/sbin/openvpn --daemon --writepid /var/run/openvpn/client.pid --cd /etc/openvpn --config client.conf --auth-user-pass userpwd 
$ cat client.conf 
auth-user-pass /etc/openvpn/userpwd
```

