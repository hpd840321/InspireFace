#!/usr/bin/env bash
# D — 本机 Webhook 冒烟：起 webhook_sink_validate.py，用 Python urllib POST 示例事件（不依赖 curl）。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PORT="${WEBHOOK_SMOKE_PORT:-18090}"
SINK_PY="${ROOT}/platform/scripts/webhook_sink_validate.py"
JSON="${ROOT}/platform/examples/events/face-match-ok.json"

cleanup() {
  if [[ -n "${SINK_PID:-}" ]]; then
    kill "${SINK_PID}" 2>/dev/null || true
    wait "${SINK_PID}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

[[ -f "${SINK_PY}" ]] || { echo "missing ${SINK_PY}"; exit 2; }
[[ -f "${JSON}" ]] || { echo "missing ${JSON}"; exit 2; }

python3 "${SINK_PY}" --host 127.0.0.1 --port "${PORT}" &
SINK_PID=$!
sleep 0.6

export D_WEBHOOK_JSON="${JSON}"
export D_WEBHOOK_PORT="${PORT}"
python3 << 'PY'
import json
import os
import urllib.error
import urllib.request

port = os.environ["D_WEBHOOK_PORT"]
path = os.environ["D_WEBHOOK_JSON"]
with open(path, "rb") as f:
    body = f.read()
req = urllib.request.Request(
    f"http://127.0.0.1:{port}/",
    data=body,
    headers={"Content-Type": "application/json"},
    method="POST",
)
try:
    with urllib.request.urlopen(req, timeout=10) as resp:
        if resp.status != 200:
            raise SystemExit(f"expected HTTP 200, got {resp.status}")
        out = resp.read().decode()
except urllib.error.HTTPError as e:
    raise SystemExit(f"HTTP error: {e.code} {e.read()!r}") from e
data = json.loads(out)
if data.get("status") != "accepted":
    raise SystemExit(f"unexpected body: {out!r}")
print("OK: webhook sink accepted sample event")
PY
