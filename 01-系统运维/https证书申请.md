# 一、安装

```shell
$ yum -y install yum-utils
$ yum-config-manager --enable rhui-REGION-rhel-server-extras rhui-REGION-rhel-server-optional
$ yum install certbot-nginx
$ certbot certonly --standalone --email yuchou87@gmail.com -d yuchou87.com -d www.yuchou87.com
```

# 二、申请证书

## webroot方式

```shell
$ mkdir /etc/letsencrypt/configs
$ vi /etc/letsencrypt/configs/365greenlife.com.conf
domains = 365greenlife.com,www.365greenlife.com
rsa-key-size = 2048
email = 16youlu@16youlu.com
text = True
agree-tos = True
renew-by-default = True

authenticator = webroot
webroot-path = /data/greenfood/gf_2nginx/www
$ certbot -c /etc/letsencrypt/configs/365greenlife.com.conf certonly --test-cert	#申请测试证书
$ certbot -c /etc/letsencrypt/configs/365greenlife.com.conf certonly				#申请真实证书
$ ls /etc/letsencrypt/live/365greenlife.com/
cert.pem  chain.pem  fullchain.pem  privkey.pem  README
$ certbot certificates 
Saving debug log to /var/log/letsencrypt/letsencrypt.log

-------------------------------------------------------------------------------
Found the following certs:
  Certificate Name: 365greenlife.com
    Domains: 365greenlife.com,www.365greenlife.com
    Expiry Date: 2017-12-24 01:40:00+00:00 (VALID: 89 days)
    Certificate Path: /etc/letsencrypt/live/365greenlife.com/fullchain.pem
    Private Key Path: /etc/letsencrypt/live/365greenlife.com/privkey.pem
-------------------------------------------------------------------------------
$ certbot renew --dry-run
```

> webroot方式，是会在webroot-path，创建一个检查文件${webroot-path}/.well-known/acme-challenge，用于签发服务器身份验证

## dns方式

### 操作方法

```shell
$ certbot --manual --preferred-challenges dns certonly
Saving debug log to /var/log/letsencrypt/letsencrypt.log
Plugins selected: Authenticator manual, Installer None
Starting new HTTPS connection (1): acme-v01.api.letsencrypt.org
Please enter in your domain name(s) (comma and/or space separated)  (Enter 'c'
to cancel): 365greenlife.com, www.365greenlife.com
Cert is due for renewal, auto-renewing...
Renewing an existing certificate
Performing the following challenges:
dns-01 challenge for 365greenlife.com
dns-01 challenge for www.365greenlife.com

-------------------------------------------------------------------------------
NOTE: The IP of this machine will be publicly logged as having requested this
certificate. If you're running certbot in manual mode on a machine that is not
your server, please ensure you're okay with that.

Are you OK with your IP being logged?
-------------------------------------------------------------------------------
(Y)es/(N)o: Y

-------------------------------------------------------------------------------
Please deploy a DNS TXT record under the name
_acme-challenge.365greenlife.com with the following value:

dvDMzkPHznc-FrXGzC3Gxj3uq5kPHs7ScMywXUt0pYU

Before continuing, verify the record is deployed.
-------------------------------------------------------------------------------
Press Enter to Continue

-------------------------------------------------------------------------------
Please deploy a DNS TXT record under the name
_acme-challenge.www.365greenlife.com with the following value:

6u9qW069X1ls5qsLpPMWkOMeDfbseD5heOxaNvcfaPI

Before continuing, verify the record is deployed.
-------------------------------------------------------------------------------
Press Enter to Continue
Waiting for verification...
Resetting dropped connection: acme-v01.api.letsencrypt.org
Cleaning up challenges

IMPORTANT NOTES:
 - Congratulations! Your certificate and chain have been saved at:
   /etc/letsencrypt/live/365greenlife.com/fullchain.pem
   Your key file has been saved at:
   /etc/letsencrypt/live/365greenlife.com/privkey.pem
   Your cert will expire on 2018-03-25. To obtain a new or tweaked
   version of this certificate in the future, simply run certbot
   again. To non-interactively renew *all* of your certificates, run
   "certbot renew"
 - If you like Certbot, please consider supporting our work by:

   Donating to ISRG / Let's Encrypt:   https://letsencrypt.org/donate
   Donating to EFF:                    https://eff.org/donate-le

```

### 添加DNS到域名下

```shell
# 添加两条dns txt记录到该域名下
_acme-challenge	TXT	dvDMzkPHznc-FrXGzC3Gxj3uq5kPHs7ScMywXUt0pYU	0			
_acme-challenge.www	TXT	6u9qW069X1ls5qsLpPMWkOMeDfbseD5heOxaNvcfaPI	0
```

### 测试域名的有效性

```shell
$ dig -t txt _acme-challenge.365greenlife.com

; <<>> DiG 9.9.4-RedHat-9.9.4-29.el7 <<>> -t txt _acme-challenge.365greenlife.com
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 5077
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 4096
;; QUESTION SECTION:
;_acme-challenge.365greenlife.com. IN	TXT

;; ANSWER SECTION:
_acme-challenge.365greenlife.com. 115 IN TXT	"dvDMzkPHznc-FrXGzC3Gxj3uq5kPHs7ScMywXUt0pYU"

;; Query time: 16 msec
;; SERVER: 114.114.114.114#53(114.114.114.114)
;; WHEN: Mon Dec 25 13:59:35 CST 2017
;; MSG SIZE  rcvd: 117

$ dig -t txt _acme-challenge.www.365greenlife.com

; <<>> DiG 9.9.4-RedHat-9.9.4-29.el7 <<>> -t txt _acme-challenge.www.365greenlife.com
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 36144
;; flags: qr rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 0

;; QUESTION SECTION:
;_acme-challenge.www.365greenlife.com. IN TXT

;; ANSWER SECTION:
_acme-challenge.www.365greenlife.com. 120 IN TXT "6u9qW069X1ls5qsLpPMWkOMeDfbseD5heOxaNvcfaPI"

;; Query time: 76 msec
;; SERVER: 114.114.114.114#53(114.114.114.114)
;; WHEN: Mon Dec 25 14:01:15 CST 2017
;; MSG SIZE  rcvd: 110
```

# 三、配置nginx

```shell
$ cd /data/dgg/dgg_2nginx
$ cp -rf /etc/letsencrypt/live/365greenlife.com/fullchain.pem .
$ cp -rf /etc/letsencrypt/live/365greenlife.com/privkey.pem .
$ docker restart dgg_2nginx
```

# 四、自动续签

## 版本1

```shell
$ cat /opt/auto_cert.sh 
#!/bin/sh

systemctl stop nginx
certbot renew
if [ $? != 0 ]; then
    echo Automated renewal failed:
    exit 1
fi
systemctl start nginx
```

## 版本2

```shell
$ cat /opt/auto_cert.sh 
#!/bin/sh

from_dir="/etc/letsencrypt/live/365greenlife.com"
to_dir="/data/dgg/dgg_2nginx"
docker stop dgg_2nginx
certbot renew
if [ $? != 0 ]; then
    echo Automated renewal failed:
    exit 1
fi
cp -rf $from_dir/fullchain.pem $to_dir/
cp -rf $from_dir/privkey.pem $to_dir/
docker start dgg_2nginx

$ cat /etc/crontab
0 0 */60 * * root /data/dgg/dgg_2nginx/update_cert.sh
```

# Docker方式自动申请证书

> Let's Encrypt申请证书的几种方式说明
>
> 1. 通过DNS记录的方式，如acme-12321313.subdomain.domain.com
> 2. 通过webroot http的方式，如domain.com/.well-known/acme-challenge

```shell
$ apt install dirmngr
$ echo 'deb http://ppa.launchpad.net/hlandau/rhea/ubuntu xenial main' > /etc/apt/sources.list.d/rhea.list
$ apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 9862409EF124EC763B84972FF5AC9651EDB58DFA
$ apt-get update
$ apt-get install acmetool

/var/lib/acme/live/
acmetool want example.com www.example.com
```

