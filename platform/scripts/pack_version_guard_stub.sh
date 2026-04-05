#!/usr/bin/env bash
# D.3 — 启动前 pack 路径负例/正例示例（边侧应内嵌到进程入口）
set -euo pipefail
EXPECTED="${DEVICE_INSPIREFACE_PACK:-}"
if [[ -z "${EXPECTED}" ]]; then
  echo "Set DEVICE_INSPIREFACE_PACK to the file Launch expects"
  exit 2
fi
if [[ ! -f "${EXPECTED}" ]]; then
  echo "FATAL: pack missing or not a file: ${EXPECTED}"
  exit 1
fi
echo "OK: pack present: ${EXPECTED} ($(wc -c < "${EXPECTED}") bytes)"
exit 0
