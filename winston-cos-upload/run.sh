#!/usr/bin/env bash
set -euo pipefail

# 用法：
#   winston-cos-upload --path /path/to/file.png
#   winston-cos-upload --path ./out.mp4 --prefix uploads/
#   winston-cos-upload --path ./a.txt --key uploads/custom-name.txt --overwrite true
#
# 输出：
#   JSON: {"file":"...","url":"...","key":"...","size":123}

COSCMD_BIN="${COSCMD_BIN:-$HOME/.local/bin/coscmd}"

# 写死：当前 bucket 的公网访问域名
PUBLIC_URL_BASE="https://openclaw-1358988251.cos.na-siliconvalley.myqcloud.com"

DEFAULT_PREFIX="${DEFAULT_PREFIX:-uploads/}"

path=""
key=""
prefix="$DEFAULT_PREFIX"
overwrite="true"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --path) path="$2"; shift 2;;
    --key) key="$2"; shift 2;;
    --prefix) prefix="$2"; shift 2;;
    --overwrite) overwrite="$2"; shift 2;;
    -h|--help)
      echo "用法: $0 --path <本地文件> [--key <云端key>] [--prefix uploads/] [--overwrite true|false]" >&2
      exit 0
      ;;
    *)
      echo "未知参数: $1" >&2
      exit 2
      ;;
  esac
done

if [[ -z "${path}" ]]; then
  echo "缺少 --path" >&2
  exit 2
fi
if [[ ! -f "${path}" ]]; then
  echo "文件不存在: ${path}" >&2
  exit 2
fi
if [[ ! -x "${COSCMD_BIN}" ]]; then
  echo "coscmd 不存在或不可执行: ${COSCMD_BIN}" >&2
  exit 2
fi

# 规范化 prefix
if [[ -n "${prefix}" && "${prefix: -1}" != "/" ]]; then
  prefix="${prefix}/"
fi

base="$(basename -- "${path}")"
name="${base%.*}"
ext=""
if [[ "${base}" == *.* ]]; then
  ext=".${base##*.}"
fi

ts="$(date +%Y%m%d-%H%M%S)"

if [[ -z "${key}" ]]; then
  key="${prefix}${name}-${ts}${ext}"
fi

upload_args=()
if [[ "${overwrite}" == "true" ]]; then
  upload_args+=("-f")
fi

"${COSCMD_BIN}" upload "${upload_args[@]}" "${path}" "${key}" >/dev/null

size="$(wc -c < "${path}" | tr -d " ")"

# 拼 URL
url="${PUBLIC_URL_BASE%/}/${key#./}"
url="${url// /%20}"

python3 - <<PY
import json
print(json.dumps({"file":"$path","url":"$url","key":"$key","size":int("$size")}, ensure_ascii=False))
PY
