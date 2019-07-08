# PyQt5学习笔记

## 快速入门

### 第一个例子

```python
import sys
# 必要的基础模块
from PyQt5.QtWidgets import QApplication, QWidget


def myWindow():
    app = QApplication(sys.argv)	# PyQt5应用必须创建QApplication类
    window = QWidget()				# PyQt5用户界面类
    window.setWindowTitle('PyQt5 example')	# 窗口标题
    window.show()							# 显示窗口到屏幕上
    sys.exit(app.exec_())					# 窗口退出或销毁调用


if __name__ == '__main__':
    myWindow()
```

### Label、Image和Icon

```python
import sys
from PyQt5.QtWidgets import QApplication, QWidget, QLabel
from PyQt5.QtGui import QPixmap, QIcon


def myWindow():
    app = QApplication(sys.argv)
    window = QWidget()
    window.setGeometry(100, 100, 800, 600)	# 设置窗口大小
    window.setWindowIcon(QIcon('python-icon.png'))	# 设置应用icon
    window.setWindowTitle('PyQt5 example')

    label1 = QLabel(window)					# 创建label
    label1.setText('PyQt5 Gui Programming')	# 设置label内容
    label1.move(120, 20)					# 设置label位置

    label2 = QLabel(window)
    label2.setPixmap(QPixmap('python-icon.png'))	# 设置label图片
    label2.move(280, 20)

    window.show()
    sys.exit(app.exec_())


if __name__ == '__main__':
    myWindow()
```

### QPushButton

```python
import sys
from PyQt5.QtWidgets import QApplication, QWidget, QLabel, QPushButton
from PyQt5.QtGui import QPixmap, QIcon


def myWindow():
    app = QApplication(sys.argv)
    window = QWidget()
    window.setGeometry(100, 100, 800, 600)
    window.setWindowIcon(QIcon('python-icon.png'))
    window.setWindowTitle('PyQt5 example')

    label1 = QLabel(window)
    label1.setText('PyQt5 Gui Programming')
    label1.move(120, 20)

    label2 = QLabel(window)
    label2.setPixmap(QPixmap('python-icon.png'))
    label2.move(280, 20)

    button = QPushButton(window)	# 创建Button
    button.setText('Click Me')
    button.move(120, 40)

    window.show()
    sys.exit(app.exec_())


if __name__ == '__main__':
    myWindow()

```

### HBox和VBox布局

```python
import sys
from PyQt5 import QtWidgets, QtGui


def myWindow():
    app = QtWidgets.QApplication(sys.argv)
    window = QtWidgets.QWidget()
    window.setWindowIcon(QtGui.QIcon('python-icon.png'))
    window.setWindowTitle('PyQt5 example')

    label = QtWidgets.QLabel('Hello world')
    button1 = QtWidgets.QPushButton('Click Me')
    button2 = QtWidgets.QPushButton('Exit')

    # hBoxLayout = QtWidgets.QHBoxLayout()	# 水平布局
    # hBoxLayout.addWidget(label)
    # hBoxLayout.addWidget(button1)
    # hBoxLayout.addWidget(button2)
    #
    # window.setLayout(hBoxLayout)

    vBoxLayout = QtWidgets.QVBoxLayout()	# 垂直布局
    vBoxLayout.addWidget(label)
    vBoxLayout.addWidget(button1)
    vBoxLayout.addWidget(button2)

    window.setLayout(vBoxLayout)

    window.show()
    sys.exit(app.exec_())


if __name__ == '__main__':
    myWindow()

```

### Signal和Slots

```python
import sys
from PyQt5 import QtWidgets, QtGui


class Window(QtWidgets.QWidget):

    def __init__(self):
        super().__init__()

        self.initWindow()

    def initWindow(self):
        self.label = QtWidgets.QLabel('Hello')
        self.button = QtWidgets.QPushButton('Click Me')

        vBox = QtWidgets.QVBoxLayout()
        vBox.addWidget(self.label)
        vBox.addWidget(self.button)

        self.setLayout(vBox)
        self.setWindowTitle('PyQt5 App')
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))
        self.button.clicked.connect(self.btnClick)		# 注意这里不需要()
        self.show()

    def btnClick(self):
        self.label.setText('Hello World!')


if __name__ == '__main__':
    app = QtWidgets.QApplication(sys.argv)

    mainWindow = Window()

    sys.exit(app.exec_())
```

### 简单App

```python
import sys
from PyQt5 import QtWidgets, QtGui


class Window(QtWidgets.QWidget):

    def __init__(self):
        super(Window, self).__init__()

        self.initWindow()

    def initWindow(self):
        self.lineEdit = QtWidgets.QLineEdit()
        self.button1 = QtWidgets.QPushButton('Print')
        self.button1.clicked.connect(self.btnClick)
        self.button2 = QtWidgets.QPushButton('Clear')
        self.button2.clicked.connect(self.btnClick)

        vBox = QtWidgets.QVBoxLayout()
        vBox.addWidget(self.lineEdit)
        vBox.addWidget(self.button1)
        vBox.addWidget(self.button2)

        self.setLayout(vBox)

        self.setWindowTitle('PyQt5 App')
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))
        self.show()

    def btnClick(self):
        sender = self.sender()
        if sender.text() == 'Print':
            print(self.lineEdit.text())
        else:
            self.lineEdit.clear()


if __name__ == '__main__':
    app = QtWidgets.QApplication(sys.argv)

    mainWindow = Window()

    sys.exit(app.exec_())
```

## PyQ5详解

### 第一个Window类

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QDate、QTime和QDateTime

```python
from PyQt5.QtCore import QDateTime, QDate, QTime, Qt

datetime = QDateTime.currentDateTime()
print(datetime.toString())
print(datetime.toString(Qt.ISODate))
print(datetime.toString(Qt.DefaultLocaleLongDate))

date = QDate.currentDate()

print(date.toString())
print(date.toString(Qt.ISODate))
print(date.toString(Qt.DefaultLocaleLongDate))

time = QTime.currentTime()
print(time.toString())
print(time.toString(Qt.DefaultLocaleLongDate))

# 周日 9月 9 16:45:26 2018
# 2018-09-09T16:45:26
# 2018年9月9日 16:45:26

# 周日 9月 9 2018
# 2018-09-09
# 2018年9月9日

# 16:45:26
# 16:45:26
```

### 本地时间转换UTC时间

```python
from PyQt5.QtCore import QDateTime, Qt

datetime = QDateTime.currentDateTime()

print("本地时间：{}".format(datetime.toString()))
print("UTC时间：{}".format(datetime.toUTC().toString()))
print("时间差：{}".format(datetime.offsetFromUtc()))

# 本地时间：周日 9月 9 16:52:05 2018
# UTC时间：周日 9月 9 08:52:05 2018 GMT
# 时间差：28800
```

### 天在月和年之中

```python
from PyQt5.QtCore import QDate

date = QDate.currentDate()

d = QDate(2017, 12, 23)

print("在月的哪天 {}".format(d.daysInMonth()))
print("在年的哪天 {}".format(d.daysInYear()))
```

### 时间计算

```python
from PyQt5.QtCore import QDateTime, Qt

datetime = QDateTime.currentDateTime()
print('当前时间：{}'.format(datetime.toString(Qt.ISODate)))
print('12天后的时间：{}'.format(datetime.addDays(12).toString(Qt.ISODate)))
print('25天前的时间：{}'.format(datetime.addDays(-25).toString(Qt.ISODate)))
print('50秒后的时间：{}'.format(datetime.addSecs(50).toString(Qt.ISODate)))
print('3个月的时间：{}'.format(datetime.addMonths(3).toString(Qt.ISODate)))
print('2年后的时间：{}'.format(datetime.addYears(2).toString(Qt.ISODate)))

# 当前时间：2018-09-09T17:10:51
# 12天后的时间：2018-09-21T17:10:51
# 25天前的时间：2018-08-15T17:10:51
# 50秒后的时间：2018-09-09T17:11:41
# 3个月的时间：2018-12-09T17:10:51
# 2年后的时间：2020-09-09T17:10:51
```

### QPushButton

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QPushButton


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        button = QPushButton('Click Me', self)	# 类内控件写法
        button.move(200, 200)
        button.setToolTip('<h3>This is click Button</h3>')
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### Signal和Slots

#### Part1

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QPushButton
from PyQt5.QtCore import QCoreApplication


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        button = QPushButton('Close', self)
        button.move(200, 200)
        button.setToolTip('<h3>This is click Button</h3>')
        button.clicked.connect(self.btnClick)
        self.show()

    def btnClick(self):
        QCoreApplication.instance().quit()	# 关闭实例，实现退出效果

if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

#### Part2

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QPushButton, QMessageBox


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        button = QPushButton('Close', self)
        button.move(200, 200)
        button.setToolTip('<h3>This is click Button</h3>')
        button.clicked.connect(self.closeApp)
        self.show()

    def closeApp(self):
        reply = QMessageBox.question(self, 'Close Message', 'Are you sure to close Window',
                                     QMessageBox.Yes | QMessageBox.No, QMessageBox.No)

        if reply == QMessageBox.Yes:
            self.close()

if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QMessageBox

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QPushButton, QMessageBox


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        button = QPushButton('Message example', self)
        button.move(200, 200)
        button.setToolTip('<h3>This is click Button</h3>')
        button.clicked.connect(self.msgBox)
        self.show()

    def msgBox(self):
       # QMessageBox.about(self, 'About Message', 'This is about message box')
        msg = QMessageBox.question(self, 'Question Message', 'Have you subscribed my channel?',
                                   QMessageBox.Yes | QMessageBox.No, QMessageBox.No)
        if msg == QMessageBox.Yes:
            print('Yes')
        else:
            print('No')


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QStatusBar

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QStatusBar


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.statusBar().showMessage('Message in statusbar.')	# 
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QMenuBar

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QAction
from PyQt5.QtGui import QIcon


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        mainMenu = self.menuBar()
        fileMenu = mainMenu.addMenu('File')
        viewMenu = mainMenu.addMenu('View')
        editMenu = mainMenu.addMenu('Edit')
        searchMenu = mainMenu.addMenu('Search')
        toolMenu = mainMenu.addMenu('Tool')
        helpMenu = mainMenu.addMenu('Help')

        exitButton = QAction(QIcon('python-icon.png'), 'Exit', self)
        exitButton.setShortcut('Ctrl+E')
        exitButton.setStatusTip('Exit Application')
        exitButton.triggered.connect(self.close)
        fileMenu.addAction(exitButton)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.statusBar().showMessage('Message in statusbar.')
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### CheckMenu

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QAction


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.statusBar = self.statusBar()
        self.statusBar.showMessage('Message is Ready')

        menuBar = self.menuBar()
        viewMenu = menuBar.addMenu('View')
        viewAction = QAction('View Status', self, checkable=True)
        viewAction.setStatusTip('View StatusBar')
        viewAction.setChecked(True)
        viewAction.triggered.connect(self.toggleMenu)
        viewMenu.addAction(viewAction)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def toggleMenu(self, state):
        if state:
            self.statusBar.show()
        else:
            self.statusBar.hide()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### ContextMenu(右键菜单)

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QMenu


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def contextMenuEvent(self, QContextMenuEvent):
        contextMenu = QMenu(self)

        newAct = contextMenu.addAction('New')
        openAct = contextMenu.addAction('Open')
        quitAct = contextMenu.addAction('Quit')

        action = contextMenu.exec_(self.mapToGlobal(QContextMenuEvent.pos()))

        if action == quitAct:
            self.close()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### ToolBars

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QAction
from PyQt5.QtGui import QIcon


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):

        exitAct = QAction(QIcon('python-icon.png'), 'Exit', self)
        exitAct.setShortcut('Ctrl+Q')
        exitAct.triggered.connect(self.close)

        copyAct = QAction(QIcon('python-icon.png'), 'Copy', self)
        copyAct.setShortcut('Ctrl+C')

        pasteAct = QAction(QIcon('python-icon.png'), 'Paste', self)
        pasteAct.setShortcut('Ctrl+V')

        deleteAct = QAction(QIcon('python-icon.png'), 'Delete', self)
        deleteAct.setShortcut('Ctrl+D')

        saveAct = QAction(QIcon('python-icon.png'), 'Save', self)
        saveAct.setShortcut('Ctrl+S')

        self.toolbar = self.addToolBar('ToolBar')
        self.toolbar.addAction(exitAct)
        self.toolbar.addAction(copyAct)
        self.toolbar.addAction(pasteAct)
        self.toolbar.addAction(deleteAct)
        self.toolbar.addAction(saveAct)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### LineEdit

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLineEdit, QPushButton, QMessageBox


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.linedit = QLineEdit(self)
        self.linedit.move(200, 200)
        self.linedit.resize(280, 40)

        self.button = QPushButton('Show Text', self)
        self.button.move(270, 270)
        self.button.clicked.connect(self.onClick)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def onClick(self):
        text = self.linedit.text()
        print(text)
        QMessageBox.question(self, 'Line Edit', "You have typed {}".format(text),
                             QMessageBox.Ok, QMessageBox.Ok)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### 窗口位置

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLabel


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):

        self.label1 = QLabel('Please', self)
        self.label1.move(50, 50)

        self.label2 = QLabel('Subscribe', self)
        self.label2.move(100, 100)

        self.label3 = QLabel('My', self)
        self.label3.move(150, 150)

        self.label4 = QLabel('Channel', self)
        self.label4.move(200, 200)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### HBoxLayout和VBoxLayout

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QDialog, QPushButton, QMessageBox, QVBoxLayout, QHBoxLayout, QGroupBox


class Window(QDialog):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 300
        self.height = 100
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.horizontalLayout()

        vBox = QVBoxLayout()
        vBox.addWidget(self.groupBox)
        self.setLayout(vBox)

        self.show()


    def horizontalLayout(self):
        self.groupBox = QGroupBox('What is your favorite sport?')

        hBoxLayout = QHBoxLayout()

        button1 = QPushButton('Football', self)
        button1.clicked.connect(self.btn1Clicked)
        hBoxLayout.addWidget(button1)

        button2 = QPushButton('Cricket', self)
        hBoxLayout.addWidget(button2)

        button3 = QPushButton('Tennis', self)
        hBoxLayout.addWidget(button3)

        self.groupBox.setLayout(hBoxLayout)

    def btn1Clicked(self):
        QMessageBox.information(self, 'Football', 'Yes, I like football.')

if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### GridLayout

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QDialog, QPushButton, QVBoxLayout, QGroupBox, QGridLayout


class Window(QDialog):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.gridLayoutCreation()
        vBox = QVBoxLayout()
        vBox.addWidget(self.groupBox)
        self.setLayout(vBox)

        self.show()

    def gridLayoutCreation(self):
        self.groupBox = QGroupBox('Grid layout example')
        gridLayout = QGridLayout()

        gridLayout.addWidget(QPushButton('1'), 0, 0)
        gridLayout.addWidget(QPushButton('2'), 0, 1)
        gridLayout.addWidget(QPushButton('3'), 0, 2)

        gridLayout.addWidget(QPushButton('4'), 1, 0)
        gridLayout.addWidget(QPushButton('5'), 1, 1)
        gridLayout.addWidget(QPushButton('6'), 1, 2)

        self.groupBox.setLayout(gridLayout)

if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QCheckBox

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLabel, QCheckBox
from PyQt5.QtCore import Qt


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 680
        self.height = 500
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):

        checkBox = QCheckBox('Do you like football?', self)
        checkBox.move(100, 100)
        checkBox.resize(200, 20)
        checkBox.toggle()
        checkBox.stateChanged.connect(self.checkBoxChanged)

        self.label = QLabel('', self)
        self.label.move(100, 150)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.show()

    def checkBoxChanged(self, state):
        if state == Qt.Checked:
            self.label.setText('Yes, I like football.')
        else:
            self.label.setText('No, I do not like footbal')


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QSpinBox

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QSpinBox, QLabel, QVBoxLayout


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 300
        self.height = 200
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        vBox = QVBoxLayout()

        self.label = QLabel('Current Value', self)
        self.label.move(60, 60)
        vBox.addWidget(self.label)

        self.spinBox = QSpinBox(self)
        self.spinBox.move(60, 30)
        self.spinBox.setMinimum(1)
        self.spinBox.setMaximum(10)
        self.spinBox.valueChanged.connect(self.changeNumber)
        vBox.addWidget(self.spinBox)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def changeNumber(self):
        self.label.setText('Current Value {}'.format(self.spinBox.value()))


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### Image

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLabel
from PyQt5.QtGui import QPixmap


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 600
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.label = QLabel(self)
        self.label.setPixmap(QPixmap('python-icon.png'))
        self.label.setGeometry(self.top, self.letf, self.width, self.height)
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QSlider

#### Part1

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLabel, QWidget, QSlider, QLineEdit, QVBoxLayout
from PyQt5.QtCore import Qt


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 400
        self.height = 200
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        vBox = QVBoxLayout()
        self.lineEdit = QLineEdit(self)
        self.lineEdit.move(100, 50)

        vBox.addWidget(self.lineEdit)
        self.slider = QSlider(Qt.Horizontal, self)
        self.slider.move(100, 20)
        self.slider.setMinimum(1)
        self.slider.setMaximum(99)
        self.slider.setValue(20)
        self.slider.setTickPosition(QSlider.TicksBelow)     # 显示刻度
        self.slider.setTickInterval(10)                     # 刻度大小
        self.slider.valueChanged.connect(self.changeValue)
        vBox.addWidget(self.slider)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def changeValue(self):
        size = str(self.slider.value())
        self.lineEdit.setText(size)

if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

#### Part2

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QLabel, QWidget, QSlider, QLineEdit, QVBoxLayout
from PyQt5.QtCore import Qt
from PyQt5.QtGui import QPixmap


class Window(QWidget):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 400
        self.height = 200
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.slider = QSlider(Qt.Horizontal, self)
        self.slider.setGeometry(60, 60, 200, 20)
        self.slider.valueChanged.connect(self.changeValue)

        self.label = QLabel(self)
        self.label.setPixmap(QPixmap('python-icon.png'))
        self.label.setGeometry(60, 100, 150, 120)

        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)
        self.show()

    def changeValue(self, value):
        if value < 50:
            self.label.setPixmap(QPixmap('python-icon.png'))
        else:
            self.label.setPixmap(QPixmap(''))


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### Tables

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QTableWidget, QTableWidgetItem, QVBoxLayout


class Window(QWidget):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 400
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.createTable()
        vBox = QVBoxLayout()
        vBox.addWidget(self.tableWidget)
        self.setLayout(vBox)
        self.show()

    def createTable(self):
        self.tableWidget = QTableWidget()
        self.tableWidget.setRowCount(5)
        self.tableWidget.setColumnCount(3)
        self.tableWidget.setItem(0, 0, QTableWidgetItem('Name'))    # 表头
        self.tableWidget.setItem(0, 1, QTableWidgetItem('Email'))
        self.tableWidget.setItem(0, 2, QTableWidgetItem('Phone'))
        self.tableWidget.setColumnWidth(1, 200)         # 表格宽度


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QInputDialog

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QInputDialog, QLabel, QPushButton

class Window(QWidget):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 400
        self.height = 300
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Open Dialog', self)
        self.button.move(100, 100)
        self.button.clicked.connect(self.createInputDialog)

        self.label = QLabel('Hello', self)
        self.label.setGeometry(100, 150, 300, 50)

        self.show()

    def createInputDialog(self):
        text, ok = QInputDialog.getText(self, 'Input Dialog', 'Enter Your Name')

        if ok:
            self.label.setText(str(text))


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QFontDialog

```py
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QFontDialog, QTextEdit, QPushButton

class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 400
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Open Dialog', self)
        self.button.move(100, 100)
        self.button.setGeometry(100, 100, 100, 50)
        self.button.clicked.connect(self.createFontDialog)

        self.textEdit = QTextEdit(self)
        self.textEdit.setGeometry(100, 150, 200, 200)

        self.show()

    def createFontDialog(self):
        font, ok = QFontDialog.getFont()

        if ok:
            self.textEdit.setFont(font)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QColorDialog

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QFontDialog, QTextEdit, QPushButton, QColorDialog

class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 400
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Open Dialog', self)
        self.button.setGeometry(100, 100, 100, 50)
        self.button.clicked.connect(self.createFontDialog)

        self.button2 = QPushButton('Open Color Dialog', self)
        self.button2.setGeometry(200, 100, 100, 50)
        self.button2.clicked.connect(self.createColorDialog)

        self.textEdit = QTextEdit(self)
        self.textEdit.setGeometry(100, 150, 200, 200)

        self.show()

    def createFontDialog(self):
        font, ok = QFontDialog.getFont()

        if ok:
            self.textEdit.setFont(font)

    def createColorDialog(self):
        color = QColorDialog.getColor()
        self.textEdit.setTextColor(color)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QPrintDialog

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QTextEdit, QPushButton
from PyQt5.QtPrintSupport import QPrintDialog, QPrinter


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 400
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Print', self)
        self.button.setGeometry(100, 100, 100, 150)
        self.button.clicked.connect(self.createPrintDialog)

        self.textEdit = QTextEdit(self)
        self.textEdit.setGeometry(100, 150, 200, 200)

        self.show()

    def createPrintDialog(self):
        printer = QPrinter(QPrinter.HighResolution)
        dialog = QPrintDialog(printer, self)
        if dialog.exec_() == QPrintDialog.Accepted:
            self.textEdit.print_(printer)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QPrintPreviewDialog

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QTextEdit, QPushButton
from PyQt5.QtPrintSupport import QPrintDialog, QPrinter, QPrintPreviewDialog


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 400
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Print', self)
        self.button.setGeometry(100, 100, 100, 150)
        self.button.clicked.connect(self.createPrintDialog)

        self.button2 = QPushButton('Print Preview', self)
        self.button2.setGeometry(200, 100, 100, 50)
        self.button2.clicked.connect(self.printPreviewDialog)

        self.textEdit = QTextEdit(self)
        self.textEdit.setGeometry(100, 150, 200, 200)

        self.show()

    def createPrintDialog(self):
        printer = QPrinter(QPrinter.HighResolution)
        dialog = QPrintDialog(printer, self)
        if dialog.exec_() == QPrintDialog.Accepted:
            self.textEdit.print_(printer)

    def printPreviewDialog(self):
        printer = QPrinter(QPrinter.HighResolution)
        previewDialog = QPrintPreviewDialog(printer, self)
        previewDialog.paintRequested.connect(self.printPreview)
        previewDialog.exec_()

    def printPreview(self, printer):
        self.textEdit.print_(printer)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### QFileDialog

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QWidget, QTextEdit, QPushButton, QFileDialog


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 600
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Open File', self)
        self.button.setGeometry(100, 100, 100, 100)
        self.button.clicked.connect(self.openFileDialog)

        self.textedit = QTextEdit(self)
        self.textedit.setGeometry(100, 200, 400, 300)

        self.show()

    def openFileDialog(self):
        filename = QFileDialog.getOpenFileName(self, 'Open File', '.')

        if filename[0]:
            f = open(filename[0], 'r')

            with f:
                data = f.read()
                self.textedit.setText(data)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

### PDF Export

```python
import sys
from PyQt5 import QtGui
from PyQt5.QtWidgets import QApplication, QMainWindow, QTextEdit, QPushButton, QFileDialog
from PyQt5.QtCore import QFileInfo
from PyQt5.QtPrintSupport import QPrinter


class Window(QMainWindow):

    def __init__(self):
        super().__init__()

        self.title = 'PyQt5 Window'
        self.top = 100
        self.letf = 100
        self.width = 580
        self.height = 600
        self.setWindowIcon(QtGui.QIcon('python-icon.png'))

        self.initWindow()

    def initWindow(self):
        self.setWindowTitle(self.title)
        self.setGeometry(self.top, self.letf, self.width, self.height)

        self.button = QPushButton('Export PDF', self)
        self.button.setGeometry(100, 100, 100, 50)
        self.button.clicked.connect(self.printPDF)

        self.textEdit = QTextEdit(self)
        self.textEdit.setGeometry(100, 150, 400, 400)

        self.show()

    def printPDF(self):
        fn, _ = QFileDialog.getSaveFileName(self, 'Export PDF', None, 'PDF files (.pdf);;ALL files')
        if fn != '':
            if QFileInfo(fn).suffix() == "" : fn += '.pdf'
            printer = QPrinter(QPrinter.HighResolution)
            printer.setOutputFormat(QPrinter.PdfFormat)
            printer.setOutputFileName(fn)
            self.textEdit.document().print_(printer)


if __name__ == '__main__':
    app = QApplication(sys.argv)
    window = Window()
    sys.exit(app.exec_())
```

UI转换py文件

```python
$ pyuic5.bat UI_main.ui -o UI_main.py
```

### 转换Exe

```python
$ pyinstaller --onefile --windowed --icon=icon.ico myApp.py	# 使用inno setup compiler
```

## stylesheet

###  特定控件配置stylesheet

> 如果不指定控件，则会影响到子控件

```html
#centralwidget { border-image: url(images/bg.png) 0 0 0 0 stretch stretch; }	
```

## 播放mp3

### 方法1

```python

self.playlist = QtMultimedia.QMediaPlaylist()
self.url = QtCore.QUrl.fromLocalFile("test.mp3")
self.playlist.addMedia(QtMultimedia.QMediaContent(self.url))
self.playlist.setPlaybackMode(QtMultimedia.QMediaPlaylist.Loop)

self.player = QtMultimedia.QMediaPlayer()
self.player.setPlaylist(self.playlist)
self.player.play()
```

### 方法2

```python
self.player = QtMultimedia.QMediaPlayer()
self.content = QtCore.QUrl.fromLocalFile('test.mp3')
self.player.setMedia(QtMultimedia.QMediaContent(self.content))
self.player.setVolume(50)
self.player.play()
```

