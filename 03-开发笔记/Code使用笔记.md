# Code使用笔记

## 基本操作

### 基础命令

```shell
code --help						# 帮助手册
code -r -g package.json:128		# 打开package.json，并跳转到128行
code -r -d a.txt b.txt			# 对比a.txt和b.txt文件内容
echo Hello World | code -		# 快速创建文本
```

### 光标移动

```shell
[Ctrl + 左方向键]  | [Option + 左方向键]		# 按单词光标移动
[Home + 左右方向键] | [Cmd + 左右方向键] 			# 光标移动行首和行末
[Ctrl + Shift + \] | [Cmd + Shift + \]			# 光标按代码块移动
[Ctrl + Home/End]| [Cmd + 上下方向键]			# 光标移动到文档第一行和最后一行
```

### 文本选择

```shell
[Ctrl + 左方向键 + Shift]  | [Option + 左方向键 + Shift]		# 按单词选择
[Home + 左右方向键 + Shift] | [Cmd + 左右方向键 + Shift] 			# 按行选择
[Ctrl + Home/End + Shift]| [Cmd + 上下方向键 + Shift]			# 按全文选择
```

### 删除操作

```shell
[Ctrl + Shift + K] | [Cmd + Shift + K]		# 删除当前代码
```

### 编程相关

```shell
[Ctrl + /] | [Cmd + /]						# 注释代码
[Alt + Shift + F] | [Option + Shift + F]	# 代码格式化	
[F2]										# 选中函数/变量名 + F2
[Ctrl + Shift + 左右方括号] | [Cmd + Shift + 左右方括号]	# 代码折叠和展开
```

### 文本跳转

```shell
[Ctrl + Tab] | [Option + Tab]			# 当前打开页切换
[Ctrl + P] | [Cmd + P]					# 最近打开页切换，结合[Ctrl + Enter] | [Cmd + Enter]
```

### 行跳转

```shell
[Ctrl + g]				# 输入:1
[Ctrl + P]				# 输入文件名:2
```

### 符号跳转

```shell
[Ctrl + Shift + O] | [Cmd + Shift + O]
```

### 定义和实现跳转

```shell
[Ctrl + F12] | [Cmd + F12]	
```

### 引用跳转

```shell
[Shift + F12]
```

### 代码片段

```shell

```

### 搜索

```shell
[Ctrl + F] | [Cmd + F]		# 搜索
```

### 工作台

```shell
[Ctrl + Shift + E]			# 文件资源管理器
[Ctrl + Shift + F]			# 跨文件搜索
[Ctrl + Shift + G]			# 源代码管理
[Ctrl + Shift + D]			# 启动和调试
[Ctrl + Shift + X]			# 管理插件
[Ctrl + Shift + P]			# 查找并运行所有命令，F1
```

### 终端

```shell
[Ctrl + `]					# 创建和隐藏终端
[Ctrl + Shift + `]			# 创建终端
```

