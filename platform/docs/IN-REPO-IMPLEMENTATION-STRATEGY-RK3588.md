# 功能树全模块 — 在当前 InspireFace 仓库内的实现评估与分支策略

> **依据**：[功能树](FEATURE-TREE-RK3588-platform.md)、[实现矩阵](IMPLEMENTATION-MATRIX-RK3588.md)、[架构说明](ARCH-RK3588-platform.md)。  
> **结论（先读）**：功能树中的 **M1～M6** 含 **Kit（`platform/`）**、**边侧生产进程**、**中心服务** 三类交付物。**不可能也不建议**在单一分支内用同一套代码同时实现「中心管理平台」「多路流引擎」「合规审计大盘」—— 这与 SRS 范围、架构分层一致。可行做法是：**在本仓用多条分支/轨道收敛「本仓承诺」项**，其余在 **另仓中心** 或 **另仓边侧产品** 实现，由 Kit 做契约与门禁。

---

## 1. 「全量实现」在本仓的含义（避免目标误解）

| 若你说的「实现」指 | 在本 InspireFace 主仓是否现实 | 说明 |
|--------------------|-------------------------------|------|
| **SRS / Kit 视角**：契约、脚本、文档、Mock、门禁全覆盖 | ✅ 适合在本仓 **platform/** 多分支迭代 | 与 [SRS §2.1](SRS-RK3588-platform.md) 一致 |
| **边侧生产**：多路 RTSP、环形缓冲、稳定跟踪、抓拍落盘、MQTT/Webhook 真上送 | ⚠️ **可**在仓内做「**演示级 / 最小切片**」（见 §4），**不建议**把完整产品引擎塞进 `cpp/inspireface/` 核心 | 功能树 M2 写明 **C++ 典型在另仓**；主仓已有大量 **`cpp/sample`** 可复用而非复制业务引擎 |
| **中心生产**：设备注册、多租户、真 FeatureHub 集群、审计与指标大盘 | ❌ **不应**塞进本仓库 | OpenAPI 另项目；Kit 仅 [control-plane-stub.yaml](../api/control-plane-stub.yaml) |

因此：**「依照功能树在本库实现所有模块」** 应拆解为：**(A) Kit 全 REQ 收口** + **(B) 可选 C++ 垂直切片** + **(C) 中心另仓**，而不是一个分支写一个单体「大程序」。

---

## 2. 按能力域：本仓已有 vs 建议新分支交付

| 域 | 功能树 Kit 交付（摘要） | 主仓现状（2026-04 走查） | 新分支建议（增量） |
|----|-------------------------|--------------------------|-------------------|
| **M1** | B.1、SLA、归档、韧性文档 | 脚本与文档已在 [组件表](ARCH-RK3588-platform.md#4-组件清单工作区真实文件--能力域) | 填实 **SLA 数字**；可选：`ffprobe` 辅助脚本进 `platform/scripts/` |
| **M2** | 设计 + `edge/README` + golden | 文档与示例已有；**无**统一「产品级」边侧二进制在 Kit | **方案 A**：保持另仓引擎；**方案 B**：在 **`cpp/sample`** 增加「单路/单帧 → 事件 JSON」薄示例，供矩阵 Edge **演示**（非替代另仓） |
| **M3a** | A.1/A.2、Sprint-2 文档 | `verify_lib_*`、`a2_featurehub_image_smoke.py` + 多篇 md | Sprint-2 **数字填入**；可选：CI 调用现有 sample 编译目标（不强制） |
| **M3b** | C1、Mock、TopK | Mock + Runbook 已有 | 生产 **不实现在本仓**；stub **版本对齐**文档即可 |
| **M4** | Schema、校验、Webhook/MQTT 示例 | 已较全 | **P1**：`event_publish_smoke.sh`（POST 到 `webhook_sink_validate`）；**v1.1** `eventId` 进 Schema 附录 |
| **M5** | 决策、编排、C2-C4 | `remote_plan_smoke`、stub 已有；[`decisions/01-contracts-pin-and-workspace-git.md`](../decisions/01-contracts-pin-and-workspace-git.md) | **P0**：PR 模板/Sprint 检查单链接功能树 **§9**；中心功能 **另仓**；边侧 `edge-api` 可拉 `GET /v1/rules/{deviceId}`（client 已实现） |
| **M6** | pack stub、合规引用 | stub + docs 已有 | **v1.1**：指标/审计仍 **中心或边侧另服务** |

---

## 3. 推荐分支策略（多轨并行）

以下为 **Git 分支命名建议**（从当前 `master` 或已有 `docs/*` 分支再分支出）。

| 轨道 | 分支名示例 | 目的 | 主要触碰路径 |
|------|------------|------|----------------|
| **K — Kit 收口** | `feat/rk3588-platform-kit-sprint2` | 关闭 SRS 中「模板已有、数字/证据待填」类缺口；增强脚本与 CI | `platform/**` only |
| **S — SDK 垂直切片（可选）** | `feat/rk3588-edge-event-sample` | 在 **`cpp/sample`** 增加或包装示例：读图或短视频 → HF 链 → **stdout/文件输出符合** `event.schema.json` 的最小字段 | `cpp/sample/**`、`CMakeLists.txt`（可选）、`platform/scripts` 增加校验调用 |
| **D — 文档/矩阵** | `docs/rk3588-traceability` | 仅文档与矩阵、走查表，不跑大工程 | `platform/docs/**` |

**不要**用一个分支同时大改 `cpp/inspireface` 核心与 `platform` 全套门禁—— 审查成本高、回滚难。若必须动核心 SDK，单独分支 + 独立 PR。

---

## 4. 若坚持「边侧也在本仓」：最小可行切片（M2+M3a+M4）

与 [实现矩阵 — 未实现项策略](IMPLEMENTATION-MATRIX-RK3588.md) 一致，但 **落地在本仓** 时建议：

1. **不重写** `cpp/inspireface/session.cpp` 业务逻辑；在 **`cpp/sample`** 新增或拼接：
   - 复用 `FaceTrackSample` / `FaceFeatureHubSample` / persistence 等已有样例模式；
   - 输出层：调用现有推理结果，**序列化为 JSON**（字段对齐 `schemas/event.schema.json` 中与你选的 `eventType`）。
2. **Kit 门禁**：`platform/scripts/validate_pipeline_event.py` 对已生成 JSON **CI 必跑**。
3. ** RTSP 全链路**：可先 **B.1 级**（ffmpeg 解码）再喂帧给 SDK，或继续用 **单帧/图片** 切片；多路调度在 **`face-engine-platform`**（每路线程 + 共享推理节流）；SDK 侧须在文档中明确 **Session 线程安全边界与并发 Session 上限**，供板端容量规划。

这样 **功能树 M2～M4 的「垂直切片」** 可在本仓 **演示闭环**，但不会冒充「生产边侧引擎」。

---

## 5. 中心侧（M5/M6 中的中心能力）

- **设备注册、OTA、审计、多租户**：**新仓库**（如 `face-platform-center`）从 `control-plane-stub.yaml` **演进**为佳。
- 本仓保留：**OpenAPI stub**、**integration_search_topk**、文档中 **Mock 与生产差异**。

---

## 6. 执行顺序（建议）

1. **Kit 轨道**先合并：**P0-03 数字、A.3～A.6 清单打勾、C.1 证据占位** —— 与 [MICROPLAN-STATUS](MICROPLAN-STATUS.md) Sprint 表一致。  
2. 并行评估是否开 **S 轨道**（本仓 sample 事件 JSON）；若团队小，**可跳过 S**，边侧仅另仓。  
3. **v1.1**：Schema 幂等字段 + `event_publish_smoke.sh` + 中心另仓立项。

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-02 | 初版：全模块在本仓的实现边界、三轨道分支策略、可选 sample 垂直切片。 |
