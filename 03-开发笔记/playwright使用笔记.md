# playwright 使用笔记

## 1. 快速入门

### 1.1 安装

```bash
# ubuntu依赖库
sudo apt-get install libdbus-glib-1-2
sudo apt-get install libgles2
sudo apt install libharfbuzz-icu0

pip3 install playwright
# 安装浏览器
python3 -m playwright install
```

### 1.2 示例

```bash
from playwright import sync_playwright

with sync_playwright() as p:
    for browser_type in [p.chromium, p.firefox]:
        browser = browser_type.launch()
        page = browser.newPage()
        page.goto('https://www.baidu.com/')
        page.screenshot(path=f'example-{browser_type.name}.png')
        browser.close()
```

## 参考资料

1. [playwright-python](https://github.com/microsoft/playwright-python)
2. [Documentation](https://playwright.dev/)
3. [pytest-playwright](https://github.com/microsoft/playwright-pytest#readme)
