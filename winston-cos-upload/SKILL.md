---
name: winston-cos-upload
description: 将本地文件上传到云端对象存储，并输出云端可访问 URL（适合截图/视频/日志等产物交付）
metadata: {"openclaw":{"emoji":"☁️","requires":{"bins":["coscmd","python3","bash"]}}}
---

## 功能
将本地文件上传到云端对象存储，并输出可访问的云端 URL（适合截图/视频/日志等产物的分享链接）。

## 适用场景
- Playwright 截图生成后，快速得到可访问链接
- 生成 mp4/zip/json/txt 等文件后，需要发给手机/同事查看
- message 工具发媒体不稳定时，作为统一的“对外可访问文件交付”方式

## 依赖/前置条件
- 服务器已安装 `coscmd`（默认路径：`~/.local/bin/coscmd`）
- COS 凭证已配置（默认：`/home/ubuntu/.cos.conf`）
- Bucket 为可公网访问（如 public-read 或对象可读）

## 参数
- `--path`（必填）：本地文件路径
- `--key`（可选）：云端对象 key（不填则自动生成）
- `--prefix`（可选，默认 `uploads/`）：云端 key 前缀目录
- `--overwrite`（可选，默认 `true`）：若 key 已存在是否覆盖

## 默认命名策略（当不传 --key）
自动生成：
`uploads/<原文件名>-<YYYYMMDD-HHMMSS>.<ext>`

## 输出（JSON）
- `file`：本地文件路径
- `url`：云端可访问 URL
- `key`：云端对象 key
- `size`：本地文件大小（字节）

## 安全提示
该 skill 默认输出“公网可访问链接”。请勿上传敏感信息（如密钥、cookie、个人隐私内容），除非你明确知道该对象不可公开访问。
