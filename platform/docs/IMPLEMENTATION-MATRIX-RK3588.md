# RK3588 人脸平台 — 实现矩阵（Kit / 边侧 / 中心）

> **用途**：按能力域细化到可测 **L3**，标明 [`platform/`](../) **Kit** 已与未交付；**Edge/Center** 为目标运行时（本 InspireFace 主仓大多未包含）。  
> **配套**：[`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md)（**§9** M1～M6 模块进度）、[`BACKLOG-RK3588-P0-P2.md`](BACKLOG-RK3588-P0-P2.md)（差距收口执行列表）、[`GITHUB-ISSUE-INDEX-RK3588.md`](GITHUB-ISSUE-INDEX-RK3588.md)（Backlog ID 与 GitHub Issue）、[`TODOS-RK3588-CHECKLIST.md`](TODOS-RK3588-CHECKLIST.md)（勾选跟踪）、[`WORK-PLAN-RK3588-NEXT.md`](WORK-PLAN-RK3588-NEXT.md)、[`ARCH-RK3588-platform.md`](ARCH-RK3588-platform.md)、[`SRS-RK3588-platform.md`](SRS-RK3588-platform.md)（**§9** REQ 逐项 Kit 走查）；**边侧代码链式审核**：[AUDIT-CODE-QUALITY-RK3588-CHAIN.md](AUDIT-CODE-QUALITY-RK3588-CHAIN.md)；**P0 子任务拆解**：[ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md)；**三仓 P0 收口追踪**：[RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md)；**关 P0 文档同步**：[POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md)；**源码交叉核验（Agent）**：[AUDIT-CODE-VERIFY-TRIREPO-20260403.md](AUDIT-CODE-VERIFY-TRIREPO-20260403.md)。  
> **状态图例**：**已实现** · **部分**（仅文档/冒烟，无生产进程）· **未实现** · **N/A**

---

## 填表规则（与计划 §5 对齐）

| 标准 | 执行方式 |
|------|----------|
| **可追溯** | 下列每行含 **REQ** 或 **US**（与功能树/SRS 一致时可只写 REQ）。 |
| **无虚假完成** | Kit 列「已实现」须给出 `platform/` 内**具体路径**。 |
| **边界清晰** | Edge=边侧进程/另仓；Center=管控与消费端；Kit=本目录脚本与契约。 |
| **里程碑** | v1.0 Kit：表中 Kit 行为**部分+已实现**且无空白矛盾；边侧首切片：M2/M3a/M4 在 Edge 列由 **未实现→已实现** 并填仓库名。 |

---

## Kit 契约版本（生产对齐）

| 契约 | 版本 / 说明 | 路径 |
|------|-------------|------|
| 出站事件 JSON Schema | 随仓库迭代 | [`schemas/event.schema.json`](../schemas/event.schema.json) |
| 管控面 HTTP（Mock） | OpenAPI **3.0.3**，`info.version` **0.1.0** | [`api/control-plane-stub.yaml`](../api/control-plane-stub.yaml) |

生产管控/向量服务替换 Mock 时，以**另仓**服务的实际 OpenAPI 版本为准；Kit 侧在 [`docs/C2-C4-control-plane.md`](C2-C4-control-plane.md) 记差异。

---

## 未实现项的实现策略（计划 §4）

1. **边侧垂直切片（推荐首条产品路径）**：在 **另仓**（如 `.env.example` 中的 `DEVICE_FACE_ENGINE_ROOT`）实现「单路 RTSP → 解码 → HF 跟踪/特征 → 产生一条符合 Schema 的事件 → stdout/文件/可选 HTTP」；本仓用 [`scripts/validate_pipeline_event.py`](../scripts/validate_pipeline_event.py) 作 CI/门禁，避免污染 InspireFace SDK 主仓。
2. **M4 生产出站**：边侧用 MQTT 客户端 / libcurl 等实现 publish/POST；Kit 可选后续增加 `event_publish_smoke.sh`（向本机 [`scripts/webhook_sink_validate.py`](../scripts/webhook_sink_validate.py) POST）作契约演示。
3. **M3b / 中心**：[`mock_control_plane.py`](../scripts/mock_control_plane.py) 与 [`integration_search_topk.py`](../scripts/integration_search_topk.py) 仅为演示；真系统按 OpenAPI **另项目**实现，矩阵与 C2-C4 文档中标注 **Mock 限定**。

---

## 矩阵（L3 × Kit × Edge × Center）

### M1 / CA-Stream

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit（`platform/`） | Edge（目标） | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|---------------------|--------------|--------|-----------|----------|-----|
| RTSP 解码冒烟 | 入：`DEVICE_RTSP_URL`；出：解码日志；验收：B.1 跑通时长可配 | **已实现** [`scripts/rtsp_decode_smoke.sh`](../scripts/rtsp_decode_smoke.sh) | **部分**：`face-engine-platform` 多路 `stream_N_*`、分线程 ffmpeg、MPP stub 回落；硬解/多进程隔离 **未** | N/A | ffmpeg/网络 | SLA 多路填实测；归档日志 | P0-06、B-01 |
| 输入源与 SLA | 出：结构化指标目标；验收：表内可填实测 | **部分** [`docs/input-sources-sla.md`](input-sources-sla.md)（**P0-04** 路数/30min 已登记；CPU/NPU **TBD**） | **部分**：`edge_core` → `StreamPipeline`；QoS **待** | **未实现**：大盘汇总 | 无 | **P1**：硬解与 CPU/NPU 实测行 | P0-03 |
| B.1 日志归档 | 入：SSH；出：`artifacts/b1/` | **已实现** [`scripts/archive_b1_remote_log.sh`](../scripts/archive_b1_remote_log.sh) | N/A | N/A | `sshpass` | 与 SLA 附录挂钩 | P0-06 |
| RTSP 韧性 Runbook | 出：运维可读步骤 | **部分** [`docs/rtsp-resilience.md`](rtsp-resilience.md) | **部分**：`edge_core` ffmpeg 断线指数退避重连（`reconnectBaseMs`/`reconnectMaxMs`）；`stream.error` 事件按实现演进 | N/A | 产品设计 | 与 Runbook 对齐字段 | D-02 |

### M2 / CA-Capture

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| 环形缓冲与背压 | 出：设计约束 | **部分** [`docs/ring-buffer-backpressure.md`](ring-buffer-backpressure.md) | **部分**：`face-engine-platform` `StreamPipeline` 支持 `ringBufferPolicy`：`drop_oldest` / `drop_newest` | N/A | M1 解码线程模型 | golden 自动化对比待加强 | B-02 |
| 流级跟踪 | 出：trackId 约定 | **部分** [`docs/B4-stream-face-track.md`](B4-stream-face-track.md)、[`P0-06-TRACKID-GOLDEN-ALIGNMENT.md`](P0-06-TRACKID-GOLDEN-ALIGNMENT.md) | **部分**：HF `trackIds[0]` / stub 合成 id（[edge-core/README.md](../../../face-engine-platform/edge-core/README.md)） | N/A | HF pack | **P1**：板端 HF golden 与 FPS | B-04 |
| 抓拍与元数据 | 出：路径+sidecar | **部分** [`docs/snapshot-metadata-layout.md`](snapshot-metadata-layout.md)、[`examples/capture_golden/golden_manifest.json`](../examples/capture_golden/golden_manifest.json) | **部分**：`captureDir` + PPM + `.meta.json` sidecar；与 golden 逐字节对齐待 CI | N/A | M3a | `validate_pipeline_event.py` 门禁 | B-03、B-05 |
| 边侧对接契约 | 出：B.2–B.5 职责表 | **部分** [`edge/README.md`](../edge/README.md) | **部分**：`edge_core` + `edge-api` 配置与 README 同步（`face-engine-platform/docs/IPC.md`） | N/A | 无 | 见 edge README | B-02～05 |

### M3a / CA-FaceAlgo

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| 动态库加载验收 | 入：`DEVICE_INSPIREFACE_LIB`；出：ldd/加载结果 | **已实现** [`scripts/verify_lib_inspireface.sh`](../scripts/verify_lib_inspireface.sh) | **部分**：同脚本验板载库 | N/A | 无 | 纳入 CI | A-01 |
| Python FeatureHub 全链冒烟 | 入：pack+图；出：检索日志 | **已实现** [`scripts/a2_featurehub_image_smoke.py`](../scripts/a2_featurehub_image_smoke.py) | **部分**：仅 Python 演示链 | N/A | pack 路径 | 与 A.2 配置文档同步 | A-02 |
| NV12/Session/RGA/基线 | 出：结论与数字 | **部分** [`docs/sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md)、[`EDGE-M3A-BASELINE.md`](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)、[`SDK-CAPACITY-RK3588.md`](SDK-CAPACITY-RK3588.md) **§1～§4**（容量假设与 TBD 复核日） | **部分**：Session **已**；**stub** 连续流 **已**填 §1；**HF** §2 **待** pack 测定 | N/A | 实机 | **P1**：将 [`SDK-CAPACITY-RK3588.md`](SDK-CAPACITY-RK3588.md) **§2～§4** 实测行填齐并与 HF 基线互链 | A-03～06 |

### M3b / CA-Identity

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| 管控 Mock + TopK 演示 | 入：HTTP OpenAPI；出：JSON | **已实现** [`api/control-plane-stub.yaml`](../api/control-plane-stub.yaml)、[`scripts/mock_control_plane.py`](../scripts/mock_control_plane.py)、[`scripts/integration_search_topk.py`](../scripts/integration_search_topk.py)、[`scripts/control_plane_local_smoke.sh`](../scripts/control_plane_local_smoke.sh) | N/A | **未实现**：生产管控 + 向量服务 | 无 | `C2-C4` 记 Mock 限定 | C-02～04 |
| FeatureHub 持久化验收 | 出：Runbook 证据 | **部分** [`docs/C1-featurehub-persistence-checklist.md`](C1-featurehub-persistence-checklist.md)、[`docs/C1-evidence-runbook.md`](C1-evidence-runbook.md) | **未实现**：生产库运维 | **未实现**：备份/恢复自动化 | 环境 | 按 Runbook 拉证据 | C-01 |
| Pack 启动探测（文件） | 入：pack 文件路径；出：退出码 | **已实现** [`scripts/pack_version_guard_stub.sh`](../scripts/pack_version_guard_stub.sh)、[`remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh) 可选段 | **部分**：`edge_core` `packGuardScript` 启动执行一次（生产级哈希比对仍待） | N/A | `DEVICE_INSPIREFACE_PACK_FILE` | 与 A.2 目录型 pack 分变量 | D-03 |

### M4 / CA-Output

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| 事件 Schema 与样例 | 出：JSON Schema + 样例 | **已实现** [`schemas/event.schema.json`](../schemas/event.schema.json)、[`examples/events/`](../examples/events/) | **部分**：`edge_core` 构建 `face.capture` / `stream.error` JSON 并经 `emitOutputs` 落盘/HTTP/MQTT；`payload.bbox` 仍为占位（见 [AUDIT-CODE-VERIFY-TRIREPO-20260403.md](AUDIT-CODE-VERIFY-TRIREPO-20260403.md)） | **部分**：ingest 另仓；消费者完备度见 v1.1 | 无 | v1.1 `eventId` 草案；发布前跑 `validate_pipeline_event` | P0-02 |
| 批量与单行校验 | 入：JSON；出：退出码 | **已实现** [`scripts/validate_events.py`](../scripts/validate_events.py)、[`scripts/validate_pipeline_event.py`](../scripts/validate_pipeline_event.py) | 边侧发布前应调用同源规则 | Center 入库前可选 | 无 | B.6 远程已含批量 | B-06、B-07 |
| Webhook 入站校验 + 本机冒烟 | 入：HTTP POST；出：200/400 | **已实现** [`scripts/webhook_sink_validate.py`](../scripts/webhook_sink_validate.py)、[`scripts/d_webhook_local_smoke.sh`](../scripts/d_webhook_local_smoke.sh)、[`scripts/event_publish_smoke.sh`](../scripts/event_publish_smoke.sh)（curl 示例事件） | **部分**：`httpSinkUrl` 重试；`forwardStreamErrorsToSink` 可选 | **部分**：ingest SQLite；幂等见 [`closeout-evidence/p0-09-pytest-idempotency-20260408.log`](closeout-evidence/p0-09-pytest-idempotency-20260408.log) | 网络 | **P1**：生产 `httpSinkUrl` 联调；v1.1 MQTT 真链路 | D-04～06 |
| MQTT 订阅示例 | 入：broker；出：控制台 | **部分** [`scripts/mqtt_subscribe_smoke.sh`](../scripts/mqtt_subscribe_smoke.sh) | **部分**：`edge_core` `mqttBroker` 非空时 `mosquitto_pub`（载荷与 Schema 同源） | **部分**：示例仅订阅；ingest 仍为 HTTP 主路径 | broker | 生产 MQTT 客户端待定 | D-01 |
| 事件管线说明 | 出：文档 | **部分** [`docs/B6-event-pipeline.md`](B6-event-pipeline.md) | 与边侧实现对齐 | 与下游对齐 | 无 | 刷新架构图链 | B-06 |

### M5 / CA-Mgmt

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| 部署形态决策 | 出：签字追踪 | **部分** [`decisions/00-deployment-shape.md`](../decisions/00-deployment-shape.md) | N/A | N/A | 干系人 | 流程封口 | P0-01 |
| Kit 同步与远程编排 | 入：`.env`；出：各段日志 | **已实现** [`scripts/remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh)、[`../.env.example`](../.env.example) | N/A | N/A | SSH | 与矩阵双周 diff | P0-04、P0-05 |
| 管控面文档化 | 出：集成说明 | **部分** [`docs/C2-C4-control-plane.md`](C2-C4-control-plane.md)（workspace `face-platform-center` **ingest + 策略** SQLite；**无** devices 注册 API） | N/A | **部分**：`face-platform-center` `POST /v1/events/ingest`、`GET/PUT /v1/policies`（**`source_id`** 见 As-Built；**无** `/v1/devices*`） | OpenAPI 版本 | 记「Mock 与生产差异」 | C-02～04 |

### M6 / CA-OpsSec

| L3 功能点 | 输入/输出 · 接口 · 验收要点 | Kit | Edge | Center | 阻塞/依赖 | 下一动作 | REQ |
|-----------|------------------------------|-----|------|--------|-----------|----------|-----|
| Pack 版本 guard 文档 | 出：负例/正例要求 | **部分** [`docs/pack-version-guard.md`](pack-version-guard.md) | **未实现**：生产哈希比对 | N/A | 无 | 已链 stub | D-03 |
| 模型许可合规 | 出：法务可读 | **部分** 根目录 [`../../README.md`](../../README.md) 引用 | N/A | N/A | 商务 | 独立评审纪要 | NF-04 |
| 可观测与审计 | 出：— | **未实现**（Kit 无 metrics） | **部分**：`state.json`/日志；`packGuardScript` | **部分**：`GET /v1/metrics/summary`（含 **`eventsByType`**）· **`/v1/metrics/timeseries`** · **`/v1/ops/validation-summary`** · `ops/logs/tail`·`stream`（`FACE_CENTER_OPS_LOG_PATH`）；Prometheus/审计闭环仍 **待** | v1.1 | 与 [管理平台 FUNCTIONAL-SPEC](../../../docs/MANAGEMENT-PLATFORM-FUNCTIONAL-SPEC.md) **M-ROOT-1** / **§6.1** / ROADMAP **§7.4** 对齐 | NF-01 |

---

## 修订记录

| 日期 | 修订 |
|------|------|
| 2026-04-02 | 初版：M1～M6 L3 矩阵；Kit/Edge/Center 列与 §5 填表规则；Pack guard Kit 列链接 `docs/pack-version-guard.md`。 |
| 2026-04-02 | 增补：Kit 契约版本表；计划 §4 未实现项实现策略；修正文末误粘贴内容。 |
| 2026-04-02 | 文首配套：链至 SRS §9 REQ Kit 走查。 |
| 2026-04-02 | 文首配套：功能树 §9 M1～M6 模块进度；修正「真链路」章节引用为功能树 §7 v1.1。 |
| 2026-04-03 | M4 Webhook Kit 列：`event_publish_smoke.sh`；Edge 列注明 workspace `face-engine-platform` `httpSinkUrl` 演示 POST。 |
| 2026-04-03 | M1/M2/M3a/M4 MQTT/M5/M6：`face-engine-platform` 与 `face-platform-center` 并行工程进度同步至 Edge/Center 列；相对链至 `../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md`。 |
| 2026-04-03 | 走查后续执行计划：M2 `trackId`/HF README；M3a 基线目标列；M4 `forwardStreamErrorsToSink` 与 P0-HTTP Runbook。 |
| 2026-04-03 | M4「事件 Schema 与样例」：Edge 列与 `edge_core` `emitOutputs` 实际行为对齐为「部分」；链至 `AUDIT-CODE-VERIFY-TRIREPO-20260403.md`。 |
| 2026-04-04 | M1 Edge 多路、M4 center `eventId` 去重；workspace 根 `docs/WORKSPACE-GIT.md`、contracts 决策 01。 |
| 2026-04-06 | 文首配套：链至 `AUDIT-CODE-QUALITY-RK3588-CHAIN.md`（edge_core 静态走查）。 |
| 2026-04-03 | M4 Webhook Center 列：指向 workspace `face-platform-center` 幂等实现；关单口径仍以 Runbook 为准。 |
| 2026-04-08 | POST-P0：M1 SLA、M2 trackId、M3a 基线、M4 Webhook 行「下一动作」指向 **P1** / 生产联调；链 `closeout-evidence`。 |
| 2026-04-14 | **迭代 14 / P2-12**：**M6** Center 列与功能树 **§9.1 M6** 及管理平台 **§7.4 v1.0** 口径对齐（metrics / 运维日志）。 |
| 2026-04-04 | **It-16 / 1.0-A**：**M5**「管控面文档化」Kit/Center 列与 As-Built 对齐（剔除 `devices/register`；策略 `GET/PUT /v1/policies`）。 |
| 2026-04-05 | **It-19 / P1-11**：**M3a**「NV12/Session/RGA/基线」行链 [`SDK-CAPACITY-RK3588.md`](SDK-CAPACITY-RK3588.md) **§1～§4**；下一动作指向该文档 §2～§4 实测。 |

## §5 计划自检（本交付物）

- **可追溯**：每行末列 **REQ**（与功能树/SRS 一致）；无无 ID 的孤立 L3。
- **无虚假完成**：Kit「已实现」均指向 `platform/` 内脚本、Schema 或确定性路径；Edge/Center「未实现」未写成 Kit 已交付。
- **边界清晰**：Kit＝本目录契约与工具；边侧生产与中心服务在另仓或后续版本，与 ARCH §7～§8 一致。
- **里程碑**：当前 Kit 以「部分 + 已实现」为主，符合 v1.0 Kit 可验收收口；边侧首切片待 M2/M3a/M4 在 Edge 列标注 **已实现** 并补 **仓库名**（如 `face-engine-platform`）。