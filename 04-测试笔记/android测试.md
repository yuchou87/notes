# Android Monkey 基本事件

1. 打开模拟器

   ```powershell
   $ adb devices
   List of devices attached
   192.168.143.101:5555    device
   ```

2. 安装 apk 软件

   ```powershell
   $ adb install 'C:\Users\yuchou\Desktop\android-debug(2).apk'
   Success
   ```

3. 发送随机指令

   ```powershell
   $ adb shell monkey 100
       // activityResuming(com.android.gallery3d)
   Events injected: 100
   ## Network stats: elapsed time=1866ms (0ms mobile, 0ms wifi, 1866ms not connected)
   ```

4. 获取包名

   ```powershell
   $ adb logcat | grep START    #仅适用于linux和MacOS
   $ adb logcat >> logcat.log    #可用于windows
   ```

5. 指定包名执行

   ```powershell
   $ adb shell monkey -p com.ionicframework.dcm 100
       // Injection Failed
   Events injected: 100
   ## Network stats: elapsed time=4033ms (0ms mobile, 0ms wifi, 4033ms not connected)
   ```

6. 增加延时执行（throttle 参数）

   ```powershell
   $ adb shell monkey -p com.ionicframework.dcm 100 --throttle 1000
   ```

7. 执行规律的随机操作（seed 参数）

   ```powershell
   $ adb shell monkey -s 100 50
   ```

8. 执行触摸点击操作的百分比

   ```powershell
   $ adb shell monkey -p com.ionicframework.dcm 100 --pct-touch 100
   ```

9. 执行动作操作的百分比

   ```powershell
   $ adb shell monkey -p com.ionicframework.dcm 100 --pct-motion 100
   ```

10. 其他事件参考

```powershell
https://developer.android.com/studio/test/monkey.html
```

# Android Monkey 高级使用

```shell
$ monkeyrunner
Jython 2.5.3 (2.5:c56500f08d34+, Aug 13 2012, 14:54:35)
[Java HotSpot(TM) 64-Bit Server VM (Oracle Corporation)] on java1.8.0_112
>>> from com.android.monkeyrunner import MonkeyRunner as mr
>>>

$ vi demo.py
#!/usr/bin/env python
# python引入monkeyRunner模块
from com.android.monkeyrunner import MonkeyRunner, MonkeyDevice
# 连接设备, 获得一个MonkeyDevice对象
device = MonkeyRunner.waitForConnection()
# 安装apk包. 返回值是boolean，可以判断是否安装成功
device.installPackage('myproject/bin/MyApplication.apk')
# sets a variable with the package's internal name
package = 'com.example.android.myapplication'
# sets a variable with the name of an Activity in the package
activity = 'com.example.android.myapplication.MainActivity'
# sets the name of the component to start
runComponent = package + '/' + activity
# 启动应用程序
device.startActivity(component=runComponent)
# 按下手机的菜单键
device.press('KEYCODE_MENU', MonkeyDevice.DOWN_AND_UP)
# 截图
result = device.takeSnapshot()
# 保存截图
result.writeToFile('myproject/shot1.png','png')
$ monkeyrunner demo.py

$ vi demo2.py
#!/usr/bin/env python
#需要引入的模块
from com.android.monkeyrunner import MonkeyRunner as mr
from com.android.monkeyrunner import MonkeyDevice as md
from com.android.monkeyrunner import MonkeyImage as mi
#等待设备连接，30秒超时，后面是设备名称，该名称可以通过执行命令行`adb devices`获得
device = mr.waitForConnection(30,'123123135002735')
#安装apk包
device.installPackage('d:/有道词典V4.0.3.apk'.decode('utf-8'))
#卸载应用程序
device.removePackage('com.youdao.dict')
#启动应用程序
device.startActivity(component='com.youdao.dict/.activity.DictSplashActivity')
#等待程序加载,5秒
mr.sleep(5)
#拖动操作，四个参数，前两个是初始点、结束点坐标，0.5是持续时间，1是步数
device.drag((550,500),(100,500), 0.5, 1)
#触摸操作,三个参数，X坐标、Y坐标，触摸类型
device.touch(80, 1050, "DOWN_AND_UP")
#截图并保存,注意如果名字中有中文，需要进行utf-8编码，否则乱码
now = time.strftime("%Y-%m-%d-%H-%M-%S")
mainPageImage = device.takeSnapshot()
mainPageImage.writeToFile("d:/"+"主页面截图".decode("utf-8")+now+".png", "png")
#点击后退键,键盘码详情可以去查sdk帮助文档，路径：android-sdk-windows/docs/reference/android/view/KeyEvent.html
device.press("KEYCODE_BACK", "DOWN_AND_UP")
#将日志输出到外部文件,在python中使用中文，需要在文件开头将编码设置为utf-8,否则乱码
log = open('d:/monkenyLog.txt', 'w')
log.write("等待手机连接...、\n")
log.close()
#截图比较，sameAs()第二个参数表示相似度，0表示完全不相似，1表示完全相同
imageTrue = mr.loadImageFromFile('d:/shot/true.png')
if(imageTrue.sameAs(mainPageImage, 0.75)):
    log.write('截图比较成功\n')
else:
    log.write('截图比较失败\n')
$ monkeyrunner demo2.py
```

# 参考资料

https://developer.android.com/studio/test/monkey.html

https://developer.android.com/studio/test/monkeyrunner/index.html

https://github.com/yeetrack/monkeyrunner
