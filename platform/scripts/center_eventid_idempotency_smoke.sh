#!/usr/bin/env bash
# P0-09：对 center ingest 连续 POST 两次相同 body（含 eventId），断言库内仅一条（通过 /v1/events/recent?eventId= 计数）。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CENTER_BASE_URL="${CENTER_BASE_URL:-http://127.0.0.1:9090}"
CENTER_INGEST_URL="${CENTER_INGEST_URL:-${CENTER_BASE_URL}/v1/events/ingest}"
SAMPLE="${CENTER_IDEMPOTENCY_SAMPLE:-$ROOT/examples/events/face-capture-with-eventid.json}"
VALIDATE="${ROOT}/scripts/validate_pipeline_event.py"

[[ -f "$SAMPLE" ]] || { echo "missing $SAMPLE" >&2; exit 2; }
[[ -f "$VALIDATE" ]] || { echo "missing $VALIDATE" >&2; exit 2; }

python3 "$VALIDATE" "$SAMPLE" >/dev/null

IFS=$'\t' read -r EID ENC_EID < <(python3 -c "
import json, urllib.parse, sys
p = sys.argv[1]
with open(p, encoding='utf-8') as f:
    e = json.load(f)['eventId']
print(e + chr(9) + urllib.parse.quote(e, safe=''))
" "$SAMPLE")

[[ -n "$EID" ]] || { echo "sample missing eventId" >&2; exit 2; }

echo "== POST x2 (same body, eventId=$EID) =="
curl -sS -f -X POST "$CENTER_INGEST_URL" -H 'Content-Type: application/json' --data-binary "@${SAMPLE}" | python3 -m json.tool
curl -sS -f -X POST "$CENTER_INGEST_URL" -H 'Content-Type: application/json' --data-binary "@${SAMPLE}" | python3 -m json.tool

echo "== GET /v1/events/recent?eventId=... =="
out="$(curl -sS -f "${CENTER_BASE_URL}/v1/events/recent?eventId=${ENC_EID}&limit=20")"
echo "$out" | python3 -m json.tool

export RECENT_OUT="$out"
export EXPECT_EID="$EID"
python3 << 'PY'
import json, os, sys

data = json.loads(os.environ["RECENT_OUT"])
eid = os.environ["EXPECT_EID"]
items = [x for x in (data.get("items") or []) if x.get("eventId") == eid]
if len(items) != 1:
    print(f"FAIL: expected 1 row for eventId={eid!r}, got {len(items)}", file=sys.stderr)
    sys.exit(1)
print("OK: P0-09 idempotency — single row for eventId after double POST")
PY
