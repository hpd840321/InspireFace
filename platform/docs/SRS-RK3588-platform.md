# RK3588 人脸平台微计划 — 需求规格说明书（SRS）

## 1. 文档说明


| 项目     | 内容                                                                                                             |
| ------ | -------------------------------------------------------------------------------------------------------------- |
| 目的     | 规定 InspireFace **主仓库 `platform/`** 交付的契约、自动化门禁、文档与脚本范围；边侧工程以引用与接口为主。                                           |
| 读者     | 产品、嵌入式、算法、运维、集成方。                                                                                              |
| 单一事实来源 | `[README.md](../README.md)`、`[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)`、`[FEATURE-TREE-RK3588-platform.md](FEATURE-TREE-RK3588-platform.md)`（功能树）、`[IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md)`（L3×Kit/边侧/中心）、`[ARCH-RK3588-platform.md](ARCH-RK3588-platform.md)`（架构与实现评估）；本 SRS 为需求层追溯；Cursor `.plan.md` 仅会话参考。 |
| 追溯     | 每条需求后附 **实现/证据路径**（相对本文件默认指向 `platform/` 下路径）。**能力域（M1～M6）**见功能树 §3；**在本仓分期实现功能树全模块与分支策略**见 [`IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`](IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md)。                                                                 |

### 1.1 A.2 前置（补充）

远程跑 A.2 需同时满足：`RUN_REMOTE_A2=1` 且 `DEVICE_INSPIREFACE_PACK` 与 `DEVICE_A2_TEST_IMAGE` 均非空（否则 SKIP）。`RUN_REMOTE_PACK_STUB` 探针优先 **`DEVICE_INSPIREFACE_PACK_FILE`**，否则 **`DEVICE_INSPIREFACE_PACK`**，均须为实机上**已存在文件**；A.2 的 pack 可为目录。见功能树 §6 与 [`.env.example`](../.env.example)。


## 2. 范围

### 2.1 范围内（本仓库 `platform/`）

- 事件 Schema、样例与校验脚本。
- 实机一键编排：库验证、可选 Python 全链、事件校验、可选 RTSP 解码冒烟、可选管控 Mock、可选 D.3 pack 探测、可选本机 Webhook 冒烟。
- 部署形态决策记录、SLA 表模板、各专题设计/基线/Runbook 文档。
- 边侧 B.2–B.5 **接口与验收约定**（非 C++ 实现主体）。

### 2.2 范围外（不在本仓承诺）

- 0.1 **商务/流程签字**；0.3、Sprint-2 **表中实测数字**（依赖现场采集）。
- **生产级**边侧流引擎（环形缓冲、跟踪、抓拍布局等）的 C++ 实现或另仓代码。
- 设备主动 POST 至指定 Webhook、生产 MQTT 与边侧发布的**端到端真链路**（需网络与边侧代码，见后续迭代）。
- InspireFace **核心 SDK** 行为变更（本计划不修改 SDK）。

## 3. 术语与引用

- **板/实机**：RK3588 等已 SSH 可达的设备。
- **kit**：`rsync` 到板上的 `platform/` 副本，目录名由 `DEVICE_REMOTE_KIT_DIR` 决定。
- **minimal 事件校验**：与 `validate_events.py` / `validate_pipeline_event.py` 一致的必填字段与 `eventType` 规则。
- **pack（stub）**：`pack_version_guard_stub.sh` 要求路径为**实机上存在的文件**；A.2 常用「目录型」资源时需与 stub 路径策略区分。

## 4. 约束与假设

- 部分板端系统**无 GNU `timeout`**；远程长任务不宜依赖 `timeout`。
- `platform/.env` **不入库**，含密钥时禁止提交。
- 开源模型许可：**学术用途约定**与商用限制以项目法务与仓库根目录 `[README.md](../../README.md)` 许可说明为准。

---

## 5. 功能需求

### 5.1 阶段 0 — 契约与环境


| ID        | 需求陈述                         | 验收准则                                                | 状态               | 追溯                                                                                                                                                                                                           |
| --------- | ---------------------------- | --------------------------------------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| REQ-P0-01 | 固定边侧部署与控制面决策文档，并完成流程封口       | 决策表冻结；签字/执行跟踪按 `00-deployment-shape` 完成             | 技术已定稿；封口待线下      | `[../decisions/00-deployment-shape.md](../decisions/00-deployment-shape.md)`                                                                                                                                 |
| REQ-P0-02 | 提供统一事件 JSON Schema 与样例       | Schema 可解析；样例通过 `validate_events.py`                | 已满足              | `[../schemas/event.schema.json](../schemas/event.schema.json)`、`[../examples/events/](../examples/events/)`、`[../scripts/validate_events.py](../scripts/validate_events.py)`                                 |
| REQ-P0-03 | 提供多源输入与 SLA 表结构，并填入业务与实测目标   | 表内目标/实测/Owner 齐备并与 B.1/基线附录可追溯                      | 模板已有；数字待填        | `[input-sources-sla.md](input-sources-sla.md)`                                                                                                                                                               |
| REQ-P0-04 | 支持将 kit 同步至实机并一键跑约定子集        | `remote_plan_smoke.sh` 成功；跳过项有明确日志                  | 已满足              | `[../scripts/remote_plan_smoke.sh](../scripts/remote_plan_smoke.sh)`、`[../.env.example](../.env.example)`                                                                                                    |
| REQ-P0-05 | 支持快扫时跳过 A.2                  | `RUN_REMOTE_A2=0` 时不跑或跳过 A.2                        | 已满足              | 同上                                                                                                                                                                                                           |
| REQ-P0-06 | 配置 RTSP 时执行 B.1 解码冒烟；日志可拉回归档 | B.1 成功；可选 `archive_b1_remote_log.sh` 与 artifacts 说明 | 脚本具备；RTSP/归档依赖配置 | `[../scripts/rtsp_decode_smoke.sh](../scripts/rtsp_decode_smoke.sh)`、`[b1-rtsp-smoke-artifacts.md](b1-rtsp-smoke-artifacts.md)`、`[../scripts/archive_b1_remote_log.sh](../scripts/archive_b1_remote_log.sh)` |


### 5.2 阶段 A — SDK 与集成链 / 性能专项


| ID          | 需求陈述                                 | 验收准则                  | 状态                   | 追溯                                                                                                                                                                                                                                                                                                                                                                                            |
| ----------- | ------------------------------------ | --------------------- | -------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| REQ-A-01    | 实机验证 InspireFace 动态库可加载              | A.1 脚本远程成功            | 已满足                  | `[../scripts/verify_lib_inspireface.sh](../scripts/verify_lib_inspireface.sh)`                                                                                                                                                                                                                                                                                                                |
| REQ-A-02    | Python FeatureHub 图像全链冒烟（与实机 pack+图） | A.2 远程成功              | 已满足（依赖配置）            | `[../scripts/a2_featurehub_image_smoke.py](../scripts/a2_featurehub_image_smoke.py)`                                                                                                                                                                                                                                                                                                          |
| REQ-A-03～06 | NV12/基线/Session/RGA 等**性能与格式专项**     | 清单完成，结论写入对应 md 与基线一页纸 | 文档/模板为主；实测待 Sprint-2 | `[sprint2-baseline-checklist.md](sprint2-baseline-checklist.md)`、`[nv12-hf-stream-notes.md](nv12-hf-stream-notes.md)`、`[session-multithreading.md](session-multithreading.md)`、`[rga-benchmark-template.md](rga-benchmark-template.md)`、`[baseline-rk3588-onepage-template.md](baseline-rk3588-onepage-template.md)`、`[baseline-rk3588-onepage-filled.md](baseline-rk3588-onepage-filled.md)` |


说明：沟通版约定 **A.1–A.2** 为集成链达标；**A.3–A.6** 不阻塞边侧启动，但 Sprint-2 需收口。

### 5.3 阶段 B — 流、抓拍与事件


| ID          | 需求陈述                       | 验收准则                       | 状态              | 追溯                                                                                                                                                                                                                                                                                                                           |
| ----------- | -------------------------- | -------------------------- | --------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| REQ-B-01    | 条件执行 RTSP 解码冒烟             | 见 REQ-P0-06                | 同左              | 同左                                                                                                                                                                                                                                                                                                                           |
| REQ-B-02～05 | 边侧背压、黄金集、跟踪、抓拍元数据等         | 设计文档 + 示例；**实现**在边侧工程      | 本仓设计+契约；实现缺口在另仓 | `[ring-buffer-backpressure.md](ring-buffer-backpressure.md)`、`[../examples/capture_golden/golden_manifest.json](../examples/capture_golden/golden_manifest.json)`、`[B4-stream-face-track.md](B4-stream-face-track.md)`、`[snapshot-metadata-layout.md](snapshot-metadata-layout.md)`、`[../edge/README.md](../edge/README.md)` |
| REQ-B-06    | 事件管线示例与批量校验进远程流程           | 板上 `validate_events.py` 成功 | 已满足             | `[B6-event-pipeline.md](B6-event-pipeline.md)`、`[../scripts/validate_events.py](../scripts/validate_events.py)`                                                                                                                                                                                                              |
| REQ-B-07    | 单行管线事件可通过与本仓一致的 minimal 规则 | CLI 退出 0                   | 已满足             | `[../scripts/validate_pipeline_event.py](../scripts/validate_pipeline_event.py)`                                                                                                                                                                                                                                             |


### 5.4 阶段 C — 管控与 FeatureHub


| ID          | 需求陈述                        | 验收准则                                              | 状态               | 追溯                                                                                                                                                                                                                                                                                                                                                                 |
| ----------- | --------------------------- | ------------------------------------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| REQ-C-01    | FeatureHub 持久化有可执行验收路径与证据模板 | Runbook 步骤完成并留证                                   | 清单+Runbook；证据待现场 | `[C1-featurehub-persistence-checklist.md](C1-featurehub-persistence-checklist.md)`、`[C1-evidence-runbook.md](C1-evidence-runbook.md)`                                                                                                                                                                                                                              |
| REQ-C-02～04 | 管控面契约与 Mock、本地/远程集成冒烟       | OpenAPI + mock + `integration_search_topk`；远程可选 C | 演示级已满足           | `[../api/control-plane-stub.yaml](../api/control-plane-stub.yaml)`、`[C2-C4-control-plane.md](C2-C4-control-plane.md)`、`[../scripts/mock_control_plane.py](../scripts/mock_control_plane.py)`、`[../scripts/integration_search_topk.py](../scripts/integration_search_topk.py)`、`[../scripts/control_plane_local_smoke.sh](../scripts/control_plane_local_smoke.sh)` |


### 5.5 阶段 D — 运维与出站


| ID       | 需求陈述                              | 验收准则                                                          | 状态        | 追溯                                                                                                                                                     |
| -------- | --------------------------------- | ------------------------------------------------------------- | --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| REQ-D-01 | 提供 MQTT 订阅侧脚本示例                   | 可按文档对 broker 试跑                                               | 脚本/文档级    | `[../scripts/mqtt_subscribe_smoke.sh](../scripts/mqtt_subscribe_smoke.sh)`                                                                             |
| REQ-D-02 | RTSP 韧性说明                         | 运维可读 Runbook 级                                                | 文档        | `[rtsp-resilience.md](rtsp-resilience.md)`                                                                                                             |
| REQ-D-03 | 启动前 pack 存在性探测示例                  | stub 对给定文件路径非 0/0 行为明确                                        | 已满足；可选进远程 | `[pack-version-guard.md](pack-version-guard.md)`、`[../scripts/pack_version_guard_stub.sh](../scripts/pack_version_guard_stub.sh)`                      |
| REQ-D-04 | Webhook 入站最小校验服务                  | POST JSON 合法则 200                                             | 已满足       | `[../scripts/webhook_sink_validate.py](../scripts/webhook_sink_validate.py)`                                                                           |
| REQ-D-05 | 本机 Webhook 冒烟（不依赖 curl）           | 脚本退出 0，示例事件被接受                                                | 已满足       | `[../scripts/d_webhook_local_smoke.sh](../scripts/d_webhook_local_smoke.sh)`                                                                           |
| REQ-D-06 | 远程一键可选：板上 pack stub、本机 Webhook 冒烟 | `RUN_REMOTE_PACK_STUB` / `RUN_REMOTE_D_WEBHOOK_LOCAL` 行为与文档一致 | 已满足       | `[../scripts/remote_plan_smoke.sh](../scripts/remote_plan_smoke.sh)`、`[../.env.example](../.env.example)`、`[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)` |


---

## 6. 非功能需求


| ID        | 类别       | 陈述                           | 追溯                                                  |
| --------- | -------- | ---------------------------- | --------------------------------------------------- |
| REQ-NF-01 | 可维护性     | 计划状态、远程顺序、缺口在 MICROPLAN 可查   | `[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)`        |
| REQ-NF-02 | 可重复构建/验收 | 一键脚本与本地校验命令在 README 列出       | `[../README.md](../README.md)`                      |
| REQ-NF-03 | 性能（业务）   | 分辨率/FPS/路数/延迟在 SLA 与基线中定义并实测 | `[input-sources-sla.md](input-sources-sla.md)`、基线文档 |
| REQ-NF-04 | 合规       | 模型与开源许可不用于约定外场景              | 根 `[README.md](../../README.md)`                    |


---

## 7. 发布与迭代（与沟通 Sprint 对齐）

1. **Sprint-1**：REQ-P0-01/03/06 封口；B.1 日志与 SLA/基线挂钩。
2. **Sprint-2**：REQ-A-03～06 与基线一页纸数字收口。
3. **Sprint-3**：REQ-B-02～05 边侧最小实现；事件符合 Schema；REQ-C-01 证据；D 与运维 Runbook（含 MQTT 或 Webhook **真链路**）。

---

## 8. 需求与历史沟通的对应关系（摘要）


| 沟通结论                        | 映射 SRS                     |
| --------------------------- | -------------------------- |
| 0.2 关闭；0.1/0.3 并行至签字+数字封口   | REQ-P0-01、P0-03            |
| A.1–A.2 为集成链达标；A.3–A.6 专项   | REQ-A-01～02、A-03～06        |
| B.1+B.6 为门禁；B.2–B.5 边侧单独立项  | REQ-B-01、B-06、B-02～05、B-07 |
| C Mock 联调；C.1 要 Runbook 证据  | REQ-C-01～04                |
| D 为 v1.1 运维；并入可选远程与本机冒烟     | REQ-D-01～06                |
| 无 GNU timeout、.env 勿提交、许可限制 | §4 约束、REQ-NF-04            |


---

## 9. REQ 实现进度走查（Kit）

> **走查范围**：`platform/` 内脚本、Schema、文档及 **SRS §5「追溯」列**路径；**不**将 `cpp/inspireface/` 等 SDK 源码算作 Kit 交付（A.1/A.2 仅验证板载/配置的库与 pack）。  
> **走查方式**：工作区文件存在性 + 与 [`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md) L3 行对照；**不替代**实机执行 `remote_plan_smoke.sh` 的结论。  
> **按能力域（M1～M6）汇总**：[`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md) **§9**（与 `remote_plan_smoke` 段对照）。  
> **Git 分支**（本条落盘时）：`docs/req-walkthrough-rk3588`。

### 9.1 功能需求（§5.1～§5.5）

| REQ-ID | §5 状态（摘要） | 走查结论 | 说明 |
|--------|-----------------|----------|------|
| P0-01 | 技术已定稿；封口待线下 | **追溯路径已存在** | `decisions/00-deployment-shape.md` |
| P0-02 | 已满足 | **追溯路径已存在** | `schemas/`、`examples/events/`、`scripts/validate_events.py` |
| P0-03 | 模板已有；数字待填 | **追溯路径已存在** | `docs/input-sources-sla.md` — 实测仍依赖现场 |
| P0-04 | 已满足 | **追溯路径已存在** | `scripts/remote_plan_smoke.sh`、`.env.example` |
| P0-05 | 已满足 | **与 P0-04 同源** | `RUN_REMOTE_A2` 行为见 `remote_plan_smoke.sh`、`.env.example` |
| P0-06 | 脚本具备；依赖配置 | **追溯路径已存在** | `rtsp_decode_smoke.sh`、`b1-rtsp-smoke-artifacts.md`、`archive_b1_remote_log.sh` |
| A-01 | 已满足 | **追溯路径已存在** | `scripts/verify_lib_inspireface.sh` |
| A-02 | 已满足（依赖配置） | **追溯路径已存在** | `scripts/a2_featurehub_image_smoke.py` |
| A-03～06 | 文档/模板为主；实测待 Sprint-2 | **追溯路径已存在** | `sprint2-baseline-checklist.md` 等 6 篇 — 与矩阵 M3a「NV12/Session…」行一致 |
| B-01 | 同 P0-06 | **同上** | — |
| B-02～05 | 本仓设计+契约；实现另仓 | **追溯路径已存在** | 文档 + `examples/capture_golden/` + `edge/README.md` — **边侧 C++ 未纳入 Kit** |
| B-06 | 已满足 | **追溯路径已存在** | `B6-event-pipeline.md`、`validate_events.py` |
| B-07 | 已满足 | **追溯路径已存在** | `scripts/validate_pipeline_event.py` |
| C-01 | 清单+Runbook；证据待现场 | **追溯路径已存在** | `C1-featurehub-persistence-checklist.md`、`C1-evidence-runbook.md` |
| C-02～04 | 演示级已满足 | **追溯路径已存在** | `api/control-plane-stub.yaml`、`C2-C4-control-plane.md`、Mock/集成脚本 |
| D-01 | 脚本/文档级 | **追溯路径已存在** | `scripts/mqtt_subscribe_smoke.sh` |
| D-02 | 文档 | **追溯路径已存在** | `docs/rtsp-resilience.md` |
| D-03 | 已满足；可选进远程 | **追溯路径已存在** | `pack-version-guard.md`、`pack_version_guard_stub.sh` |
| D-04 | 已满足 | **追溯路径已存在** | `webhook_sink_validate.py` |
| D-05 | 已满足 | **追溯路径已存在** | `d_webhook_local_smoke.sh` |
| D-06 | 已满足 | **追溯路径已存在** | `remote_plan_smoke.sh`、`.env.example`、`MICROPLAN-STATUS.md` |

### 9.2 非功能需求（§6）

| REQ-ID | 走查结论 | 说明 |
|--------|----------|------|
| NF-01 | **路径已存在** | `MICROPLAN-STATUS.md` |
| NF-02 | **路径已存在** | `README.md` |
| NF-03 | **路径已存在** | `input-sources-sla.md` + 基线 md — 数字待 Sprint-2 |
| NF-04 | **路径已存在** | 仓库根 `README.md`（合规陈述） |

### 9.3 与主仓 SDK（`cpp/`）的边界

- **Kit 契约**不修改、不打包 InspireFace **C++ 实现**；`session.cpp` 等属 **SDK 产品代码**，与 **REQ-A-01～02** 的关系是：脚本在**板侧**加载已安装的 `libInspireFace.so` 或等价产物。  
- **L3 粒度**缺口（边侧流引擎、事件 publish 真链路）见 [功能树 §8](FEATURE-TREE-RK3588-platform.md)、[§9](FEATURE-TREE-RK3588-platform.md) 与 [实现矩阵](IMPLEMENTATION-MATRIX-RK3588.md)。

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-02 | 增补 §9：REQ 功能/非功能逐项 Kit 走查表；与 `cpp/` 边界说明。 |
| 2026-04-02 | §9 文首：链至功能树 §9 M1～M6 模块进度；§9.3 链至功能树 §9。 |
| 2026-04-02 | §1 追溯行：链至《本仓实现策略》。 |


