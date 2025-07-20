# hf

## 安装

```bash
pip install -U "huggingface_hub[cli]"

huggingface-cli --help

# 创建token，并登陆，默认保存在，$HOME/.cache/huggingface/token
huggingface-cli login


# 下载模型
huggingface-cli download microsoft/OmniParser-v2.0

# 下载数据集
huggingface-cli download HuggingFaceH4/ultrachat_200k --repo-type dataset

# 下载到指定目录
huggingface-cli download adept/fuyu-8b model-00001-of-00002.safetensors --local-dir fuyu

# 下载到指定缓存目录
huggingface-cli download adept/fuyu-8b --cache-dir ./path/to/cache

# 环境变量
huggingface-cli env
```
