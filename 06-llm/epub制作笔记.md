# epub制作笔记

## 翻译epub

### 安装翻译工具

```bash
git clone https://github.com/yuchou87/bilingual_book_maker.git

python3 -m venv .venv

source .venv/bin/activate

pip install -r requirements.txt -i https://mirrors.aliyun.com/pypi/simple/
```

### 翻译操作

```bash

# 测试使用
python3 make_book.py --book_name 'test_books/Introduction-to-Zig.epub' --openai_key ${OPENAI_API_KEY} --api_base 'https://openrouter.ai/api/v1' --model 'openai/o1-mini' --language zh-hans --test

# 翻译 - 默认双语
python3 make_book.py --book_name 'test_books/Introduction-to-Zig.epub' --openai_key ${OPENAI_API_KEY} --api_base 'https://openrouter.ai/api/v1' --model 'openai/o1-mini' --language zh-hans

# 翻译 - 仅目标语言
python3 make_book.py --book_name 'test_books/Introduction-to-Zig.epub' --openai_key ${OPENAI_API_KEY} --api_base 'https://openrouter.ai/api/v1' --model 'openai/o1-mini' --language zh-hans --single_translate
```

## 手动编辑或修复

### 使用vscode编辑修复

#### 使用unzip命令解压epub

```bash
unzip input.epub -d output_directory
```

- input.epub：你要解压的EPUB文件。
- output_directory：解压后的文件保存目录。

目录结构可能如下：

```bash
book_extracted/
├── mimetype
├── META-INF/
│   └── container.xml
└── OPS/
    ├── chapter1.xhtml
    ├── chapter2.xhtml
    └── ...
```

#### 使用tar命令打包epub

> 备注
>
> 1. mimetype文件顺序：mimetype文件必须是压缩包中的第一个文件，并且不能压缩。如果它不是第一个文件或被压缩，EPUB文件可能无法正确读取。
> 2. 目录结构：确保目录结构和文件位置符合EPUB标准（如META-INF/container.xml必须位于META-INF目录下，OPS目录下存放书籍内容）。

```bash
# 创建EPUB文件，注意mimetype必须是第一个文件
zip -X0 output.epub mimetype

# 添加META-INF/container.xml文件
zip -Xr9D output.epub META-INF/container.xml

# 添加OPS目录中的所有文件
zip -Xr9D output.epub EPUB/
```

命令解析：

- -X：防止修改文件的元数据（避免影响文件的权限等）。
- -0：表示不进行压缩，直接存储文件。这是非常重要的，因为mimetype文件必须以未压缩的形式存储在EPUB的最前面。
- -r9D：递归地压缩目录中的所有文件，并使用高压缩比（9）。-r表示递归，9表示最高压缩比，D表示在压缩时保留符号链接（如果有的话）。
- output.epub：这是生成的EPUB文件名。
- mimetype：确保mimetype是第一个文件，并且不压缩。
- META-INF/container.xml：EPUB文件的容器描述文件。
- OPS/或EPUB：所有书籍内容和资源文件。

### 使用专业工具sigil编辑修复

[sigil](https://sigil-ebook.com/sigil/)

一些Sigil的功能：

- GPLv3下的免费开源软件
- 跨平台：支持Windows、Mac和Linux
- 完整的UTF-16支持
- 支持EPUB 2和EPUB 3规范
- 多种视图：代码视图和预览视图
- 完全控制在代码视图中直接编辑EPUB语法
- 目录生成器，支持多级标题
- 元数据编辑器
- 用户界面已翻译为多种语言
- 可定制主题图标
- 拼写检查，支持默认字典和用户配置字典
- 完全支持正则表达式（PCRE）进行查找和替换
- 支持导入EPUB和HTML文件、图像以及样式表
- 所有导入的文件可以修正其格式，您的代码可以选择性地进行“美化”
- 插件支持
- 检查点支持（比较“快照”变化）
- 小点心和小狗！
