# RK3588 人脸平台 — 架构设计与实现评估（`platform/` Kit）

> **范围**：本仓库 [`platform/`](../) 目录——**契约、文档、Schema、Python/Bash 工具与远程编排**，不涵盖 InspireFace C++ SDK 核心与边侧生产进程源码。  
> **配套**：[`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md)（能力域 M1～M6）、[`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md)（L3×Kit/边侧/中心）、[`SRS-RK3588-platform.md`](SRS-RK3588-platform.md)（REQ）。  
> **图形化附录（工作区）**：[ARCHITECTURE-FEATURE-ATLAS.md](../../../docs/ARCHITECTURE-FEATURE-ATLAS.md)（上下文/容器/流水线/序列图）。

---

## 1. 架构定位

| 角色 | 说明 |
|------|------|
| **Platform Kit** | 可 `rsync` 到板上的「平台配套包」，用于验收、联调与运维 Runbook 落地。 |
| **目标生产系统** | **边侧**：流管理 + 抓拍引擎 + C++ 调 `HF*` + 事件出站；**中心**：管控、底库运维、消费事件。**二者大部分代码不在本目录**。 |

**结论**：当前工作区实现的是 **横切关注点（Cross-cutting）**：Schema、门禁脚本、决策与专题设计文档、管控 Mock、**非** 纵向「从 RTSP 到 MQTT」的单一二进制。

---

## 2. 逻辑分层（与功能树 M1～M6 对齐）

```mermaid
flowchart TB
  subgraph kit [Platform_Kit_in_repo]
    docs[docs_decisions_SLA]
    schema[event_schema_examples]
    scripts[scripts_smoke_validate]
    api[control_plane_stub_yaml]
    edgeDoc[edge_README_contract]
  end
  subgraph edgeTarget [Edge_Runtime_target_not_in_kit]
    M1[CA_Stream_decode]
    M2[CA_Capture_track_snap]
    M3a[CA_FaceAlgo_HF]
    M3b[CA_Identity_FeatureHub]
    M4out[CA_Output_emit]
  end
  subgraph centerTarget [Center_Runtime_target_partial_mock]
    M5[CA_Mgmt_API]
    M3bC[CA_Identity_sync]
    M4in[CA_Output_consume]
  end
  kit -->|"契约_Sample_Validate"| edgeTarget
  kit -->|"OpenAPI_Mock_CI"| centerTarget
  edgeTarget -->|events_JSON| centerTarget
```

- **实线数据流**：设计上由边侧进程完成；Kit 仅提供 **校验器与样例**（`validate_pipeline_event.py`）。  
- **虚线认知**：`remote_plan_smoke.sh` 在 **开发机 ↔ 板** 间编排 **Kit 内** 脚本，模拟部分验收路径，**不等于** 生产进程架构。

---

## 3. 物理与部署视图

```mermaid
flowchart LR
  subgraph dev [Dev_Host]
    git[InspireFace_repo]
    env[platform_env]
    rps[remote_plan_smoke_sh]
  end
  subgraph board [RK3588_Board]
    kit[inspireface_platform_kit]
    py[python3_scripts]
    lib[libInspireFace_so]
    ff[ffmpeg_B1_optional]
  end
  subgraph optional [Optional_Center]
    mock[mock_control_plane]
    real[prod_control_plane_later]
  end
  git -->|rsync_platform| kit
  rps -->|SSH| py
  py --> lib
  py -->|HTTP_LOCAL_18080| mock
```

| 构件 | 路径或入口 |
|------|------------|
| 同步闭环 | [`scripts/remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh) |
| 板上 kit 根 | `~/DEVICE_REMOTE_KIT_DIR/`（默认 `inspireface-platform-kit`） |
| 密钥与连接 | [`../.env.example`](../.env.example)（`platform/.env` 不入库） |

### 3.1 工作区三仓运行时（与图形附录一致）

并列仓库时的**推荐认知**：`face-engine-platform`（边侧）、`face-platform-center`（中心）、`InspireFace/platform`（Kit 契约与门禁）。部署上 **Kit 仍可单独 rsync 到板**；中心通常在 x86 或局域网服务。

```mermaid
flowchart TB
  subgraph kit [InspireFace_platform]
    SCH[event_schema]
    VAL[validate_pipeline_event_py]
    RPS2[remote_plan_smoke_sh]
  end
  subgraph edgeRepo [face-engine-platform]
    EC[edge_core]
    EA[edge-api_可选]
  end
  subgraph centerRepo [face-platform-center]
    APIc[FastAPI_ingest_devices_policies]
    DB[(SQLite)]
  end
  kit -->|rsync_可选仅Kit上板| boardKit[板上Kit目录]
  EC -->|POST_JSON| APIc
  APIc -.->|子进程_kit_validate| VAL
  APIc --> DB
  EA -.->|管控演示| EC
```

---

## 4. 组件清单（工作区真实文件 → 能力域）

| 能力域 | 组件类型 | 工作区路径 |
|--------|----------|------------|
| **M1 CA-Stream** | 冒烟脚本、SLA、韧性 | `scripts/rtsp_decode_smoke.sh`、`docs/input-sources-sla.md`、`docs/rtsp-resilience.md`、`docs/b1-rtsp-smoke-artifacts.md`、`scripts/archive_b1_remote_log.sh` |
| **M2 CA-Capture** | 设计 + 契约 | `docs/ring-buffer-backpressure.md`、`docs/B4-stream-face-track.md`、`docs/snapshot-metadata-layout.md`、`examples/capture_golden/golden_manifest.json`、`edge/README.md` |
| **M3a CA-FaceAlgo** | 验收脚本、专项文档 | `scripts/verify_lib_inspireface.sh`、`scripts/a2_featurehub_image_smoke.py`、Sprint-2 系列 `docs/*.md` |
| **M3b CA-Identity** | 持久化 Runbook、Mock 检索 | `docs/C1-*.md`、`api/control-plane-stub.yaml`、`scripts/mock_control_plane.py`、`scripts/integration_search_topk.py`、`scripts/control_plane_local_smoke.sh` |
| **M4 CA-Output** | Schema、校验、出站示例 | `schemas/event.schema.json`、`examples/events/*`、`scripts/validate_events.py`、`validate_pipeline_event.py`、`docs/B6-event-pipeline.md`、`webhook_sink_validate.py`、`d_webhook_local_smoke.sh`、`mqtt_subscribe_smoke.sh` |
| **M5 CA-Mgmt** | 决策、编排 | `decisions/00-deployment-shape.md`、`remote_plan_smoke.sh`、`docs/C2-C4-control-plane.md` |
| **M6 CA-OpsSec** | Runbook、stub | `docs/pack-version-guard.md`、`scripts/pack_version_guard_stub.sh`、根 `README.md` 许可引用 |

---

## 5. 关键运行时序列

### 5.1 远程一键冒烟（Kit 实际行为）

```mermaid
sequenceDiagram
  participant H as Dev_Host
  participant B as Board_SSH
  H->>B: rsync_platform
  H->>B: A1_verify_lib_optional
  H->>B: A2_featurehub_optional
  H->>B: B6_validate_events
  H->>B: B1_rtsp_optional
  H->>B: C_control_plane_mock_optional
  H->>B: D3_pack_stub_optional
  H->>H: D_webhook_local_optional
  H->>B: P0-05_validate_pipeline_event_dir_optional
```

与功能树 [`FEATURE-TREE` §5](FEATURE-TREE-RK3588-platform.md) 一致（含可选 **P0-05**）。

### 5.2 目标生产链（设计意图，Kit 不实现中间进程）

```mermaid
sequenceDiagram
  participant RTSP as RTSP_Source
  participant Cap as Edge_Capture_CPP
  participant HF as InspireFace_SDK
  participant Hub as FeatureHub
  participant Out as Event_Sink_MQTT_Webhook
  RTSP->>Cap: frames
  Cap->>HF: track_feature
  HF->>Hub: search_optional
  Cap->>Out: JSON_event_schema
```

实现责任在 **边侧工程**；Kit 提供 **Out** 的 Schema 与校验工具。

---

## 6. 接口与数据契约

| 接口 | 格式 | 位置 |
|------|------|------|
| **出站事件** | JSON，`event.schema.json` | [`schemas/event.schema.json`](../schemas/event.schema.json) |
| **管控检索（演示）** | HTTP，`control-plane-stub.yaml` | [`api/control-plane-stub.yaml`](../api/control-plane-stub.yaml) |
| **最小管线事件校验** | Python CLI | `validate_pipeline_event.py`（与批量规则同源 minimal 规则） |

---

## 7. 实现评估（对照功能树）

### 7.1 已对齐且可增强

| 项 | 现状 | 建议 |
|----|------|------|
| **M1** | B.1 + 文档齐全 | SLA 表填实数；可将 ffprobe 摘要模板化进 `b1-rtsp-smoke-artifacts.md` |
| **M3a** | A.1/A.2 有脚本 | Sprint-2 文档与基线数字收口（功能树 US-M3a-03） |
| **M3b** | Mock + C1 Runbook | 生产 FeatureHub API 不在 kit；保持 Runbook 为单一验收入口 |
| **M4** | Schema + 双校验器 | 考虑在 Schema 或附录中预留 **eventId**（**v1.1 幂等**；见功能树 **§7**） |
| **M5** | Stub + 决策 | `control-plane-stub` 与真系统 gap 在 `C2-C4` 文档声明版本 |

### 7.2 缺口（预期在另仓或 v1.1）

| 项 | 说明 |
|----|------|
| **M2 运行时** | 无 C++ 抓取/环形缓冲实现；`edge/README` 为契约边界 |
| **M4 真链路** | 边侧 POST/MQTT 发布器、`mqtt_subscribe` 仅为订阅端示例 |
| **M5 设备纳管** | 无注册/OTA；见功能树 **§7 v1.1** 与 [**§9**](FEATURE-TREE-RK3588-platform.md) 汇总 |
| **M6 可观测** | 无统一 metrics 导出；文档级 |

### 7.3 一致性风险（已缓解）

- **Pack 路径**：A.2 目录 vs D.3 文件 → **`DEVICE_INSPIREFACE_PACK_FILE`** 与 `remote_plan_smoke` 优先逻辑（功能树 §6、`pack-version-guard.md`）。  
- **~ 与 SSH**：远程 `validate_events` 已用 `~/kit/...` 形式；避免 `bash -c "cd ~/"` 未展开问题（历史踩坑）。

---

## 8. 完善方案（按优先级）

### P0（与本仓能力一致、低成本）

1. 保持 **README / MICROPLAN / FEATURE-TREE / 本文** 双向链接，单事实来源不发散。  
2. **SRS REQ** 与功能树 US 表周期对齐（发版前 diff）。  
3. `integration_search_topk.py` 与真管控字段若有漂移，在 `C2-C4` 文档记 **Mock 限定说明**。

### P1（增强 Kit 可测性）

1. 增加 **边侧事件样例生成器**（可选）：从 `examples/events` 组合压力批量，或从 golden 集生成 `face.capture` 占位路径（仅脚本级）。  
2. **Schema 版本**：在 `event.schema.json` 维护 `schemaVersion` 策略文档一页（破坏性变更流程）。

### P2（v1.1，跨仓）

1. 功能树 **§7 v1.1 / 后续 RFC**：事件幂等字段、离线队列、设备注册 API 草案可单独 `RFC-*.md`；不在此仓写实现（与功能树 **§9**「走查表」区分）。  
2. 边侧最小进程：**单路 RTSP → 单帧检测 → 一 条 `face.capture`**，作为 M2+M3a+M4 的**垂直切片**验证；代码优先 **边侧仓**，若需在本仓演示可复用 **`cpp/sample`**（见 [`IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`](IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md) §4）。

---

## 9. 附录：L3 实现矩阵

**逐项**「L3 功能点 × Kit（本仓路径）× Edge × Center × 阻塞/下一动作 × REQ」的权威表见 [`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md)。本文 **§7** 为叙事级已交付/缺口评估；矩阵为门禁与「无虚假完成」的路径锚点。**§4 未实现项策略**（垂直切片、M4 出站、中心替换 Mock）见矩阵内 **「未实现项的实现策略」** 与 [`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md) **§8**（设计四元组）、**§9**（M1～M6 模块进度汇总）。

---

## 10. 本仓「全模块」扩展交付与分支策略

若需「按功能树**尽可能**在当前仓库落地」：必须先区分 **Kit / 边侧演示切片 / 中心另仓**。具体 **能否在本仓实现哪些能力域、推荐 Git 分支命名、与 `cpp/sample` 的关系**，见专文 [`IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`](IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md)。**不宜**以单分支同时承载「中心生产服务」与「SDK 核心大改」。

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-02 | 首版：分层/deployment/组件表/序列图/评估与 P0～P2 完善方案。 |
| 2026-04-02 | 增补 §9：与实现矩阵/功能树 L3 章节的职责划分。 |
| 2026-04-02 | §7.1/7.2：修正「功能树 §9」引用为 §7 v1.1；M5 补充链至功能树 §9 汇总。 |
| 2026-04-02 | §8 P2、§10：链至《本仓实现策略》；边侧切片可选 `cpp/sample`。 |
| 2026-04-03 | 文首：链至工作区 [ARCHITECTURE-FEATURE-ATLAS](../../../docs/ARCHITECTURE-FEATURE-ATLAS.md)；**§3.1** 三仓运行时图；**§5.1** 序列图增补 P0-05。 |
