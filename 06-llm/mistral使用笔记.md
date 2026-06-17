# Mistral 使用笔记

## 1. 安装

```bash
git clone https://github.com/EricLBuehler/mistral.rs.git
cd mistral.rs

cargo build --release --all-features
sudo cp target/release/mistralrs-server /usr/local/bin/
```

## 2. 使用

```bash
mistralrs-server --port 1234 run -m Qwen/Qwen3-4B
mistralrs-server --port 1234 --isq 4 run -m Qwen/Qwen3-4B

curl http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model": "default", "messages": [{"role": "user", "content": "Hello!"}]}'

curl http://localhost:1234/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model": "Qwen/Qwen3-4B", "messages": [{"role": "user", "content": "Hello!"}]}'
```
