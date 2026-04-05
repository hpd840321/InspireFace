# RK3588 人脸识别管理平台 — 功能树三角色走查报告

> **角色**：资深产品经理 · 资深 C++ 架构师 · 资深测试工程师（联合口径）。  
> **依据**：[`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md) §9、[`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md)、[`BACKLOG-RK3588-P0-P2.md`](BACKLOG-RK3588-P0-P2.md)、[`WORK-PLAN-RK3588-NEXT.md`](WORK-PLAN-RK3588-NEXT.md)。  
> **链式补充**：[`AUDIT-CODE-QUALITY-RK3588-CHAIN.md`](AUDIT-CODE-QUALITY-RK3588-CHAIN.md)（`edge_core` 静态走查）。  
> **边界**：工作区并列 **`face-platform-center/`** 时可对 ingest / 幂等等做源码互证；若目录缺失则 Center 列仍以矩阵/功能树 **文档表述**为准。

---

## 1. 综述：实现进度与状态

| 层级 | 进度概览 | 状态结论 |
|------|-----------|----------|
| **Kit（`InspireFace/platform`）** | Schema、双校验、远程编排、B.1/B.6、Mock 管控、Webhook/MQTT 演示脚本、文档体系 | **强**：工具与契约层适合作为 **v1.0 Kit** 收口基线。 |
| **Edge（`face-engine-platform/edge_core`）** | 多路线程、解码回落、环形缓冲、HTTP 重试、`state.json`、可选抓拍/HF | **部分**。**工程已改进**（见 §2.1）：进程级 `HFLaunch` + 每 worker 线程 `HFSession`；`FEP_WITH_INSPIREFACE` 下 `trackId` 由 HF `trackIds[0]` 解析；`forwardStreamErrorsToSink` 可让 `stream.error` 走 HTTP/MQTT。**仍待关单/硬化**：板端 P0-04～07 **证据**；`bbox` 占位；`GlobalInferThrottle` 全局互斥与 SLA 叙事；硬解 MPP、shell MQTT/HTTP；center 联调（P0-08/09）。 |
| **Center** | 矩阵描述：ingest SQLite、部分 API、幂等去重 **部分** | **`face-platform-center`** 骨架可测；与生产集群差异仍以部署与 P0 Runbook 为准。 |
| **端到端生产闭环** | Backlog **P0 九条**为硬门槛 | **未完成**：在未关 P0 前，不宜对外宣称「生产级平台已交付」。 |

**严重度图例**：🔴 阻碍 P0 或高风险 · 🟠 生产化/安全债 · 🟡 技术债或证据不足。

---

## 2. 边侧链式路径（走查锚点）

**读图**：下列 ASCII 以 **当前源码**为准；条件分支见 §2.1。

```text
配置 → openFrameSourceWithFallback(ffmpeg / MPP stub)
  → readRgb24 → GlobalInferThrottle → trackId（stub：合成 | HF：管线内置 0）
        → StreamPipeline → pop → [可选抓拍]
  → runCaptureEvent（stub：占位质量 | HF：单帧文件 → HFExecuteFaceTrack，进程级 Launch + thread_local Session）
  → buildFaceCaptureEventJson → emitOutputs(文件 / HTTP / MQTT)
```

- **stream.error**：解码失败/EOF 时写入 **`emitEventsPath` 单行**（若配置）；**默认不**经 HTTP/MQTT。配置 `forwardStreamErrorsToSink: true` 时经 `emitOutputs` 出站（详见 §2.1）。

### 2.1 源码增量（走查后续执行计划，相对 §2 初版）

以下以 **`face-engine-platform/edge-core` 当前源码**为准，**取代**上段中「stream.error 永不出站」的单一结论、以及 §3 内「每事件 HF Launch/Terminate」等过时表述：

| 项 | 行为 | 证据路径 |
|----|------|----------|
| HF 生命周期 | **进程级**一次 `HFLaunchInspireFace`；**每 worker 线程** `thread_local` `HFSession`（非每事件 Terminate） | `inspireface_runner.cpp` |
| `trackId`（`FEP_WITH_INSPIREFACE`） | 进管线前占位 `0`；出站 JSON 由 `HFExecuteFaceTrack` 的 `trackIds[0]` 解析 | `main.cpp`、`inspireface_runner.cpp` |
| `stream.error` 出站 | 默认仅 `emitEventsPath`；`forwardStreamErrorsToSink: true` 时额外 HTTP/MQTT（`emitOutputs(..., appendEmitFile=false)`） | `main.cpp`、`config.hpp` |

**仍为缺口**：`payload.bbox` 占位、单帧文件进 HF 与「连续视频跟踪」产品边界、`GlobalInferThrottle` 全局互斥、**center** 源码未在本次 workspace 审计——见 [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md) 与 [BBOX-PAYLOAD-P0.md](BBOX-PAYLOAD-P0.md)。

---

## 3. 按功能树逐项（M1～M6）

### M1 — CA-Stream（视频与流管理）

**功能要求（摘自 §2 / 矩阵 / Backlog）**  
多路输入与路由；解码与时基；连接韧性；SLA 可填实测；P0-04 长跑、P0-05 校验前提。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | 多路 + `state.json` 分路 **可演示**；**SLA 表实测格、≥30min 证据、中心 QoS 汇聚** 未闭环 → **不能宣称多路生产 SLA 已验收**。 |
| **架构** | ffmpeg 主路径 + MPP **stub**；重连退避存在；全局 `GlobalInferThrottle` **串行化多路**（节拍全局互斥）→ 多路公平性与 SLA 解释需谨慎。 |
| **测试** | B.1 Kit 脚本齐；**P0-04/05** 缺可复用归档 + 目录级 `validate_pipeline_event` 100% **报告**则门禁未绿。 |

**缺陷与风险**

| ID | 级 | 说明 |
|----|----|------|
| M1-D1 | 🟠 | 硬解未接实装（`decoder_factory` → stub），与 P1-01 一致。 |
| M1-D2 | 🟠 | `memoryBudgetMb` 占位，P1-02 内存上界未落实。 |
| M1-D3 | 🟡 | 中心 QoS、大盘 **未**（矩阵），与 P1-12 相关。 |

**修正建议**  
- **短**：板端按 `P0-MULTISTREAM-EVIDENCE.md` 锁证并写入 `input-sources-sla.md`。  
- **中**：硬解接入 `IFrameSource`；throttle 改为分路或令牌桶。  
- **协**：Schema 扩展 QoS 字段前走 P0-02 Kit PR。

---

### M2 — CA-Capture（流分析与抓拍）

**功能要求**  
环形缓冲与背压；稳定 trackId 与选帧；抓拍路径与 sidecar；与 golden/README **语义一致**（P0-06）。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | 抓拍目录 + `.meta.json` **部分**。**HF 构建**下出站 `trackId` 以 SDK 为准（见 §2.1）；**stub 构建**仍为合成 id，对外须标明 stub。**「连续视频级跟踪」** 与当前「单帧进 HF」边界见功能树 §9.2 / `edge-core` README。 |
| **架构** | `StreamPipeline` 策略清晰；HF 为 **单帧文件** `HFExecuteFaceTrack`，**Session 为 thread_local**（非每事件 Terminate）。与「全链路连续帧直喂 HF」仍不同，属产品范围问题。 |
| **测试** | `validate_pipeline_event` 可覆盖出站 JSON；**golden 逐字节/容差 CI（P1-04）** 缺；**P0-06-C** 实机+Issue 证据仍待团队关单。 |

**缺陷与风险**

| ID | 级 | 说明 |
|----|----|------|
| M2-D1 | 🟡 | stub 构建仍合成 `trackId`；HF 路径已对齐 **P0-06-B**，关单依赖 **P0-06-C** 证据与 README 话术一致。 |
| M2-D2 | 🟡 | `event_json` 中 **bbox 硬编码**，非检测结果，见 [BBOX-PAYLOAD-P0.md](BBOX-PAYLOAD-P0.md)。 |

**修正建议**  
- **短**：维持 stub/HF 双线说明；关 P0-06 前 **实路 golden + Issue 路径**。  
- **中**：若产品要连续视频跟踪，另立 P1/P2 项（与单帧路径分离）。  
- **测**：P1-04 引入 golden 对比 job。

---

### M3a — CA-FaceAlgo（人脸算法与质量）

**功能要求**  
SDK 集成、Session、NV12/基线；Sprint-2 数字；P0-07 连续流 **`EDGE-M3A-BASELINE` / sprint2 清单非 TBD**。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | Kit A.1/A.2 **齐**；板端连续流 **「能跑」与「数字可引用」** 仍是缺口。 |
| **架构** | **已实现**进程级 Launch + `thread_local` Session（§2.1）；长跑可信度转为 **实测数字与回归** 问题，而非「每帧 Terminate」。 |
| **测试** | ARM64 CI（P1-05）为增强项；**P0-07-C** 须填板端 `EDGE-M3A-BASELINE` 实测格。 |

**缺陷与风险**

| ID | 级 | 说明 |
|----|----|------|
| M3a-D1 | 🟡 | 生命周期代码路径已收敛；**关 P0-07** 仍依赖连续流短跑 + `validate_pipeline_event` + 基线表非空实测。 |
| M3a-D2 | 🟡 | 基线表长期无实测则 **§9「部分」无法升级为「已实现」**。 |

**修正建议**  
- 维持 Runbook 与降级事件说明；关单前强制短跑。  
- 实测 FPS/CPU/路数填入 `EDGE-M3A-BASELINE.md` + `sprint2-baseline-checklist.md`。

---

### M3b — CA-Identity（身份与识别）

**功能要求**  
特征、TopK、持久化 C.1；生产管控与向量 **非 Mock**（多为 P2）。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | **演示链** vs **生产底库** 边界在 C2-C4 已叙述；扩大承诺需 P2-08。 |
| **架构** | Kit Mock 完整；Edge 生产 Hub **未**（矩阵）。 |
| **测试** | C.1 Runbook **可执行但需环境**；证据链按清单归档。 |

**缺陷与风险**  
🟡 风险主要在 **范围蔓延**：未做生产 FeatureHub 前勿在对外材料中省略「Mock」字样。

**修正建议**  
维护 **Mock 与生产差异表**（已有 C2-C4 方向）；P2-08 单独立项。

---

### M4 — CA-Output（事件与分发）

**功能要求**  
符合 `event.schema.json`；出站 HTTP/MQTT；**P0-08 中心稳定路径**；**P0-09 eventId 幂等**。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | Kit 校验器 **强**；Edge HTTP 重试 **有**。**stream.error** 经 `forwardStreamErrorsToSink` 可进 HTTP/MQTT（默认仅落盘）；staging/生产是否开启由产品与 [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md) 约定。 |
| **架构** | 无 libcurl 时 **shell curl**；MQTT **`mosquitto_pub` + 临时文件** → 安全与可运维性弱于 P1-06 目标形态。 |
| **测试** | 单行 `validate_pipeline_event` 齐；**多文件 100% + 双发幂等** 属 P0-05/09。 |

**缺陷与风险**

| ID | 级 | 说明 |
|----|----|------|
| M4-D1 | 🟠 | `stream.error` 默认 **不** 走 HTTP/MQTT，中心若只看 ingest 会 **漏告警**。 |
| M4-D2 | 🟠 | Shell 出站面（P1-14 / 安全审计）。 |

**修正建议**  
- 运维按环境设置 `forwardStreamErrorsToSink`；与 `emitOutputs` 已统一实现路径。  
- 优先 **libcurl** MQTT 客户端路线（P1-06）替代 shell。

---

### M5 — CA-Mgmt（管理与配置）

**功能要求**  
部署形态 0.1；远程编排；设备/策略 API；弱网缓存（P1-08）、OTA/大盘（§7 v1.1）。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | **0.1 签字/封口**（P2-16）仍属管理缺口；边侧 **策略缓存** 未硬承诺完成。 |
| **架构** | `remote_plan_smoke`、`edge-api` 与 stub 对齐 **部分**（矩阵）。 |
| **测试** | 远程分段日志可人工验收；**集成测试**补强 P1-08。 |

**缺陷与风险**  
🟡 OTA/多租户为 **v1.1**，与当前 P0 并行会 **抽干关键路径人力**（产品治理）。

**修正建议**  
Sprint 优先级：**P0 → P1-08/09 → §7**；部署形态单独立会闭环 P2-16。

---

### M6 — CA-OpsSec（运维与安全合规）

**功能要求**  
可观测、pack guard、许可合规；审计/Prometheus（§7 v1.1）；P1-10 生产级 pack 哈希；P1-13 ingest 认证。

| 视角 | 进度与判断 |
|------|------------|
| **产品** | `state.json`、占位 metrics **部分**；**无审计/生产 Prometheus** 则合规叙事止于「规划」。 |
| **架构** | `packGuardScript` **system()**；stub 级 guard，**非**进程内哈希（P1-10）。 |
| **测试** | pack 负例需 Runbook；安全 **威胁模型 + 匿名写库禁止**（P1-13）待测。 |

**缺陷与风险**  
🟠 匿名 ingest / 无 mTLS 时 **不得上线公网**（测试视角：必拦）。

**修正建议**  
默认关闭外网 ingest 或强制 API Key；与 center 联调清单写入门禁。

---

## 4. 横切：Git / Schema / CI

| 条目 | 状态 | 备注 |
|------|------|------|
| P0-01 三仓指针 | 流程/证据待团队 | 见 `WORKSPACE-GIT.md`、发版 checklist |
| P0-02 Schema 流程 | Kit PR 模板已列方向 | 契约变更禁止边侧手抄 |
| P0-03 center CI | 本仓未审 center YAML | 须 **未配变量即 fail** |

---

## 5. Backlog 映射（摘要）

| ID | 模块 | 三角色共识结论 |
|----|------|----------------|
| P0-01～03 | 横切 | 治理未完成则 **阻断「可复现发版」叙事**。 |
| P0-04～05 | M1/M4 | **长跑 + 100% 校验** 为数据面门禁，缺一则 P0 不绿。 |
| P0-06 | M2 | **工程已对齐** HF/stub trackId 策略（§2.1）；**证据链（P0-06-C）** 与 golden 仍待关单。 |
| P0-07 | M3a | **生命周期代码已收敛**；**板端基线与短跑数字** 仍待关单。 |
| P0-08～09 | M4/契约 | 需 center **源码级**集成测试（建议挂载仓后复审）。 |
| P1-* | 各域 | 生产硬化与观测；**勿在 P0 未绿时整体铺 P1**。 |

---

## 6. 执行优先级（共识）

1. **🔴** 落实 **P0-04～05** 长跑与目录级校验报告（含 [VALIDATION-GATES.md](VALIDATION-GATES.md) 口径首行声明）。  
2. **🔴** 关 **P0-06-C / P0-07-C**：实机证据 + `EDGE-M3A-BASELINE` 实测（HF Session/trackId 工程项已落地，见 §2.1）。  
3. **🟠** **P0-08～09** center ingest/幂等（远程 PR）+ `forwardStreamErrorsToSink` 运维决议；shell 出站收敛（P1-06 / P1-14）。  
4. **🟡** Golden CI、SLA 填实、0.1/P2-16 管理封口。

---

## 7. 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-07 | 初版：功能树 M1～M6 三角色走查 + 链式锚点 + Backlog 映射。 |
| 2026-04-03 | §2.1：走查后续计划 — 同步 HF Session、`trackId`、`stream.error` 出站（`forwardStreamErrorsToSink`）的源码增量说明。 |
| 2026-04-03 | 走查梳理修正计划：§1 Edge 分层表述；§2 ASCII 与 stub/HF 分支；M2/M3a/M4 与 §2.1 对齐；§5/§6 更新关单重心。 |
