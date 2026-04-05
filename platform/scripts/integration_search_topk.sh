#!/usr/bin/env bash
# C.2–C.4 — 集成测试包装（urllib 实现见 integration_search_topk.py）
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
exec python3 "${DIR}/integration_search_topk.py" "$@"
