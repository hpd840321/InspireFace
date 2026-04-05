#!/usr/bin/env bash
# 将 platform/ 同步到实机并执行微计划中可自动化部分：
# A.1、A.2（RUN_REMOTE_A2=1 时）、B.6、可选 B.1（RTSP）、可选 C（mock 管控集成）；
# 可选 D.3 板上 pack stub、可选本机 Webhook 冒烟（默认均关闭）；
# 可选 P0-05：板上对 emitEventsPath 落盘目录或 .jsonl 跑 validate_pipeline_event_dir.py（stdout 含 VALIDATION_GATES）。
# 可选 P1-15：RUN_REMOTE_POLICY_PULL=1 时，在 SSH 目标机上 curl GET /v1/policies（CONTROL_PLANE_BASE_URL，默认 http://127.0.0.1:8080）；
#           板端无法访问 Center 时打印 SKIP + 原因，整段脚本仍 exit 0（不误报绿）。清单与回滚见 platform/docs/REMOTE-PLAN-POLICY-SEGMENT.md。
# 依赖：sshpass、rsync；本机已配置 platform/.env（见 .env.example）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
ENV_FILE="${ROOT}/platform/.env"
if [[ -f "${ENV_FILE}" ]]; then
  # shellcheck source=/dev/null
  set -a && source "${ENV_FILE}" && set +a
fi

: "${DEVICE_SSH_HOST:?set DEVICE_SSH_HOST or create platform/.env}"
: "${DEVICE_SSH_USER:?set DEVICE_SSH_USER}"
DEVICE_SSH_PORT="${DEVICE_SSH_PORT:-22}"
DEVICE_SSH_PASSWORD="${DEVICE_SSH_PASSWORD:-}"
DEVICE_INSPIREFACE_LIB="${DEVICE_INSPIREFACE_LIB:-}"
DEVICE_INSPIREFACE_PACK="${DEVICE_INSPIREFACE_PACK:-}"
DEVICE_INSPIREFACE_PACK_FILE="${DEVICE_INSPIREFACE_PACK_FILE:-}"
DEVICE_A2_TEST_IMAGE="${DEVICE_A2_TEST_IMAGE:-}"
DEVICE_SSH_HOME="${DEVICE_SSH_HOME:-/home/${DEVICE_SSH_USER}}"
REMOTE_KIT="${DEVICE_REMOTE_KIT_DIR:-inspireface-platform-kit}"
DEVICE_RTSP_URL="${DEVICE_RTSP_URL:-}"
DEVICE_RTSP_SMOKE_SECONDS="${DEVICE_RTSP_SMOKE_SECONDS:-90}"
RUN_REMOTE_CONTROL_PLANE_SMOKE="${RUN_REMOTE_CONTROL_PLANE_SMOKE:-1}"
RUN_REMOTE_A2="${RUN_REMOTE_A2:-1}"
RUN_REMOTE_PACK_STUB="${RUN_REMOTE_PACK_STUB:-0}"
RUN_REMOTE_D_WEBHOOK_LOCAL="${RUN_REMOTE_D_WEBHOOK_LOCAL:-0}"
RUN_REMOTE_P0_05_VALIDATE="${RUN_REMOTE_P0_05_VALIDATE:-0}"
DEVICE_EVENTS_VALIDATE_TARGET="${DEVICE_EVENTS_VALIDATE_TARGET:-}"
RUN_REMOTE_POLICY_PULL="${RUN_REMOTE_POLICY_PULL:-0}"
CONTROL_PLANE_BASE_URL="${CONTROL_PLANE_BASE_URL:-http://127.0.0.1:8080}"

if ! command -v sshpass >/dev/null 2>&1; then
  echo "Install sshpass for non-interactive SSH."
  exit 1
fi
if ! command -v rsync >/dev/null 2>&1; then
  echo "Install rsync."
  exit 1
fi

export SSHPASS="${DEVICE_SSH_PASSWORD}"
export RSYNC_RSH="sshpass -e ssh -o StrictHostKeyChecking=accept-new -p ${DEVICE_SSH_PORT}"

echo "== rsync platform/ -> ${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}:${REMOTE_KIT}/"
rsync -az --delete \
  -e "${RSYNC_RSH}" \
  "${ROOT}/platform/" "${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}:${REMOTE_KIT}/"

run_remote() {
  sshpass -e ssh -o StrictHostKeyChecking=accept-new -p "${DEVICE_SSH_PORT}" \
    "${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}" "$@"
}

echo "== remote: uname =="
run_remote uname -a

if [[ -n "${DEVICE_INSPIREFACE_LIB}" ]]; then
  echo "== remote: A.1 verify_lib_inspireface.sh ${DEVICE_INSPIREFACE_LIB} =="
  run_remote bash "${REMOTE_KIT}/scripts/verify_lib_inspireface.sh" "${DEVICE_INSPIREFACE_LIB}"
else
  echo "SKIP A.1: DEVICE_INSPIREFACE_LIB empty"
fi

if [[ "${RUN_REMOTE_A2}" == "1" && -n "${DEVICE_INSPIREFACE_PACK}" && -n "${DEVICE_A2_TEST_IMAGE}" ]]; then
  echo "== remote: A.2 a2_featurehub_image_smoke.py =="
  PACK_Q=$(printf '%q' "${DEVICE_INSPIREFACE_PACK}")
  IMG_Q=$(printf '%q' "${DEVICE_A2_TEST_IMAGE}")
  # 部分精简系统无 GNU coreutils timeout，此处直接跑 Python（可自行包一层 watchdog）
  run_remote bash -c "python3 ${DEVICE_SSH_HOME}/${REMOTE_KIT}/scripts/a2_featurehub_image_smoke.py ${PACK_Q} ${IMG_Q}"
else
  if [[ "${RUN_REMOTE_A2}" != "1" ]]; then
    echo "SKIP A.2: RUN_REMOTE_A2!=1 (fast path)"
  else
    echo "SKIP A.2: set DEVICE_INSPIREFACE_PACK and DEVICE_A2_TEST_IMAGE in platform/.env"
  fi
fi

echo "== remote: B.6 validate_events.py =="
# 注意：bash -c "cd ~/..." 中 ~ 在双引号内不展开，故直接调用脚本绝对路径形式的 ~
run_remote "python3 ~/${REMOTE_KIT}/scripts/validate_events.py"

if [[ -n "${DEVICE_RTSP_URL}" ]]; then
  echo "== remote: B.1 rtsp_decode_smoke.sh (${DEVICE_RTSP_SMOKE_SECONDS}s) =="
  URL_Q=$(printf '%q' "${DEVICE_RTSP_URL}")
  run_remote bash -c "bash ${DEVICE_SSH_HOME}/${REMOTE_KIT}/scripts/rtsp_decode_smoke.sh ${URL_Q} ${DEVICE_RTSP_SMOKE_SECONDS}"
else
  echo "SKIP B.1: set DEVICE_RTSP_URL in platform/.env"
fi

if [[ "${RUN_REMOTE_CONTROL_PLANE_SMOKE}" == "1" ]]; then
  echo "== remote: C.2–C.4 control_plane_local_smoke.sh =="
  run_remote bash "${REMOTE_KIT}/scripts/control_plane_local_smoke.sh"
else
  echo "SKIP C: RUN_REMOTE_CONTROL_PLANE_SMOKE!=1"
fi

PACK_STUB_PATH="${DEVICE_INSPIREFACE_PACK_FILE:-${DEVICE_INSPIREFACE_PACK:-}}"
if [[ "${RUN_REMOTE_PACK_STUB}" == "1" && -n "${PACK_STUB_PATH}" ]]; then
  echo "== remote: D.3 pack_version_guard_stub.sh (${PACK_STUB_PATH}) =="
  PACK_Q=$(printf '%q' "${PACK_STUB_PATH}")
  run_remote bash -c "export DEVICE_INSPIREFACE_PACK=${PACK_Q} && bash ${DEVICE_SSH_HOME}/${REMOTE_KIT}/scripts/pack_version_guard_stub.sh"
else
  if [[ "${RUN_REMOTE_PACK_STUB}" == "1" ]]; then
    echo "SKIP D.3 pack stub: set DEVICE_INSPIREFACE_PACK_FILE (file, preferred) or DEVICE_INSPIREFACE_PACK (must be existing file for stub)"
  else
    echo "SKIP D.3 pack stub: RUN_REMOTE_PACK_STUB!=1"
  fi
fi

if [[ "${RUN_REMOTE_D_WEBHOOK_LOCAL}" == "1" ]]; then
  echo "== local: D webhook smoke (d_webhook_local_smoke.sh) =="
  bash "${ROOT}/platform/scripts/d_webhook_local_smoke.sh"
else
  echo "SKIP local D webhook: RUN_REMOTE_D_WEBHOOK_LOCAL!=1"
fi

if [[ "${RUN_REMOTE_P0_05_VALIDATE}" == "1" && -n "${DEVICE_EVENTS_VALIDATE_TARGET}" ]]; then
  echo "== remote: P0-05 validate_pipeline_event_dir.py (${DEVICE_EVENTS_VALIDATE_TARGET}) =="
  T_Q=$(printf '%q' "${DEVICE_EVENTS_VALIDATE_TARGET}")
  run_remote bash -c "python3 ${DEVICE_SSH_HOME}/${REMOTE_KIT}/scripts/validate_pipeline_event_dir.py ${T_Q}"
else
  if [[ "${RUN_REMOTE_P0_05_VALIDATE}" == "1" ]]; then
    echo "SKIP P0-05: set DEVICE_EVENTS_VALIDATE_TARGET to board path (.jsonl or dir of *.json)"
  else
    echo "SKIP P0-05: RUN_REMOTE_P0_05_VALIDATE!=1"
  fi
fi

if [[ "${RUN_REMOTE_POLICY_PULL}" == "1" ]]; then
  echo "== optional P1-15: remote GET /v1/policies (see platform/docs/REMOTE-PLAN-POLICY-SEGMENT.md) =="
  POLICY_URL="${CONTROL_PLANE_BASE_URL%/}/v1/policies"
  echo "Doc checklist: ${ROOT}/platform/docs/REMOTE-PLAN-POLICY-SEGMENT.md"
  echo "Example curl (on device): curl -sfS --connect-timeout 3 --max-time 15 ${POLICY_URL}"
  set +e
  POLICY_OUT=$(run_remote curl -sfS --connect-timeout 3 --max-time 15 "${POLICY_URL}" 2>&1)
  POLICY_RC=$?
  set -e
  if [[ "${POLICY_RC}" -eq 0 ]]; then
    echo "${POLICY_OUT}" | head -c 1200
    echo ""
    echo "P1-15 policy GET: OK (truncated above)"
  else
    echo "SKIP P1-15 policy pull: device cannot reach Center at ${POLICY_URL} (curl exit ${POLICY_RC}). Reason (stderr/stdout): ${POLICY_OUT}"
    echo "Not a smoke failure — verify routing or set CONTROL_PLANE_BASE_URL to a reachable Center."
  fi
else
  echo "SKIP P1-15 policy pull: RUN_REMOTE_POLICY_PULL!=1"
fi

echo "== done: platform kit synced + remote smoke OK =="
