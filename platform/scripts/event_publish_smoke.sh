#!/usr/bin/env bash
# 向本机 Webhook 校验服务 POST 一条示例事件（与 FEATURE-TREE M4 / D 段联调）。
# 前置：另一终端运行：python3 platform/scripts/webhook_sink_validate.py --port 18090
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HOST="${WEBHOOK_SMOKE_HOST:-127.0.0.1}"
PORT="${WEBHOOK_SMOKE_PORT:-18090}"
EVENT_JSON="${EVENT_PUBLISH_SAMPLE:-$ROOT/examples/events/face-capture-only.json}"
if [[ ! -f "$EVENT_JSON" ]]; then
  echo "Missing sample: $EVENT_JSON" >&2
  exit 2
fi
exec curl -sS -f -X POST "http://${HOST}:${PORT}/" \
  -H 'Content-Type: application/json' \
  --data-binary "@${EVENT_JSON}"
