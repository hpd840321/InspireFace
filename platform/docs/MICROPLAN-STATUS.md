# RK3588 人脸平台微计划 — 仓库内状态（修订版）

> 与沟通版微计划意图一致；**以本文件 + [`README.md`](../README.md) 为单一事实来源**。需求追溯见 [`SRS-RK3588-platform.md`](SRS-RK3588-platform.md)（**含 REQ 逐项 Kit 走查 §9**）；功能树见 [`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md)（**§9** M1～M6 模块进度走查）；**L3 实现矩阵（Kit/边侧/中心）**见 [`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md)；**架构与 Kit/边侧/中心边界**见 [`ARCH-RK3588-platform.md`](ARCH-RK3588-platform.md)。**按功能树在本仓分期实现、Git 分支命名**见 [`IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`](IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md)。Cursor 侧 `.plan.md` 仅作会话参考。**执行 Backlog（P0-P2）**：[BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)；**波次与后续节奏**：[WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md)；**按周排期与 Milestone**：[SCHEDULE-RK3588.md](SCHEDULE-RK3588.md)；**勾选表**：[TODOS-RK3588-CHECKLIST.md](TODOS-RK3588-CHECKLIST.md)；**GitHub**：[GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)、[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。

## 缺口矩阵（按交付责任）

| 计划项 | 仓库已交付（脚本/文档/Schema） | 依赖签字或实机实测 | 依赖边侧工程（非本 InspireFace 主仓） |
|--------|--------------------------------|---------------------|----------------------------------------|
| 0.1 部署形态 | [`decisions/00-deployment-shape.md`](../decisions/00-deployment-shape.md) 技术已定稿 | 干系人签字 / 执行跟踪封口 | — |
| 0.3 SLA | [`input-sources-sla.md`](input-sources-sla.md) 表结构 | 填入分辨率/FPS/路数/延迟等实测与目标 | — |
| Sprint-2（A.3–A.6、A.4） | [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md) 及关联模板 md | 按清单打勾、数字写入 [`baseline-rk3588-onepage-filled.md`](baseline-rk3588-onepage-filled.md) | — |
| B.1 RTSP | `rtsp_decode_smoke.sh`、[`b1-rtsp-smoke-artifacts.md`](b1-rtsp-smoke-artifacts.md) | 配置 `DEVICE_RTSP_URL`、归档日志 | — |
| B.2–B.5 | [`edge/README.md`](../edge/README.md)、`validate_pipeline_event.py` | — | 边侧：`face-engine-platform` 多路线程、`stream_N_*` 配置、`decoderBackend`（ffmpeg+MPP stub 回落）、全局限流占位、`state.json` 每路指标；CI 须配置 `INSPIREFACE_CO_REPO`；contracts 见 `decisions/01-contracts-pin-and-workspace-git.md` |
| C.1 持久化 | [`C1-featurehub-persistence-checklist.md`](C1-featurehub-persistence-checklist.md)、[`C1-evidence-runbook.md`](C1-evidence-runbook.md) | 按 Runbook 采集重启前后 count/检索证据 | — |
| D 运维出站 | `webhook_sink_validate.py`、`pack_version_guard_stub.sh`、`d_webhook_local_smoke.sh`、可选远程 stub | MQTT/Webhook 与运维 Runbook 对齐、网络拓扑 | 边侧进程实际上送 `DEVICE_WEBHOOK_URL` 等（后续迭代） |

## 远程一键顺序（当前实现）

[`scripts/remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh)：

1. `rsync` `platform/` → 板 `~/DEVICE_REMOTE_KIT_DIR/`
2. **A.1**（若 `DEVICE_INSPIREFACE_LIB` 非空）
3. **A.2**（若 `RUN_REMOTE_A2=1` 且 pack+图配齐）
4. **B.6** `validate_events.py`
5. **B.1**（若 `DEVICE_RTSP_URL` 非空）
6. **C**（若 `RUN_REMOTE_CONTROL_PLANE_SMOKE=1`）
7. **D.3 可选**：若 `RUN_REMOTE_PACK_STUB=1` 且 `DEVICE_INSPIREFACE_PACK_FILE` 或 `DEVICE_INSPIREFACE_PACK`（探针路径，**须为实机上存在的文件**）非空，在板上跑 `pack_version_guard_stub.sh`；A.2 目录型 pack 请用 `DEVICE_INSPIREFACE_PACK_FILE` 单独指定 stub 用文件（见 [`.env.example`](../.env.example)、功能树 §6）
8. **D 本机可选**：若 `RUN_REMOTE_D_WEBHOOK_LOCAL=1`，在本机跑 `d_webhook_local_smoke.sh`（校验 Webhook 校验器 + 示例事件，不要求板子发起 POST）
9. **P0-05 可选**：若 `RUN_REMOTE_P0_05_VALIDATE=1` 且 `DEVICE_EVENTS_VALIDATE_TARGET` 非空，在板上对 `.jsonl` 或含 `*.json` 的目录跑 [`validate_pipeline_event_dir.py`](../scripts/validate_pipeline_event_dir.py)（stdout 末行含 `VALIDATION_GATES:`，见 [VALIDATION-GATES.md](VALIDATION-GATES.md)）

环境变量模板：[`.env.example`](../.env.example)。

```mermaid
flowchart LR
  subgraph existing [ExistingRemote]
    rsync[rsync]
    A1[A.1]
    A2[A.2_opt]
    B6[B.6]
    B1[B.1_opt]
    C[C_Mock_opt]
  end
  subgraph newOpt [NewOptional]
    Pack[D3_pack_stub]
    Webhook[D_webhook_local]
    P05[P0-05_event_dir]
  end
  rsync --> A1 --> A2 --> B6 --> B1 --> C
  C --> Pack
  C --> Webhook
  C -.-> P05
```

## 建议执行顺序（与沟通版 Sprint 对齐）

1. **Sprint-1 封口**：0.1 流程签字；0.3 填齐；`DEVICE_RTSP_URL` 跑 B.1 并 [`archive_b1_remote_log.sh`](../scripts/archive_b1_remote_log.sh) 归档。
2. **Sprint-2**：按 [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md) 完成 A.4 连续流与 A.3/A.5/可选 A.6，同步基线一页纸。
3. **Sprint-3**：边侧实现或对接 B.2–B.5，事件严格符合 [`schemas/event.schema.json`](../schemas/event.schema.json)；C.1 按 Runbook 留证；D 与运维 Runbook 对齐（含 MQTT 或 Webhook 真链路）。

## 已完成（可自动化 / 已进仓库）

- 0.2 Schema / 样例 / `validate_events.py`
- A.1 / A.2（Python）/ B.6 / C Mock HTTP / `remote_plan_smoke.sh`
- `RUN_REMOTE_A2`、条件 B.1、`archive_b1_remote_log.sh`
- 边侧 **B.2–B.5 契约**：[`edge/README.md`](../edge/README.md) + `validate_pipeline_event.py`
- C.1 Runbook：[`C1-evidence-runbook.md`](C1-evidence-runbook.md)
- D：`webhook_sink_validate.py`、`pack_version_guard_stub.sh`、`d_webhook_local_smoke.sh`、远程可选 stub / 本机 Webhook 冒烟（见上节）

## 明确不在本仓承诺的范围

- 0.1 仅流程封口、0.3 与 Sprint-2 **数字本身**（需板端采集）
- 设备主动 POST 到局域网 Webhook（需 `DEVICE_WEBHOOK_URL` 可达性与边侧代码）
- 生产级 MQTT 订阅端与边侧发布的打通

## Sprint 文档映射

| Sprint | 主文档 |
|--------|--------|
| 1 | [`b1-rtsp-smoke-artifacts.md`](b1-rtsp-smoke-artifacts.md)、`decisions/00-deployment-shape.md` |
| 2 | [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md) |
| 3 | [`edge/README.md`](../edge/README.md)、[`C1-evidence-runbook.md`](C1-evidence-runbook.md)、D 脚本 |
