#!/usr/bin/env bash
# D.1 — MQTT 订阅冒烟（需本地 mosquitto）。
# Webhook 等价验收：对自有 HTTPS 服务 POST examples/events/*.json，服务端返回 2xx 并可审计落库。
# 生产 topic 对齐：edge_core 默认 mqttTopic=face/events/v0（见 run/config/edge-core.yaml）；冒烟可传参覆盖。
set -euo pipefail

TOPIC="${1:-face/events/v0}"
BROKER="${2:-127.0.0.1}"

if ! command -v mosquitto_sub >/dev/null 2>&1; then
  echo "Install mosquitto-clients for pub/sub test."
  exit 1
fi

echo "Subscribing ${BROKER} topic ${TOPIC} (5s) ..."
timeout 5 mosquitto_sub -h "${BROKER}" -t "${TOPIC}" -C 1 &
sub_pid=$!
sleep 1
if command -v mosquitto_pub >/dev/null 2>&1; then
  SAMPLE="$(dirname "$0")/../examples/events/face-match-ok.json"
  mosquitto_pub -h "${BROKER}" -t "${TOPIC}" -f "${SAMPLE}"
fi
wait "${sub_pid}" || true
echo "D.1: if one message received with JSON from face-match-ok.json, loop closed."
