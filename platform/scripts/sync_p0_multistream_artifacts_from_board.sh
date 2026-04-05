#!/usr/bin/env bash
# 从 RK3588 板拉回 P0-04 / P0-05 相关产物到 platform/artifacts/p0-multistream/board-pull-<时间戳>/
# 依赖：platform/.env 中 DEVICE_SSH_HOST、DEVICE_SSH_USER；可选 DEVICE_SSH_PORT、DEVICE_SSH_PASSWORD + sshpass
#
# 用法（在 InspireFace 仓库根，或与 remote_plan_smoke 相同 cwd）：
#   bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh
#   bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh --full-events   # 含完整 events.jsonl（体积大）
#   REMOTE_DIR=/other/path bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ENV_FILE="${ROOT}/platform/.env"
# shellcheck source=/dev/null
[[ -f "${ENV_FILE}" ]] && set -a && source "${ENV_FILE}" && set +a

: "${DEVICE_SSH_HOST:?set in platform/.env}"
: "${DEVICE_SSH_USER:?set in platform/.env}"
PORT="${DEVICE_SSH_PORT:-22}"
REMOTE_BASE="${REMOTE_DIR:-${DEVICE_P0_MULTISTREAM_DIR:-/home/pi/artifacts/p0-multistream}}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${ROOT}/platform/artifacts/p0-multistream/board-pull-${STAMP}"
FULL_EVENTS=0
for a in "$@"; do
  [[ "$a" == "--full-events" ]] && FULL_EVENTS=1
done

mkdir -p "${OUT}/evidence" "${OUT}/run"

REMOTE="${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}"

run_scp() {
  if [[ -n "${DEVICE_SSH_PASSWORD:-}" ]] && command -v sshpass >/dev/null 2>&1; then
    SSHPASS="${DEVICE_SSH_PASSWORD}" sshpass -e scp -P "${PORT}" -o StrictHostKeyChecking=accept-new "$@"
  else
    scp -P "${PORT}" -o StrictHostKeyChecking=accept-new "$@"
  fi
}

run_ssh() {
  if [[ -n "${DEVICE_SSH_PASSWORD:-}" ]] && command -v sshpass >/dev/null 2>&1; then
    SSHPASS="${DEVICE_SSH_PASSWORD}" sshpass -e ssh -p "${PORT}" -o StrictHostKeyChecking=accept-new "$@"
  else
    ssh -p "${PORT}" -o StrictHostKeyChecking=accept-new "$@"
  fi
}

echo "[sync] -> ${OUT}"
echo "[sync] remote ${REMOTE}:${REMOTE_BASE}"

# evidence/（校验报告、快照、edge_core 日志等；tar 避免远端 glob 与 scp -r 差异）
if run_ssh "${REMOTE}" "test -d ${REMOTE_BASE}/evidence" 2>/dev/null; then
  run_ssh "${REMOTE}" "tar cf - -C ${REMOTE_BASE}/evidence ." | (cd "${OUT}/evidence" && tar xf -) || true
else
  echo "WARN: remote ${REMOTE_BASE}/evidence not found"
fi

# run/ 下配置与 state（小文件）
for f in state.json edge-core-p0-multistream.yaml; do
  run_scp "${REMOTE}:${REMOTE_BASE}/run/${f}" "${OUT}/run/${f}" 2>/dev/null || true
done
while IFS= read -r ypath; do
  [[ -z "$ypath" ]] && continue
  run_scp "${REMOTE}:${ypath}" "${OUT}/run/$(basename "$ypath")" 2>/dev/null || true
done < <(run_ssh "${REMOTE}" "ls -1 ${REMOTE_BASE}/run/*.yaml 2>/dev/null" || true)

# events.jsonl：默认只拉前 15000 行样本，避免数百 MB 占盘
EVENTS_REMOTE="${REMOTE_BASE}/run/events.jsonl"
if run_ssh "${REMOTE}" "test -f ${EVENTS_REMOTE}" 2>/dev/null; then
  if [[ "${FULL_EVENTS}" -eq 1 ]]; then
    echo "[sync] pulling FULL events.jsonl (may be large) ..."
    run_scp "${REMOTE}:${EVENTS_REMOTE}" "${OUT}/run/events.jsonl"
  else
    echo "[sync] pulling events.jsonl sample (first 15000 lines) ..."
    run_ssh "${REMOTE}" "head -n 15000 '${EVENTS_REMOTE}'" > "${OUT}/run/board-events-head-15000.jsonl" || true
    run_ssh "${REMOTE}" "wc -l < '${EVENTS_REMOTE}'" | tr -d '\r' > "${OUT}/run/events.jsonl.linecount-on-board.txt" || true
  fi
else
  echo "WARN: remote ${EVENTS_REMOTE} not found"
fi

# README 指针
cat > "${OUT}/README.txt" << EOF
Synced from ${REMOTE}:${REMOTE_BASE}
UTC stamp: ${STAMP}
LOCAL_OUT=${OUT}

Re-validate sample (minimal), from InspireFace repo root:
  python3 platform/scripts/validate_pipeline_event_dir.py \\
    ${OUT}/run/board-events-head-15000.jsonl

Full events on board: ${EVENTS_REMOTE}
Use --full-events to scp entire file next time.
EOF

echo "[sync] done: ${OUT}"
ls -la "${OUT}/evidence" "${OUT}/run" 2>/dev/null || ls -la "${OUT}"
