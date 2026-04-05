#!/usr/bin/env bash
# C.2–C.4 — 在本机（或实机）一次拉起 mock 管控并跑 integration_search_topk.py
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "${DIR}/.." && pwd)"
PORT="${1:-18080}"
export CONTROL_PLANE="http://127.0.0.1:${PORT}"

python3 "${ROOT}/scripts/mock_control_plane.py" --port "${PORT}" &
mock_pid=$!
cleanup() {
  kill "${mock_pid}" 2>/dev/null || true
  wait "${mock_pid}" 2>/dev/null || true
}
trap cleanup EXIT
sleep 0.8

echo "== C.2–C.4 integration_search_topk.py -> ${CONTROL_PLANE} =="
python3 "${ROOT}/scripts/integration_search_topk.py"
echo "== control plane smoke OK =="
