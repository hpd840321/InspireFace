#!/usr/bin/env bash
# A.1 — 目标板加载 libInspireFace 验证（闭环：ldd + 可选符号探测）
set -euo pipefail

LIB="${1:-}"
if [[ -z "${LIB}" ]]; then
  echo "Usage: $0 /path/to/libInspireFace.so"
  echo "Example (on device): $0 /usr/lib/libInspireFace.so"
  exit 2
fi

if [[ ! -f "${LIB}" ]]; then
  echo "ERROR: not a file: ${LIB}"
  exit 1
fi

echo "== File =="
file "${LIB}"
echo "== ldd (loader deps) =="
if command -v ldd >/dev/null 2>&1; then
  ldd "${LIB}" || true
else
  echo "ldd not available; skip"
fi

echo "== Export HFLaunchInspireFace (optional) =="
if command -v nm >/dev/null 2>&1; then
  nm -D "${LIB}" 2>/dev/null | grep -F "HFLaunchInspireFace" || \
    echo "WARN: symbol not found (may be hidden by symbol hiding — try readelf -Ws)"
else
  echo "nm not available; skip"
fi

echo "A.1 checklist done. Pass criteria: ldd 无 not found；板端最小程序可 dlopen + HFLaunchInspireFace 返回 HSUCCEED。"
