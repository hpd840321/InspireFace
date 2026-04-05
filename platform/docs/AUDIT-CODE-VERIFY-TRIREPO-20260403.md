# 三仓功能树 — Agent 模式代码核验（2026-04-03）

> **用途**：将 `FEATURE-TREE-RK3588-platform.md` §9、`IMPLEMENTATION-MATRIX-RK3588.md` 与 **本 workspace 已检出源码** 做一次交叉印证；**不替代** P0 Issue 关单证据。  
> **审核范围**：`InspireFace/platform/scripts`（抽样清单）、`face-engine-platform/edge-core/src`（主链路与 HF）、**`face-platform-center/face_center`**（ingest / SQLite / CI guard）。若本地未克隆或未并列布局，Center 列仍可退化为矩阵 / Runbook。  
> **配套**：[AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md](AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md)、[AUDIT-CODE-QUALITY-RK3588-CHAIN.md](AUDIT-CODE-QUALITY-RK3588-CHAIN.md)。

---

## 1. 综述

**已读文件 / 目录**

- `InspireFace/platform/scripts/`：`remote_plan_smoke.sh`、`validate_pipeline_event.py`、`validate_pipeline_event_dir.py`、`validate_events.py`、`rtsp_decode_smoke.sh` 等（见 §4）
- `face-engine-platform/edge-core/src/main.cpp`、`events/event_json.cpp`、`inspireface/inspireface_runner.cpp`、`config/config.hpp`、`runtime/infer_throttle.hpp`
- `face-engine-platform/edge-core/README.md`

**关键结论（按严重度）**

| 级 | 结论 |
|----|------|
| 🔴 | **P0 证据链**（多路长跑、目录级校验 100%、HTTP center、eventId 幂等）仍依赖 Runbook + Issue；本次核验**未运行**板上门禁。 |
| 🟠 | **`bbox`** 在 `event_json.cpp` 为**固定占位矩形**，与真实检测几何不一致 — 生产语义需在 Backlog / Schema 话术上标明。 |
| 🟠 | **`GlobalInferThrottle`** 为**进程级全局互斥 + sleep**，多路共享节拍 — 与「分路 SLA」叙事需一致，避免过度承诺。 |
| 🟢 | **HF 生命周期**与文档一致：进程级 `HFLaunchInspireFace`、`thread_local` `HFSession`、`trackIds[0]` 解析出站 `trackId`。 |
| 🟢 | **`stream.error`**：默认落盘 `emitEventsPath`；`forwardStreamErrorsToSink` 时用 `emitOutputs(..., appendEmitFile=false)` 走 HTTP/MQTT且不重复追加文件（与 README 一致）。 |

**矩阵勘误**：原 M4「事件 Schema 与样例」行 Edge 列写「未实现：运行时只 emitter」与 **`edge_core` 已构建并 `emitOutputs` 发布 JSON** 不符；已在本期修订 [IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md)。

---

## 2. 按功能树逐项（M1～M6）

### M1 — CA-Stream（视频与流管理）

**功能要求（摘自 §2 / 矩阵 / Backlog）**  
多路输入、解码、重连退避、SLA 可测；P0-04 多路 ≥30min 证据。

**当前实现与证据**

- **Edge**：`main.cpp` 每路 `streamWorker`；`openFrameSourceWithFallback` 失败与 `readRgb24Frame` EOF 生成 `stream.error` 并退避重连；`hub->streams[idx].reconnectCount` 等状态更新。
- **Kit**：`rtsp_decode_smoke.sh`、`archive_b1_remote_log.sh` 仍在 `platform/scripts/`。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M1-V1 | 🟠 | 全局 `throttle->acquire()` 卡在多路之间 | `main.cpp` 调用 `GlobalInferThrottle::acquire()`；`infer_throttle.hpp` 单 mutex |

**建议修正方案**

- **短**：P0-04 按 Runbook 归档日志与 `state.json` 路径写回 `input-sources-sla.md`。  
- **中**：评估 per-stream 或令牌桶节流，避免全局串行放大尾延迟。

---

### M2 — CA-Capture（流分析与抓拍）

**功能要求**  
环形缓冲、背压、稳定 trackId、抓拍路径与 sidecar；P0-06 与 golden 对齐。

**当前实现与证据**

- **Edge**：`StreamPipeline` 按配置 `ringBufferPolicy`；`captureDir` + `captureIntervalFrames` 时 `writeCaptureRgb24`；HF 模式下进站 `trackId` 占位 0，出站由 HF 解析（`main.cpp` + `inspireface_runner.cpp`）。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M2-V1 | 🟡 | 连续视频直喂 HF **非**当前路径 | 单帧文件 `HFExecuteFaceTrack` — README / 功能树 §9.2 |
| M2-V2 | 🟠 | `bbox` 非检测结果 | `event_json.cpp` 注释 + 常量 bbox |

**建议修正方案**

- **短**：对外文档统一「单帧 HF」边界；关 P0-06 用实机事件 + `validate_pipeline_event.py`。  
- **中**：接入检测几何或收紧 Schema / 文档对 bbox 的说明。

---

### M3a — CA-FaceAlgo（人脸算法与质量）

**功能要求**  
SDK 集成、Session、基线数字；P0-07 `EDGE-M3A-BASELINE` 实测。

**当前实现与证据**

- **Edge**：`ensurePackLaunched` + `HFLaunchInspireFace`；`thread_local` `HFCreateInspireFaceSessionOptional` / `HFReleaseInspireFaceSession` 于线程退出；`HFExecuteFaceTrack` → `trackIds[0]`。
- **Kit**：`verify_lib_inspireface.sh`、`a2_featurehub_image_smoke.py` 存在。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M3a-V1 | 🟡 | 关 P0-07 依赖**板上实测**填表 | 代码路径已具备；数字仍为流程问题 |

**建议修正方案**

- **短**：板端短跑 + 基线表关单（Issue #8）。

---

### M3b — CA-Identity（身份与识别服务）

**功能要求**  
FeatureHub、TopK、管控；生产在 Center / 另服务。

**当前实现与证据**

- **Kit**：OpenAPI stub、`mock_control_plane.py`、`integration_search_topk.py` 等仍存在。
- **Center**：以 `face-platform-center/face_center/main.py` 为准做静态互证；生产拓扑以部署环境为准。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M3b-V1 | 🟡 | 生产向量 / 管控完整度依赖演进 | 当前 center 为 ingest + 占位 API |

---

### M4 — CA-Output（事件与结果分发）

**功能要求**  
符合 Schema 的事件、HTTP/MQTT/文件出站、幂等与 v1.1 预留。

**当前实现与证据**

- **Edge**：`buildFaceCaptureEventJson` / `buildStreamErrorJson`；`emitOutputs` 写文件 + 可选 `httpPostJson(WithRetry)` + `mqttPublishJson`；可选 `eventId` 前缀生成（`main.cpp`）。
- **Kit**：`event.schema.json`、`validate_pipeline_event.py`、`validate_pipeline_event_dir.py`。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M4-V1 | 🟠 | 出站 JSON **bbox 占位** | `event_json.cpp` |
| M4-V2 | 🟡 | P0-08/09 **中心 ingest** 需另仓 Runbook | 文档 / #9 #10 |

**建议修正方案**

- **短**：边侧发布管线增加 CI 或板上钩子调用 `validate_pipeline_event`（与 P0-05 一致）。  
- **中**：center 挂载后复审 ingest 与 `eventId` 去重。

---

### M5 — CA-Mgmt（管理平台）

**功能要求**  
部署形态、远程 Kit、管控 API。

**当前实现与证据**

- **Kit**：`remote_plan_smoke.sh`、决策文档、stub YAML。
- **Edge/Center**：配置与 center API 以矩阵 / C2-C4 为准；center 未检出。

---

### M6 — CA-OpsSec（运维与安全合规）

**功能要求**  
可观测、审计、pack guard、合规说明。

**当前实现与证据**

- **Edge**：`state.json` 聚合、`packGuardScript`（矩阵已述）；本次未展开 `packGuardScript` 调用栈细读。
- **Kit**：`pack_version_guard_stub.sh` 等。

**缺陷与风险**

| ID | 级 | 现象 | 证据 |
|----|----|------|------|
| M6-V1 | 🟡 | 生产级哈希比对 / Prometheus **仍为 v1.1 / P1** | 功能树 §7 v1.1 |

---

## 3. 跨维度汇总（缺陷归档）

| 维度 | 结论 |
|------|------|
| **契约** | `face.capture` 含占位 `bbox`；`stream.error` 载荷为 code/detail — 与 Kit 校验脚本对齐需在发布前跑 `validate_pipeline_event`。 |
| **正确性** | stub 构建下 `trackId` 为合成；HF 下为 SDK trackIds。 |
| **性能与资源** | 全局 `GlobalInferThrottle`；pack 运行期切换拒绝（须重启）。 |
| **可靠性** | HTTP 重试参数可配；`stream.error` 默认不占 HTTP 带宽。 |
| **可测性** | Kit 已具备目录级校验脚本；缺的是**板上归档 + PASS 报告**关 P0。 |

---

## 4. 附录：`platform/scripts` 与矩阵「已实现」抽样对照

以下路径在本 workspace **存在**（与 `IMPLEMENTATION-MATRIX-RK3588.md` Kit 列引用一致）：

- `schemas/event.schema.json`
- `scripts/validate_events.py`、`validate_pipeline_event.py`、`validate_pipeline_event_dir.py`
- `scripts/rtsp_decode_smoke.sh`、`archive_b1_remote_log.sh`
- `scripts/verify_lib_inspireface.sh`、`remote_plan_smoke.sh`
- `scripts/webhook_sink_validate.py`、`event_publish_smoke.sh`、`mqtt_subscribe_smoke.sh`
- `scripts/pack_version_guard_stub.sh`

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：Agent 模式源码交叉核验 + M4 矩阵勘误联动。 |
| 2026-04-03 | 工作区并列 `face-platform-center` 后更新审核范围与 M3b 备注。 |
