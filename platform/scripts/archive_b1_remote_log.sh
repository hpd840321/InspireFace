#!/usr/bin/env bash
# 从实机拉回 /tmp/rtsp_decode_smoke.log 到 platform/artifacts/b1/（需 sshpass + .env）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ENV_FILE="${ROOT}/platform/.env"
# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && set -a && source "${ENV_FILE}" && set +a

: "${DEVICE_SSH_HOST:?}"
: "${DEVICE_SSH_USER:?}"
PORT="${DEVICE_SSH_PORT:-22}"
OUT="${ROOT}/platform/artifacts/b1"
mkdir -p "${OUT}"
STAMP="$(date +%Y%m%d_%H%M%S)"

if ! command -v sshpass >/dev/null 2>&1; then
  echo "Need sshpass"
  exit 1
fi
export SSHPASS="${DEVICE_SSH_PASSWORD:-}"

sshpass -e scp -P "${PORT}" -o StrictHostKeyChecking=accept-new \
  "${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}:/tmp/rtsp_decode_smoke.log" \
  "${OUT}/rtsp_decode_smoke_${STAMP}.log" || {
  echo "WARN: remote log missing — run B.1 on device first"
  exit 1
}

echo "Archived: ${OUT}/rtsp_decode_smoke_${STAMP}.log"
# 一行摘要（若存在 frame= 进度）
grep -E "fps=|frame=" "${OUT}/rtsp_decode_smoke_${STAMP}.log" | tail -3 > "${OUT}/rtsp_decode_smoke_${STAMP}.summary.txt" || true
cat "${OUT}/rtsp_decode_smoke_${STAMP}.summary.txt" 2>/dev/null || true
