# RK3588 功能代码实现质量 — 链式与多维度走查报告

> **生成方式**：依据 [`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md) §9、[`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md) 填表规则、[`BACKLOG-RK3588-P0-P2.md`](BACKLOG-RK3588-P0-P2.md) 验收口径，对 workspace 内**可读源码**做静态链式走查（未在本环境运行板端/集成测试）。  
> **范围**：主路径为 `face-engine-platform/edge-core`（多路 RTSP → 解码 → 环形缓冲 → 事件 JSON → HTTP/MQTT/文件）；Kit 侧抽样 `validate_pipeline_event.py` 与 `event.schema.json`；**中心**并列 `face-platform-center/` 时互证 ingest / `eventId` 去重。  
> **严重度**：🔴 阻碍 P0 验收或存在明显错误风险 · 🟠 中（性能/安全/可维护）· 🟡 低（技术债或与文档不一致）。  
> **增量核验**：§6 最新修订节；与 2026-04-06 初版相比，**T-3、R-1** 结论已按当前源码更新。

---

## 1. 审核口径（与计划对齐）

| 维度 | 判据来源 |
|------|----------|
| **契约** | `platform/schemas/event.schema.json`；`validate_pipeline_event.py` minimal 规则 |
| **无虚假完成** | 矩阵要求：Edge 「已实现」须有可复核行为；本报告对 **stub / 占位** 单独标注 |
| **P0 链** | 多路稳定、100% 校验、trackId 与 HF 对齐、连续流基线、HTTP+DB、幂等 |
| **质量属性** | 正确性、性能、并发与背压、容错、安全、可测性与观测 |

---

## 2. 边侧链路（逻辑顺序）

```text
YAML/ENV → loadConfigFromFile
  → [多路] 每路 thread: openFrameSourceWithFallback(decoderBackend → 常回落 ffmpeg)
      → readRgb24Frame(rgb) → GlobalInferThrottle::acquire（全局）
      → FrameMeta.trackId：FEP_WITH_INSPIREFACE 时为 0；否则合成 seq
      → StreamPipeline(ring buffer) → pop
      → [可选] writeCaptureRgb24 → runCaptureEvent(HF 或 stub) → buildFaceCaptureEventJson
      → emitOutputs(文件 / httpPostJson(+) / mqttPublishJson)
  → state.json 汇总（主线程周期写）
```

**stream.error**：解码打开失败或 `readRgb24Frame` 失败时，**先** `emitEventsPath` 追加 `buildStreamErrorJson`（若配置）；若 **`forwardStreamErrorsToSink: true`**，再经 `emitOutputs(..., appendEmitFile=false)` 走 HTTP/MQTT（**不**二次写文件）。默认 `forwardStreamErrorsToSink` 为 **false** 时，与旧版「仅文件」一致。证据：`face-engine-platform/edge-core/src/main.cpp` 139–171。

**ffmpeg**：仅当 URL 形如 `rtsp://` 时追加 `-rtsp_transport tcp`，避免非 RTSP 输入报错。证据：`ffmpeg_rtsp_source.cpp` `looksLikeRtspUrl` + `open()`。

---

## 3. 多维度发现汇总

### 3.1 契约与校验（Schema / validate_pipeline）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| C-1 | 🟡 | `validate_pipeline_event.py` 对 `stream.error` **未**校验 `payload` 结构与 Schema `allOf` 分支一致；现场若混用「全量 Schema 校验」与「pipeline minimal」可能得出不同结论。 | `scripts/validate_pipeline_event.py` 仅对 `face.match` / `face.capture` 做 payload 键检查 |
| C-2 | 🟡 | **`bbox`**：HF 成功且有几何时取自 `HFaceRect`（经 `bbox_xyxy` 传入 `buildFaceCaptureEventJson`）；**stub / 无脸 / HF 失败**仍回落默认矩形 `40,60,200,300`。 golden 与审计需区分两路径。 | `event_json.cpp` 16–25、46；`inspireface_runner.cpp` 108–115、121 |
| C-3 | 🟢 | `schemaVersion` / `eventType` / `sourceId` / `timestampMs` / `payload.snapshotPath` 等与 minimal 校验一致；stub 路径可过 `validate_pipeline_event.py`。 | `event_json.cpp` + `validate_pipeline_event.py` |

### 3.2 正确性 — trackId 与 HF（P0-06）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| T-1 | 🟠 | **`FEP_WITH_INSPIREFACE=1`**：主循环 `meta.trackId = 0`（`main.cpp` 180–181），由 `HFExecuteFaceTrack` 解析 `faces.trackIds[0]` 写入事件。**`#else` stub**：仍为 `(emitSeq + idx*100000) % 100000 + 1`（182–184），与 Backlog「非占位 seq」不符；对外须标明 **stub**。 | `main.cpp` 180–184；`inspireface_runner.cpp` 100–107 |
| T-2 | 🟠 | HF 使用 **`HF_DETECT_MODE_LIGHT_TRACK`** 与 **`trackIds[0]`**；仍系 **对当前 snapshot 文件** 单帧 `HFExecuteFaceTrack`，跨帧连贯性需实机证明。 | `inspireface_runner.cpp` 58–59、96–121 |
| T-3 | 🟢 **已缓解**（2026-04-08 复核） | **不再**每事件 `HFTerminateInspireFace`。当前为：进程级单次 `HFLaunchInspireFace`（`ensurePackLaunched`）；**`thread_local`** `HFCreateInspireFaceSessionOptional`，线程析构时 `HFReleaseInspireFaceSession`。与 [`edge-core/README.md`](../../../face-engine-platform/edge-core/README.md) P0-07-A 一致。 | `inspireface_runner.cpp` 17–67 |

### 3.3 性能与背压（P1-02 / P0-04）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| P-1 | 🟠 | `GlobalInferThrottle` 使用**单全局 mutex + sleep**，多路 worker **在 throttle 上串行化**；`maxTotalFps` 语义接近「全局互斥节拍」，而非每路公平份额。可能影响「多路独立 SLA」表述。 | `edge-core/src/runtime/infer_throttle.hpp` |
| P-2 | 🟡 | `memoryBudgetMb`：文档 + 启动日志 + **Linux 多路循环 VmRSS 软监控**（超预算限频 `stderr`，**非**硬丢弃），见 [`P1-02-MEMORY-BUDGET-PHASE-A.md`](../../../face-engine-platform/docs/P1-02-MEMORY-BUDGET-PHASE-A.md) §2。**Phase C**：硬上界/丢帧/cgroup **仍缺**，与 Backlog「O（内存）上界」全开尚有差距。 | `memory_budget_watch.*`；`main.cpp`；`config.cpp` |
| P-3 | 🟢 | `StreamPipeline` 环形缓冲 + `drop_oldest` / `drop_newest` 行为清晰，背压在缓冲层有基础实现。 | `stream_pipeline.cpp` |

### 3.4 可靠性与出站（P0-08 / M4）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| R-1 | 🟡 | **默认** `forwardStreamErrorsToSink=false` 时，`stream.error` **仅**写 `emitEventsPath`；**设为 true** 时可经 HTTP/MQTT 出站。中心若依赖 HTTP 感知断流，须在配置与 Runbook 中**显式打开**。 | `main.cpp` 139–147、164–171；`config.hpp` `forwardStreamErrorsToSink` |
| R-2 | 🟢 | HTTP 失败重试：指数退避至 30s 上限，逻辑可读。 | `http_sink.cpp` `httpPostJsonWithRetry` |
| R-3 | 🟡 | `emitOutputs` 中 HTTP 与 MQTT **独立执行**；HTTP 失败不阻止 MQTT。利于冗余，但若双写需业务层幂等（与 P0-09 相关）。 | `main.cpp` 56–77 |
| R-4 | 🟡 | 无 curl 时通过 **`std::system` + curl CLI** 拼 shell；JSON 与 URL 做单引号转义，**复杂字符与注入面**仍弱于 libcurl 路径（`FEP_WITH_HTTP_CURL` 更稳妥）。 | `http_sink.cpp` 57–78 |

### 3.5 安全（P1-14 / 运维）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| S-1 | 🟠 | MQTT 通过临时文件 + `mosquitto_pub`；与 HTTP 类似依赖 shell，**日志/配置中的 broker、topic 需审计**（与 RTSP 凭据文档一致）。 | `mqtt_sink.cpp` |
| S-2 | 🟡 | `packGuardScript` 直接 `std::system`；配置若为不可信源存在命令注入面（通常视为**可信配置文件**边界）。 | `main.cpp` 259–262 |

### 3.6 解码与硬解（P0-07 / P1-01）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| D-1 | 🟠 | `mpp` / `gstreamer` 等后端当前映射到 **`createMppStubFrameSource()`**；真实硬解未接 `IFrameSource` 生产实现，与矩阵「stub + ffmpeg 回落」一致。 | `decoder_factory.cpp` 14–18 |
| D-2 | 🟢 | `openFrameSourceWithFallback`：非 ffmpeg 后端失败时尝试 **ffmpeg**，利于现场跑通。 | `decoder_factory.cpp` 22–37 |

### 3.7 可测性与工程卫生

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| E-1 | 🟠 | `face-engine-platform` 下 **未检出** 与 `edge-core` 同树的自动化单测目录（glob `*test*`）；回归依赖手工与远程 Kit 脚本，与 P1-04「golden CI」差距大。 | 仓库检索 |

### 3.8 中心 — ingest / 幂等（P0-08 / P0-09）

| ID | 严重度 | 说明 | 证据 |
|----|--------|------|------|
| CE-1 | 🟢 | `POST /v1/events/ingest` 前 **`validate_with_kit`**（子进程 `validate_pipeline_event.py`）；无 Kit 且未设 skip 时 500。 | `face_center/main.py` 46–70、93 |
| CE-2 | 🟢 | 存在字符串 **`eventId`** 时 **`INSERT OR IGNORE`**，重复请求返回 `duplicate`；与 P0-09 口径一致。 | `main.py` 111–124 |
| CE-3 | 🟢 | **`test_ingest_idempotent_event_id`** 双发 + `eventsTotal` 断言。 | `tests/test_ingest.py` 37–56 |

---

## 4. Backlog 映射（代码 ↔ 条目）

| Backlog | 与本报告相关的结论 |
|---------|---------------------|
| **P0-04 / P0-05** | 多路与全局 throttle 仍影响多路 SLA 表述；**HF 会话生命周期**已与 README 对齐，长跑稳定性采信度高于初版审计。 |
| **P0-06** | **stub 路径**：合成 `trackId`；**HF 路径**：`trackIds[0]` + 可选真实 `bbox`。须实机证明与 golden/sidecar 一致并在材料中区分 stub。 |
| **P0-07** | **Launch/Session**：进程级 + `thread_local` 已落地；**硬解 stub**、**基线表非 TBD`** 仍为缺口。 |
| **P0-08** | HTTP 路径存在；`stream.error` 出站依赖 **`forwardStreamErrorsToSink`** 与 Runbook。 |
| **P0-09** | Center **`INSERT OR IGNORE`** 与 pytest 覆盖；跨仓与边侧双发仍需集成冒烟闭环。 |
| **P1-01** | MPP/GStreamer 为 stub；**范围裁剪 / 必保 ffmpeg 路径** 见 [`P1-01-DECODE-BACKEND-SCOPE.md`](../../../face-engine-platform/docs/P1-01-DECODE-BACKEND-SCOPE.md)（真·硬解 PoC 仍为 Backlog 开放项）。 |
| **P1-02** | **Phase A**：文档/`memoryBudgetMb` 日志/背压基线已收口（见 `P1-02-MEMORY-BUDGET-PHASE-A.md`）。**Phase B**：内存上界强制仍待。 |
| **P1-06** | `mosquitto_pub` shell 路径，非进程内 MQTT。 |
| **P1-14** | shell 出站与 `system()` 扩大攻击面；需与凭据/脱敏 Runbook 一起审计。 |

---

## 5. 结论与建议优先级

1. **🟠 优先（P0-06 / 证据链）**  
   - **stub 与 HF** 双路径：文档、事件理由字段或运维说明中**禁止**将 stub `trackId` 冒充生产跟踪。  
   - 实机 golden：**抓拍路径、`trackId`、bbox** 与 [`examples/capture_golden`](../../examples/capture_golden) 对拍。  

2. **🟠 次优先（产品与运维一致）**  
   - **`forwardStreamErrorsToSink`**：P0-08 Runbook 写明中心是否依赖 HTTP 收 `stream.error`。  
   - 默认构建优先 **`FEP_WITH_HTTP_CURL`**，减少 shell HTTP。  
   - `GlobalInferThrottle` 可改为每流令牌桶或分层锁，避免多路无谓串行（P1）。  

3. **🟡 持续**  
   - stub 路径 **bbox** 占位与规格/SRS 对齐用语。  
   - 引入最小单元测试（JSON 构建、ring buffer、错误路径）。  

### 5.1 下一阶段工单（PR / Issue 拆分建议）

| 顺序 | Backlog / 主题 | 建议改动范围 | 依赖 |
|------|------------------|--------------|------|
| 1 | **P0-05** 关单 | 校验报告 + §9.3；必要时修 `event_json` / 配置 | P0-04 |
| 2 | **P0-06** | `main.cpp` stub 路径说明或 track 策略；golden 对拍文档/样例 | P0-05 |
| 3 | **P0-07** | 板端基线数字填入 `EDGE-M3A-BASELINE.md` / sprint2 清单；硬解仍属 P1-01 | pack + WITH_INSPIREFACE |
| 4 | **P0-08** | Runbook + 配置示例（含 `forwardStreamErrorsToSink`）；必要时 center 联调 | P0-05 |
| 5 | **P0-09** | 跨仓双发冒烟或沿用 `test_ingest` + 边侧集成 | P0-08 |
| 并行 | **M0** P0-01～03 | 三仓 CI、Schema 流程 | — |

---

## 6. 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-06 | 初版：edge_core 链式走查 + 契约/性能/安全/可测性维度；中心仓未检。 |
| 2026-04-08 | **增量核验**：刷新 §2（trackId 条件、`stream.error` 可配置出站、ffmpeg RTSP）；**T-3 已缓解**；**T-1/C-2/R-1** 按当前 `main.cpp` / `inspireface_runner.cpp` / `event_json.cpp` 更新；**§3.8 中心** ingest/幂等；**§4～§5** 映射与优先级调整；新增 **§5.1** 工单表。 |
| 2026-04-12 | **迭代 6 / 6.1-A**：§3.3 **P-2** 加注 Phase A/B；§3.7 **E-1** 降为 🟡 部分缓解（edge-ci 校验链）；§4 **P1-02** 映射更新。 |
| 2026-04-14 | **迭代 8 / P1-01**：§4 **P1-01** 映射链出 `P1-01-DECODE-BACKEND-SCOPE.md`（裁剪声明；硬解验收仍开放）。 |
