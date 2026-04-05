# RK3588 人脸识别管理平台 — 功能树与需求映射

> **用途**：在业务模块视角下组织需求，与 `[SRS-RK3588-platform.md](SRS-RK3588-platform.md)` 中 REQ-ID **双向追溯**。  
> **部署标注**：`Edge` 边侧设备 · `Center` 中心管理平台 · `Both` 两侧协同 · `Kit` 本仓库 `platform/` 仅交付脚本/契约/文档。  
> **实现矩阵**：可测 L3 与 Kit/边侧/中心交付状态见 [`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md)。  
> **模块进度走查**：M1～M6 汇总与远程门禁对照见 **§9**；REQ 逐项见 [`SRS-RK3588-platform.md`](SRS-RK3588-platform.md) **§9**。  
> **本仓「全模块」如何分期、如何开分支**：见 [`IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`](IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md)。  
> **差距收口 Backlog（P0-P2，与计划走查对齐）**：[`BACKLOG-RK3588-P0-P2.md`](BACKLOG-RK3588-P0-P2.md)。  
> **管理平台菜单级规格（并列工作区根 `docs/`，UI/中心后端实现依据）**：[../../../docs/MANAGEMENT-PLATFORM-FUNCTIONAL-SPEC.md](../../../docs/MANAGEMENT-PLATFORM-FUNCTIONAL-SPEC.md)。  
> **架构图与功能树图谱（Mermaid 全文）**：[../../../docs/ARCHITECTURE-FEATURE-ATLAS.md](../../../docs/ARCHITECTURE-FEATURE-ATLAS.md)。  
> **人脸检测 / 1:N / 1:1 / 属性**：[../../../docs/FACE-CAPABILITIES-SPEC.md](../../../docs/FACE-CAPABILITIES-SPEC.md)。

---

## 1. 与你的「五模块」规划对齐


| 你提出的一级模块      | 本文件中的能力域代号                                  | 评估说明                                                                 |
| ------------- | ------------------------------------------- | -------------------------------------------------------------------- |
| 1. 视频流管理模块    | **CA-Stream（M1）**                           | 保留；对应拉流、解码、多路、SLA、韧性。                                                |
| 2. 视频流抓拍引擎模块  | **CA-Capture（M2）**                          | 保留；与「流管理」分离正确。                                                       |
| 3. 人脸识别模块     | **CA-FaceAlgo（M3a）** + **CA-Identity（M3b）** | **建议拆分**：算法链（检/跟/质/特征）与底库检索（FeatureHub、1:N、阈值策略）职责不同；合并汇报时仍可统称「模块3」。 |
| 4. 人脸识别结果输出模块 | **CA-Output（M4）**                           | 保留；含事件 Schema、出站协议、幂等与离线等 v1.1 细化。                                   |
| 5. 管理平台系统设置   | **CA-Mgmt（M5）**                             | 保留并**扩展**：除参数外，占位**设备生命周期、策略下发、权限/多租户**（可 v1.1）。                     |
| （建议新增）运维与安全合规 | **CA-OpsSec（M6）**                           | **补强项**：监控告警、审计、密钥、留存与合规；团队极小时可与 M5 合并章节，但规划上单独可见。                   |


---

## 2. 功能树（能力域 → 功能组）

### M1 / CA-Stream — 视频与流管理（主：**Edge**）

- **多路输入与路由**：RTSP/文件/设备源；`DEVICE_RTSP_URL`、SLA 目标。  
- **解码与时基**：FPS、丢包、同步；B.1 冒烟与日志归档。  
- **连接韧性**：重连、退避；Runbook 与 `rtsp-resilience.md`。  
- **Kit 交付**：`rtsp_decode_smoke.sh`、`input-sources-sla.md`、`b1-rtsp-smoke-artifacts.md`、`archive_b1_remote_log.sh`。

### M2 / CA-Capture — 流分析与抓拍引擎（主：**Edge**）

- **缓冲与背压**：环形缓冲、丢帧策略。  
- **流级跟踪与选帧**：稳定 ID、抓拍时机。  
- **抓拍与元数据**：路径、布局、黄金集示例。  
- **Kit 交付**：设计文档 + `edge/README.md` 契约；**C++ 实现在另仓**（REQ-B-02～05）。

### M3a / CA-FaceAlgo — 人脸算法与质量（主：**Edge**）

- **人脸检测**：脸框、质量分、检测阈值与最小脸等参数；输出进入抓拍/识别链（`face.capture` 含 `bbox`、`quality`）。  
- **检测 / 跟踪（算法侧）**：与 InspireFace SDK 集成；连续视频直喂形态见 §9.2 产品边界。  
- **质量与活体（若 Scope 含）**：门禁后再识别。  
- **格式与性能专项**：NV12 vs BGR、Session 策略、RGA、基线一页纸。  
- **人脸属性（模型侧）**：年龄/性别/口罩等由 SDK 或辅模型输出，经 `face.capture.payload.attributes` 结构化上送（**可选字段**）。  
- **Kit 交付**：A.1/A.2、Sprint-2 文档与清单；**实机数字待填**。  
- **管理平台菜单细化**：见工作区 [`FACE-CAPABILITIES-SPEC.md`](../../../docs/FACE-CAPABILITIES-SPEC.md)（`MENU-M3a-DET-*`）。

### M3b / CA-Identity — 身份与识别服务（**Edge + Center**）

- **1:N 检索（识别）**：探头特征对底库 TopK；命中发 `face.match`（`faceId`、`score`、`searchThreshold`），未命中可发 `face.no_match`。  
- **1:1 核验**：与指定模板 `templateFaceId` 比对；结果发 **`face.verify`**（`passed`、`verifyThreshold`）。  
- **特征提取与版本**：与 pack/model 对齐；**pack 文件 vs 目录**见 §6。  
- **底库 / 检索**：FeatureHub、TopK、阈值。  
- **持久化与一致性**：重启前后 count/检索（C.1）。  
- **Kit 交付**：`C1-`*、`a2_featurehub_image_smoke.py`、管控 Mock 检索演示。  
- **管理平台菜单细化**：[`FACE-CAPABILITIES-SPEC.md`](../../../docs/FACE-CAPABILITIES-SPEC.md)（`MENU-M3b-1N-*` / `11-*` / `ATT-*`）。

### M4 / CA-Output — 事件与结果分发（主：**Edge** 产出 · **Center** 消费）

- **事件模型**：`event.schema.json`、样例、`validate_events.py` / `validate_pipeline_event.py`。  
- **出站通道**：MQTT 脚本示例、Webhook 校验与本地冒烟；**生产真链路 v1.1**。  
- **Kit 交付**：B.6、D.01～06 及相关脚本。

### M5 / CA-Mgmt — 管理平台与系统能力（主：**Center**）

- **系统参数与配置**：站点、路数、时钟等。  
- **设备与边缘**：注册、配置下发、健康（可 v1.1 细化为独立子组）。  
- **策略与阈值**：中心统一下发或边侧缓存（对齐弱网决策）。  
- **用户与权限（多用户时）**：角色、租户、审计入口。  
- **Kit 交付**：`decisions/00-deployment-shape.md`、`control-plane-stub.yaml`、Mock、`C2-C4` 文档与冒烟。

### M6 / CA-OpsSec — 运维与安全合规（**Both**）

- **可观测**：指标、日志规范、告警（平台聚合为 Center）。  
- **安全**：传输与凭据、最小权限。  
- **合规与留存**：影像/特征留存策略、许可（见根 README）。  
- **Kit 交付**：文档与 Stub；大盘/审计系统可不在本仓。

---

## 2.1 架构与功能树图谱（图形化摘要）

> **完整图集**（系统上下文、开发/板/中心容器、边侧 M1→M4 流水线、Center ingest 序列、`remote_plan_smoke`、菜单根映射）：并列工作区 [`../../../docs/ARCHITECTURE-FEATURE-ATLAS.md`](../../../docs/ARCHITECTURE-FEATURE-ATLAS.md)。

### 2.1.1 能力域数据依赖（边侧主链 + 中心消费）

```mermaid
flowchart LR
  subgraph edge [边侧能力域]
    M1[CA_Stream_M1]
    M2[CA_Capture_M2]
    M3a[CA_FaceAlgo_M3a]
    M3b[CA_Identity_M3b]
    M4e[CA_Output_M4_产事件]
  end
  subgraph center [中心能力域]
    M4c[CA_Output_M4_入库查询]
    M5[CA_Mgmt_M5]
    M6[CA_OpsSec_M6]
  end
  M1 --> M2 --> M3a
  M3a <--> M3b
  M3a --> M4e
  M3b --> M4e
  M4e -->|HTTPS_JSON| M4c
  M4c --> M5
  M4c --> M6
  M5 --- M6
```

### 2.1.2 管理平台菜单根 ↔ 能力域（只读速查）

| 菜单根 | 文档 |
|--------|------|
| 总览 / 运维看板 | [管理平台规格 §4 ROOT-1/8](../../../docs/MANAGEMENT-PLATFORM-FUNCTIONAL-SPEC.md) · M6/M4 |
| 视频与流 | ROOT-2 · M1 |
| 抓拍与算法 | ROOT-3 · M2、M3a |
| 身份与底库 | ROOT-4 · M3b |
| 事件中心 | ROOT-5 · M4 |
| 设备 / 策略 | ROOT-6/7 · M5 |

---

## 3. 能力域 → REQ-ID 映射表


| 能力域             | 主要 REQ-ID                                               |
| --------------- | ------------------------------------------------------- |
| CA-Stream M1    | REQ-P0-03、P0-06、REQ-B-01、REQ-D-02、REQ-NF-03             |
| CA-Capture M2   | REQ-B-02～05                                             |
| CA-FaceAlgo M3a | REQ-A-01～02、REQ-A-03～06                                 |
| CA-Identity M3b | REQ-A-02（链上一环）、REQ-C-01～04                              |
| CA-Output M4    | REQ-P0-02、REQ-B-06、REQ-B-07、REQ-D-01、D-03～06            |
| CA-Mgmt M5      | REQ-P0-01、REQ-P0-04、REQ-P0-05、REQ-C-02～04               |
| CA-OpsSec M6    | REQ-D-01～02、REQ-NF-01～04、（边侧上送与生产 MQTT/Webhook 真链路线下迭代） |


---

## 4. 微计划阶段（0/A/B/C/D）→ 能力域


| 阶段        | 主要覆盖的能力域                |
| --------- | ----------------------- |
| 0.x 契约与环境 | M1、M5、M6（部分）、M4（Schema） |
| A 段       | M3a（+ M3b 集成链演示）        |
| B 段       | M1、M2、M4                |
| C 段       | M3b、M5                  |
| D 段       | M4、M6                   |


---

## 5. `remote_plan_smoke.sh` 门禁与能力域（Kit 视角）


| 顺序      | 脚本/行为                | 能力域                             |
| ------- | -------------------- | ------------------------------- |
| rsync   | kit 同步               | CA-Mgmt / NF                    |
| A.1     | 库验证                  | CA-FaceAlgo                     |
| A.2     | Python 全链（见 §6 前置）   | CA-FaceAlgo + CA-Identity       |
| B.6     | `validate_events.py` | CA-Output                       |
| B.1     | RTSP 解码冒烟            | CA-Stream                       |
| C       | 管控 Mock 集成           | CA-Mgmt + CA-Identity（演示）       |
| 可选 D.3  | pack 文件存在 stub       | CA-FaceAlgo / CA-Identity（资源模型） |
| 可选 D 本机 | Webhook 冒烟           | CA-Output                       |
| 可选 P0-05 | `validate_pipeline_event_dir.py`（`DEVICE_EVENTS_VALIDATE_TARGET`） | CA-Output（minimal 100% 门禁报告行） |


详：`[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)`。

---

## 6. A.2 与 pack stub 的前置（避免歧义）


| 开关/变量                    | 含义                                                                                          |
| ------------------------ | ------------------------------------------------------------------------------------------- |
| `RUN_REMOTE_A2=1`        | 允许尝试跑 A.2。                                                                                  |
| 同时需要                     | `DEVICE_INSPIREFACE_PACK`、`DEVICE_A2_TEST_IMAGE` 均非空，否则远程打印 SKIP。                           |
| `RUN_REMOTE_A2=0`        | 快扫：**不跑** A.2（与是否配置了 pack/图无关）。                                                             |
| `RUN_REMOTE_PACK_STUB=1` | 在板上执行 `pack_version_guard_stub.sh`：`DEVICE_INSPIREFACE_PACK` 须为**实机上存在的文件路径**。              |
| **注意**                   | A.2 的 pack 常见为**目录**；stub 为**文件**。两者可在 `.env` 中分开展示，见 `[.env.example](../.env.example)` 注释。 |


---

## 7. 版本与后续细化（建议）


| 标记           | 含义                                           |
| ------------ | -------------------------------------------- |
| **v1.0 Kit** | 文档 + Schema + 远程/本地冒烟与 Mock；边侧 B.2–B.5 实现另仓。 |
| **v1.1**     | 设备上送 Webhook/MQTT 真链路、M5 设备大盘、M6 审计与策略闭环。    |


---

## 8. 功能组 L3 设计细化（与实现矩阵对齐）

以下与 [`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md) 各 M 段落一一对应；每条固定四元组：**输入/输出** · **接口** · **状态与错误** · **验收（REQ）**。用户故事与用例可从此展开，REQ 与 SRS 同步。

### M1 / CA-Stream

- **输入/输出**：RTSP URL（`DEVICE_RTSP_URL`）、解码日志与可选帧管道；SLA 表结构化目标见 `input-sources-sla.md`。
- **接口**：[`scripts/rtsp_decode_smoke.sh`](../scripts/rtsp_decode_smoke.sh)、[`scripts/archive_b1_remote_log.sh`](../scripts/archive_b1_remote_log.sh)；边侧多路调度/env 另仓声明。
- **状态与错误**：断流、ffmpeg 退出；与 [`docs/rtsp-resilience.md`](rtsp-resilience.md) 及事件中 `stream.error`（[`schemas/event.schema.json`](../schemas/event.schema.json)）对齐。
- **验收**：REQ-P0-06、B-01、D-02 等；矩阵 M1 四行 L3。

### M2 / CA-Capture

- **输入/输出**：解码帧序列 → 环形缓冲；出：稳定 `trackId`、抓拍路径与 sidecar；黄金集见 `examples/capture_golden/`。
- **接口**：HF 跟踪/选帧；契约汇总 [`edge/README.md`](../edge/README.md)；事件字段如 `snapshotPath`。
- **状态与错误**：背压丢帧、队列满；见 B2/B4/B5 专题文档。
- **验收**：REQ-B-02～05；**运行时 C++ 在另仓**（如 `face-engine-platform`）。

### M3a / CA-FaceAlgo

- **输入/输出**：NV12/BGR、Session、`HF*` 调用；出：特征/质量等算法侧结果。
- **接口**：[`scripts/verify_lib_inspireface.sh`](../scripts/verify_lib_inspireface.sh)、[`scripts/a2_featurehub_image_smoke.py`](../scripts/a2_featurehub_image_smoke.py)；Sprint-2 见 `sprint2-baseline-checklist.md` 等。
- **状态与错误**：库加载失败、pack 路径错误；A.2 与 D.3 pack 变量区分见 **§6**。
- **验收**：REQ-A-01～06；连续流 FPS **实测**待 Sprint-2 数字填入。

### M3b / CA-Identity

- **输入/输出**：特征向量、TopK 检索结果；持久化证据见 C.1 Runbook。
- **接口**：[`api/control-plane-stub.yaml`](../api/control-plane-stub.yaml)（Mock **0.1.0**）；生产另服务。
- **状态与错误**：Hub 重启前后 count/一致性；见 [`docs/C1-evidence-runbook.md`](C1-evidence-runbook.md)。
- **验收**：REQ-C-01～04；Mock 与生产差异见 [`docs/C2-C4-control-plane.md`](C2-C4-control-plane.md)。

### M4 / CA-Output

- **输入/输出**：业务事件 JSON；出站 MQTT/Webhook（配置项在边侧进程声明，Kit 内见 [`.env.example`](../.env.example) 与 D 段脚本）。
- **接口**：[`schemas/event.schema.json`](../schemas/event.schema.json)、[`scripts/validate_events.py`](../scripts/validate_events.py)、[`scripts/validate_pipeline_event.py`](../scripts/validate_pipeline_event.py)、[`scripts/webhook_sink_validate.py`](../scripts/webhook_sink_validate.py)、[`scripts/mqtt_subscribe_smoke.sh`](../scripts/mqtt_subscribe_smoke.sh)。
- **状态与错误**：校验失败退出码；重试/幂等（v1.1 `eventId` 等）见 **§7** 表 **v1.1**（勿与本文件 **§9** 走查表混淆）。
- **验收**：REQ-P0-02、B-06、B-07、D-01、D-03～06；**边侧 publish/POST 真链路** 未在 Kit 实现。

### M5 / CA-Mgmt

- **输入/输出**：部署决策、远程 kit 同步日志；管控 JSON（OpenAPI）。
- **接口**：[`decisions/00-deployment-shape.md`](../decisions/00-deployment-shape.md)、[`scripts/remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh)、Mock 脚本；无生产设备注册 API。
- **状态与错误**：SSH/rsync 失败分段日志；弱网策略见 C2-C4 文档。
- **验收**：REQ-P0-01、P0-04、P0-05、C-02～04。

### M6 / CA-OpsSec

- **输入/输出**：pack 哈希探针、法务可读许可说明；指标/审计为 v1.1。
- **接口**：[`docs/pack-version-guard.md`](pack-version-guard.md)、[`scripts/pack_version_guard_stub.sh`](../scripts/pack_version_guard_stub.sh)；根 [`README.md`](../../README.md) 许可引用。
- **状态与错误**：stub 退出码与负例要求见 guard 文档。
- **验收**：REQ-NF-01～04、D-03；大盘与审计系统不在本仓。

---

## 9. 功能模块实现进度走查（M1～M6）

> **图例**（与 [实现矩阵 — 填表规则](IMPLEMENTATION-MATRIX-RK3588.md) 一致）：**已实现** · **部分**（文档/冒烟/演示，无生产进程）· **未实现** · **N/A**。**Kit**＝`platform/`；**Edge/Center**＝目标运行时（多在本仓外）。  
> **REQ-ID 逐项路径核验**见 [SRS §9](SRS-RK3588-platform.md)；**L3 逐行**见 [实现矩阵](IMPLEMENTATION-MATRIX-RK3588.md) 各 `M*` 段。

### 9.1 能力域汇总（对照 §2 功能组 + §5 门禁）

| 能力域 | Kit（本仓） | Edge（目标） | Center | §3 主要 REQ | `remote_plan_smoke` 相关段 |
|--------|-------------|--------------|--------|-------------|----------------------------|
| **M1** CA-Stream | B.1、归档脚本 **已实现**；SLA、`input-sources-sla` **P0-04/05 已登记**；韧性 Runbook **部分** | workspace `face-engine-platform`：**多路** `stream_N_*` + 线程、`state.json`、ffmpeg（**P0-04** ≥30min stub 举证）；MPP/GStreamer **未**；QoS **未** | QoS 汇总局 **未** | P0-03、P0-06、B-01、D-02、NF-03 | **B.1**（可选，需 `DEVICE_RTSP_URL`） |
| **M2** CA-Capture | 背压/B4/抓拍布局/`edge/README`/golden **部分**；**P0-06** [对照文档](P0-06-TRACKID-GOLDEN-ALIGNMENT.md) | `face-engine-platform`：`RingBuffer`、`captureDir`+sidecar **部分**；HF 板端 golden/FPS **仍待** | N/A | B-02～05 | 无独立段；依赖 **B.6** 事件形态 |
| **M3a** CA-FaceAlgo | A.1、A.2 脚本 **已实现**；Sprint-2 / 基线 md **部分** | `face-engine-platform`：[EDGE-M3A-BASELINE](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) — **stub 连续流**已填；**HF** FPS/CPU **第二节待 pack** | N/A | A-01～06 | **A.1**（可选）；**A.2**（可选） |
| **M3b** CA-Identity | Mock+TopK+C 冒烟、pack stub **已实现**；C1 清单+Runbook **部分** | 生产 FeatureHub 运维 **未** | 生产管控/向量服务 **未** | A-02、C-01～04、D-03 | **C**（可选）；**D.3** pack stub（可选） |
| **M4** CA-Output | Schema/校验/冒烟 **已实现**；`eventId` 预留；MQTT/B6 **部分** | `edge_core`：HTTP/MQTT 出站 **部分**（**P0-08** 须补生产 `httpSinkUrl` 联调） | `face-platform-center`：`ingest` SQLite；**P0-08/09** 证据：[p0-08 日志](closeout-evidence/p0-08-center-http-smoke-20260408.log)、[p0-09 pytest](closeout-evidence/p0-09-pytest-idempotency-20260408.log)；大盘 **未** | P0-02、B-06、B-07、D-01、D-03～06 | **B.6**；`center_http_smoke.py` |
| **M5** CA-Mgmt | 部署决策、远程编排、stub+C 文档 **部分/已实现** | `edge-api` 配置体与 stub 字段对齐 **部分**（见 [C2-C4](C2-C4-control-plane.md)） | `face-platform-center`：`POST /v1/events/ingest`、`GET/PUT /v1/policies` SQLite **部分**（设备侧由 **`events.source_id`** 区分；**无** `/v1/devices*`）；OTA/大盘 **未**（**§7 v1.1**） | P0-01、P0-04、P0-05、C-02～04 | **rsync**；**C** |
| **M6** CA-OpsSec | pack guard 文档+stub、根 README 许可引用 **部分**；统一 metrics **未** | `edge_core` 启动可选 `packGuardScript` **部分** | `face-platform-center`：`GET /v1/metrics/summary`（含 **`eventsByType`**）· **`/v1/metrics/timeseries`** · **`/v1/ops/validation-summary`** · **`/v1/ops/logs/tail`**/**`stream`**（`FACE_CENTER_OPS_LOG_PATH`）**部分**；审计/大盘 **未**（管理平台 **§7.4 v1.0** 路径） | D-01～02、NF-01～04、D-03 | **D.3**（可选）；无独立 metrics 段 |

### 9.2 读表约定

- **§7 v1.1**（设备 MQTT/Webhook 真链路、M5 设备纳管、M6 审计闭环）是**产品里程碑**，勿与上表「Kit 已交付」混为一谈。  
- **Gap 收敛**（边侧 M2+M3a+M4 垂直切片）见 [实现矩阵 — 未实现项的实现策略](IMPLEMENTATION-MATRIX-RK3588.md)。  
- **M3a 边侧 HF 路径（产品边界）**：当前 `edge_core` 为「解码帧 → 可选抓拍文件 → **单帧** `HFExecuteFaceTrack`」；**不是**全链路连续视频直接进 SDK 的跟踪形态。对外材料需与 [face-engine-platform/edge-core/README.md](../../../face-engine-platform/edge-core/README.md) 一致；若需后者另立 P1/P2 backlog。

### 9.3 Backlog 执行与勾选清单

- **P0-04（M1 多路 ≥30min，`state.json` 分路 `frameCount`）证据链**：[input-sources-sla.md — P0-04 多路长跑证据登记](input-sources-sla.md#p0-04-多路长跑证据登记)；板上归档根与 B.1 并列约定见 [b1-rtsp-smoke-artifacts.md — P0-04](b1-rtsp-smoke-artifacts.md#p0-04-%E4%B8%8E-b1-%E5%B9%B6%E5%88%97%E7%9A%84%E6%9D%BF%E4%B8%8A%E5%BD%92%E6%A1%A3%E6%A0%B9)。
- **P0-05（M4 minimal 门禁 100%）**：[input-sources-sla.md — P0-05](input-sources-sla.md#p0-05-出站事件-minimal-门禁100)；规则真源 [VALIDATION-GATES.md](VALIDATION-GATES.md)。
- **P0-06（M2 `trackId` / golden）**：[P0-06-TRACKID-GOLDEN-ALIGNMENT.md](P0-06-TRACKID-GOLDEN-ALIGNMENT.md)；样例 [closeout-evidence/p0-06-stub-face-capture.json](closeout-evidence/p0-06-stub-face-capture.json)。
- **P0-07（M3a stub 连续流基线）**：[EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)（§1 stub / §2 HF 待填）。
- **P0-08（M4 center HTTP ingest）**：[P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md)、[`center_http_smoke.py`](../scripts/center_http_smoke.py)、[归档日志](closeout-evidence/p0-08-center-http-smoke-20260408.log)。
- **P0-09（M4 `eventId` 幂等）**：[pytest 归档](closeout-evidence/p0-09-pytest-idempotency-20260408.log)；Runbook [P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md)。
- **P0～P2 条目**： [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)。  
- **P0 子问题拆解（波次 A～D + 横向）**：[ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md)。  
- **三仓 P0 收口追踪**：[RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md)；**P0 后同步**：[POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md)。  
- **波次 / Sprint**： [WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md)。  
- **GitHub Project / 视图**： [GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)；**Backlog ID 与 Issue 编号**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。  
- **可复制 Markdown 勾选表**： [TODOS-RK3588-CHECKLIST.md](TODOS-RK3588-CHECKLIST.md)（便于 Issue/站会；关闭仍以 Backlog 验收为准）。
- **边侧代码链式质量走查（静态）**：[AUDIT-CODE-QUALITY-RK3588-CHAIN.md](AUDIT-CODE-QUALITY-RK3588-CHAIN.md)（与 §9 / 矩阵 / P0 口径对齐）。
- **功能树三角色走查（产品 / 架构 / 测试）**：[AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md](AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md)。
- **三仓代码核验（Agent / 源码交叉印证）**：[AUDIT-CODE-VERIFY-TRIREPO-20260403.md](AUDIT-CODE-VERIFY-TRIREPO-20260403.md)。

---

## 修订记录


| 日期         | 摘要                                         |
| ---------- | ------------------------------------------ |
| 2026-04-02 | 首版：五模块对齐、M3 拆 M3a/M3b、增补 M6、REQ/阶段/远程门禁映射。 |
| 2026-04-02 | 增补 §8：各能力域 L3 四元组（I/O、接口、状态与错误、验收）与实现矩阵对齐。 |
| 2026-04-02 | 增补 §9：M1～M6 Kit/Edge/Center 进度汇总与 `remote_plan_smoke` 对照。 |
| 2026-04-02 | 文首：链至《本仓实现策略》（全模块在本库的分支与轨道）。 |
| 2026-04-03 | §9.1：对齐 workspace `face-engine-platform` / `face-platform-center` 增量能力（M1/M2/M3a/M4/M5/M6）。 |
| 2026-04-03 | §9.2：补充 M3a 边侧「单帧 HF」产品边界（与 `edge_core` README 一致）。 |
| 2026-04-03 | §9.3：链至 `AUDIT-CODE-VERIFY-TRIREPO-20260403.md`（三仓代码核验）。 |
| 2026-04-04 | §9.1 M1：`face-engine-platform` 多路配置与运行时；Git meta 与 contracts 决策 `decisions/01-contracts-pin-and-workspace-git.md`。 |
| 2026-04-04 | §9.3：Backlog 与 `TODOS-RK3588-CHECKLIST.md` 入口。 |
| 2026-04-04 | §9.3：链至 `GITHUB-PROJECT-RK3588.md`、`GITHUB-ISSUE-INDEX-RK3588.md`。 |
| 2026-04-04 | §9.3：**P0-04** 多路 ≥30min 证据链 → [`input-sources-sla.md`](input-sources-sla.md#p0-04-多路长跑证据登记)、[`b1-rtsp-smoke-artifacts.md`](b1-rtsp-smoke-artifacts.md#p0-04-与-b1-并列的板上归档根)（仅补链，§9.1 表口径未改）。 |
| 2026-04-04 | §9.3：**P0-05** minimal 门禁全绿登记 → [`input-sources-sla.md`](input-sources-sla.md#p0-05-出站事件-minimal-门禁100)；`validate_pipeline_event_dir.py` 批跑改为进程内 `minimal_validate`（规则不变）。 |
| 2026-04-06 | §9.3：链至 `AUDIT-CODE-QUALITY-RK3588-CHAIN.md`（edge_core 链式代码审核）。 |
| 2026-04-07 | §9.3：链至 `AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md`（三角色功能树走查）。 |
| 2026-04-07 | §9.3：链至 `ISSUE-BREAKDOWN-RK3588-P0PLUS.md`（P0 子任务与 GitHub 映射）。 |
| 2026-04-08 | POST-P0：§9.1 刷新（P0-04～09 收口口径）；§9.3 增 P0-06～09 证据链。 |
| 2026-04-14 | **迭代 14 / P2-12**：§9.1 **M6** 与 [IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md) **M6** 当季对齐（Center metrics / 运维日志 API；管理平台 ROADMAP **§7.4 v1.0**）。 |
| 2026-04-04 | **It-16 / 1.0-A**：§9.1 **M5** Center 列剔除 `POST /v1/devices/register` 与 `/v1/devices*` 叙事，与 [MANAGEMENT-PLATFORM-AS-BUILT.md](../../../docs/MANAGEMENT-PLATFORM-AS-BUILT.md) §1.3 一致。 |
| 2026-04-03 | §5：`remote_plan_smoke` 增加可选 P0-05（`validate_pipeline_event_dir` + `VALIDATION_GATES`）。 |
| 2026-04-03 | 文首：链至工作区 [管理平台功能规格](../../../docs/MANAGEMENT-PLATFORM-FUNCTIONAL-SPEC.md)（菜单 ID / 子模块 / Center API）。 |
| 2026-04-03 | 增补 **§2.1**（能力域依赖图、菜单根速查表）；**文首**链至 [ARCHITECTURE-FEATURE-ATLAS](../../../docs/ARCHITECTURE-FEATURE-ATLAS.md)。 |
| 2026-04-03 | **§2 M3a/M3b**：细化检测、1:N、1:1、`attributes`；链至 [FACE-CAPABILITIES-SPEC](../../../docs/FACE-CAPABILITIES-SPEC.md)。 |


