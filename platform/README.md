# RK3588 人脸平台微计划 — 交付物索引

本目录实现「闭环微计划」中的 **文档、Schema、示例、脚本与管控面存根**，不修改 InspireFace 核心 SDK。

**计划状态索引**：[docs/MICROPLAN-STATUS.md](docs/MICROPLAN-STATUS.md)（Sprint 与缺口一览）。**需求规格说明书**：[docs/SRS-RK3588-platform.md](docs/SRS-RK3588-platform.md)。**功能树**：[docs/FEATURE-TREE-RK3588-platform.md](docs/FEATURE-TREE-RK3588-platform.md)。**实现矩阵（L3×Kit/边侧/中心）**：[docs/IMPLEMENTATION-MATRIX-RK3588.md](docs/IMPLEMENTATION-MATRIX-RK3588.md)。**架构设计（Kit 与边侧/中心边界、组件与完善方案）**：[docs/ARCH-RK3588-platform.md](docs/ARCH-RK3588-platform.md)。**本仓全模块分期与分支建议**：[docs/IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md](docs/IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md)。

**边侧 / 中心工程（workspace 并列仓库，非本目录代码）**：与 [实现矩阵](docs/IMPLEMENTATION-MATRIX-RK3588.md)「边侧首切片」对齐时，在含本仓库的工作区根目录并列维护 `face-engine-platform`（`edge_core` + `edge-api`）与 `face-platform-center`；契约仍以本目录 `schemas/`、`api/` 为真源。M4 本机 POST 冒烟：Webhook 用 [scripts/event_publish_smoke.sh](scripts/event_publish_smoke.sh)（需先起 [webhook_sink_validate.py](scripts/webhook_sink_validate.py)）；center HTTP 用 [scripts/center_http_smoke.sh](scripts/center_http_smoke.sh)、幂等探测用 [scripts/center_eventid_idempotency_smoke.sh](scripts/center_eventid_idempotency_smoke.sh)（需先起 `face-platform-center`，见 [docs/runbooks/P0-HTTP-CENTER-SMOKE.md](docs/runbooks/P0-HTTP-CENTER-SMOKE.md)）。

## 实机连接环境变量

- 模板：[platform/.env.example](.env.example)（可提交）
- 本地填写：`platform/.env`（**已 gitignore**，含密码时勿分享仓库）
- 加载示例：`set -a && source platform/.env && set +a`，随后 `SSHPASS="${DEVICE_SSH_PASSWORD}" sshpass -e ssh -p "${DEVICE_SSH_PORT}" "${DEVICE_SSH_USER}@${DEVICE_SSH_HOST}" 'uname -a'`

**继续执行计划（同步实机 + 自动化验收）**

```bash
chmod +x platform/scripts/remote_plan_smoke.sh
set -a && source platform/.env && set +a
./platform/scripts/remote_plan_smoke.sh
```

作用：`rsync` 本仓库 `platform/` → 板上 `~/DEVICE_REMOTE_KIT_DIR/`，并远程执行 **A.1**、**A.2**（可选）、**B.6**、**B.1**（若配置 `DEVICE_RTSP_URL`）、**C.2–C.4**（默认 `RUN_REMOTE_CONTROL_PLANE_SMOKE=1` 时跑 [`scripts/control_plane_local_smoke.sh`](scripts/control_plane_local_smoke.sh)）；可选 **D.3** 板上 pack stub、可选 **本机 Webhook 冒烟**（见下述环境变量）。

- **`RUN_REMOTE_A2`**（默认 `1`）：设为 `0` 且未满足 A.2 前置条件时跳过 A.2（快扫流水线）。
- **`RUN_REMOTE_PACK_STUB`**（默认 `0`）：设为 `1` 时在板上跑 [`scripts/pack_version_guard_stub.sh`](scripts/pack_version_guard_stub.sh)；探针路径优先 **`DEVICE_INSPIREFACE_PACK_FILE`**（单文件），否则 **`DEVICE_INSPIREFACE_PACK`**（须为已存在文件）。A.2 仍仅用 `DEVICE_INSPIREFACE_PACK`（可为目录）。
- **`RUN_REMOTE_D_WEBHOOK_LOCAL`**（默认 `0`）：设为 `1` 时在**本机**于远程步骤成功后执行 [`scripts/d_webhook_local_smoke.sh`](scripts/d_webhook_local_smoke.sh)（校验 Webhook 入站与示例事件，不要求设备发起 POST）。
- **B.1 日志归档**：实机跑完 `rtsp_decode_smoke.sh` 后，本机执行 [`scripts/archive_b1_remote_log.sh`](scripts/archive_b1_remote_log.sh) 将 `/tmp/rtsp_decode_smoke.log` 拉到 [`artifacts/b1/`](artifacts/b1/)（见 [docs/b1-rtsp-smoke-artifacts.md](docs/b1-rtsp-smoke-artifacts.md)）。

**下一步优先级与缺口一览**（封口 / 实测 / 边侧工程）：见 [docs/MICROPLAN-STATUS.md](docs/MICROPLAN-STATUS.md)。

单测管控 Mock（本机或已 sync 的目录下）：

```bash
./platform/scripts/control_plane_local_smoke.sh
```

## 阶段 0

| 项 | 路径 |
|----|------|
| 0.1 部署形态 | [decisions/00-deployment-shape.md](decisions/00-deployment-shape.md) |
| 0.2 事件 Schema + 样例 | [schemas/event.schema.json](schemas/event.schema.json), [examples/events/](examples/events/) |
| 0.3 SLA 表 | [docs/input-sources-sla.md](docs/input-sources-sla.md) |

**校验事件 JSON**

```bash
python3 platform/scripts/validate_events.py
```

## 阶段 A（板端）

| 项 | 路径 |
|----|------|
| A.1 库加载 | [scripts/verify_lib_inspireface.sh](scripts/verify_lib_inspireface.sh) |
| A.2 搜索链路 | [docs/A2-search-face-smoke.md](docs/A2-search-face-smoke.md), [scripts/run_search_face_smoke.sh](scripts/run_search_face_smoke.sh) |
| A.3 NV12 | [docs/nv12-hf-stream-notes.md](docs/nv12-hf-stream-notes.md) |
| A.4 基线模板 / 快照 | [docs/baseline-rk3588-onepage-template.md](docs/baseline-rk3588-onepage-template.md), [docs/baseline-rk3588-onepage-filled.md](docs/baseline-rk3588-onepage-filled.md) |
| A.5 多线程 | [docs/session-multithreading.md](docs/session-multithreading.md) |
| A.6 RGA | [docs/rga-benchmark-template.md](docs/rga-benchmark-template.md) |

## 阶段 B

| 项 | 路径 |
|----|------|
| B.1 RTSP | [scripts/rtsp_decode_smoke.sh](scripts/rtsp_decode_smoke.sh) |
| B.2 背压 | [docs/ring-buffer-backpressure.md](docs/ring-buffer-backpressure.md) |
| B.3 黄金集 | [examples/capture_golden/golden_manifest.json](examples/capture_golden/golden_manifest.json) |
| B.4 流跟踪 | [docs/B4-stream-face-track.md](docs/B4-stream-face-track.md) |
| B.5 抓拍布局 | [docs/snapshot-metadata-layout.md](docs/snapshot-metadata-layout.md) |
| B.6 事件 | [docs/B6-event-pipeline.md](docs/B6-event-pipeline.md) |

**边侧 B.2–B.5 契约与验收**：[edge/README.md](edge/README.md)；单行事件校验：`python3 platform/scripts/validate_pipeline_event.py path/to/event.json`。

## Sprint-2 基线（A.3–A.6）

| 项 | 路径 |
|----|------|
| 检查清单 | [docs/sprint2-baseline-checklist.md](docs/sprint2-baseline-checklist.md) |

## 阶段 C / D

| 项 | 路径 |
|----|------|
| C.1 FeatureHub | [docs/C1-featurehub-persistence-checklist.md](docs/C1-featurehub-persistence-checklist.md), [docs/C1-evidence-runbook.md](docs/C1-evidence-runbook.md) |
| C.2–C.4 API | [api/control-plane-stub.yaml](api/control-plane-stub.yaml), [docs/C2-C4-control-plane.md](docs/C2-C4-control-plane.md) |
| Mock + 集成 | [scripts/mock_control_plane.py](scripts/mock_control_plane.py), [scripts/integration_search_topk.py](scripts/integration_search_topk.py), [scripts/control_plane_local_smoke.sh](scripts/control_plane_local_smoke.sh) |
| D.1 MQTT | [scripts/mqtt_subscribe_smoke.sh](scripts/mqtt_subscribe_smoke.sh) |
| D.2 RTSP | [docs/rtsp-resilience.md](docs/rtsp-resilience.md) |
| D.3 Pack | [docs/pack-version-guard.md](docs/pack-version-guard.md) |
| P0-08/09 center | [scripts/center_http_smoke.sh](scripts/center_http_smoke.sh), [scripts/center_eventid_idempotency_smoke.sh](scripts/center_eventid_idempotency_smoke.sh) |

## 一键本地校验（无需板子）

```bash
python3 platform/scripts/validate_events.py
python3 platform/scripts/validate_pipeline_event.py platform/examples/events/face-match-ok.json
./platform/scripts/d_webhook_local_smoke.sh
# 终端 1:
python3 platform/scripts/mock_control_plane.py --port 18080
# 终端 2:
python3 platform/scripts/integration_search_topk.py

# center（另起进程：workspace 根下 pip install -e face-platform-center && uvicorn）
# export INSPIREFACE_REPO=$PWD/InspireFace
# ./platform/scripts/center_http_smoke.sh
# ./platform/scripts/center_eventid_idempotency_smoke.sh
```
