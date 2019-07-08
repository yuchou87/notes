# gitlab基本使用说明

## git全局配置

```powershell
git config --global user.name "zouyu"
git config --global user.email "zouyu/user@youlu"
```

## 创建git新仓库

```powershell
git clone http://10.10.0.3/zouyu/mytest.git
cd mytest
echo "test" >README.md
git add README.md
git commit -m "add README"
git push -u origin master
```

## 已存在文件的的情况

```powershell
cd existing_folder
git init
git remote add origin http://10.10.0.3/zouyu/mytest.git
git add .
git commit
git push -u origin master
```

## 已存在git仓库的情况

```powershell
cd existing_repo
git remote add origin http://10.10.0.3/zouyu/mytest.git
git push -u origin --all
git push -u origin --tags
```

## 切换到具体开发版本库

```powershell
git branch					#查看当前分支
git branche v1				#创建v1分支，使用git checkout -b v1可直接创建和切换到v1分支
git checkout v1				#切换到v1分支
echo "ttttt" > test.txt		#创建test.txt
git add test.txt			#向v1分支添加test.txt文件
git commit -m 'test'		#添加提交备注
git push -u origin v1		#推送代码到远程v1库
```

## 使用示例

```powershell
D:\work\gitlab\tp [dev ≡ +1 ~1 -0 !]
$ git add .
D:\work\gitlab\tp [dev ≡ +1 ~1 -0 ~]
$ git commit -m "技能要求"
D:\work\gitlab\tp [dev ↑]
$ git push -u origin dev
D:\work\gitlab\tp [dev ≡]
```

# Git常用命令速查表

## 名词解释

```powershell
master	#默认开发分支
origin	#默认远程版本库
Head	#默认开发分支
Head^	#Head的父提交
```

## 创建版本库

```powershell
git clone <url>		#克隆远程版本库
git init			#初始化本地版本库
```

## 修改和提交

```powershell
git status			#查看状态
git diff			#查看变更内容
git add .			#跟踪素有改动过的文件
git add <file>		#跟踪指定的文件
git mv <old> <new>	#文件改名
git rm <file>		#删除文件
git rm --cached <file>	#停止跟踪文件但不删除
git commit -m "commit message"	#提交所有更新过的文件
git commit --amend		#修改最好一次提交
```

## 查看提交历史

```powershell
git log				#查看提交历史
git log -p <file>	#查看指定文件的提交历史
git blame <file>	#以列表方式查看指定文件的提交历史
```

## 撤销

```powershell
git reset --hard HEAD		#撤销工作目录中所有未提交文件的修改内容
git checkout HEAD <file>	#撤销指定的未提交文件的修改内容
git revert <commit>			#撤销指定的提交
```

## 分支与标签

```powershell
git branch					#显示所有本地分支
git checkout <branch/tag>	#切换到指定分支或标签
git branch <new-branch>		#创建新分支
git branch -d <branch>		#删除本地分支
git tag						#列出所有本地标签
git tag <tagname>			#基于最新提交创建标签
git tag -d <tagname>		#删除标签
```

## 合并与衍合

```powershell
git merge <branch>			#合并指定分支到当前分支
git rebase <branch>			#衍合指定分支到当前分支
```

## 远程操作

```powershell
git remote -v					#查看远程版本库信息
git remote show <remote>		#查看指定远程版本库信息
git remote add <remote> <url>	#添加远程版本库
git fetch <remote>				#从远程库获取代码
git pull <remote> <branch>		#下载代码及快速合并
git push <remote> <branch>		#上传代码及快速合并
git push <remote> :<branch/tag-name>	#删除远程分支或标签
git push --tags					#上传所有标签
```

# 参考资料

http://www.liaoxuefeng.com/wiki/0013739516305929606dd18361248578c67b8067c8c017b000