#!/usr/bin/env bash
# B.1 — RTSP 纯解码计数闭环（无 InspireFace）
set -euo pipefail

URL="${1:-}"
SECS="${2:-600}"
if [[ -z "${URL}" ]]; then
  echo "Usage: $0 rtsp://host/stream [seconds]"
  echo "Acceptance: process runs full duration, prints frame/PTS stats, no crash."
  exit 2
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg not found"
  exit 1
fi

echo "Decoding ${URL} for ${SECS}s (null output, log stats every 5s) ..."
# -stimeout for RTSP microseconds — optional; remove if unsupported build
ffmpeg -hide_banner -loglevel info \
  -rtsp_transport tcp \
  -i "${URL}" \
  -t "${SECS}" \
  -f null - 2>&1 | tee "/tmp/rtsp_decode_smoke.log"

echo "B.1 done. Check /tmp/rtsp_decode_smoke.log for fps/drop."
