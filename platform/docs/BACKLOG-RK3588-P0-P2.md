# RK3588 差距收口 Backlog（P0 / P1 / P2）

> **来源**：走查《生产级边侧 + Git/契约治理》计划、《三仓实施计划》、[`FEATURE-TREE-RK3588-platform.md`](FEATURE-TREE-RK3588-platform.md) §9、[`IMPLEMENTATION-MATRIX-RK3588.md`](IMPLEMENTATION-MATRIX-RK3588.md) 与当前 workspace 实现。  
> **用途**：执行层逐项拉通，**避免遗漏**；完成后更新 §9 / 矩阵 / SLA 实测格。  
> **图例**：**P0** blocking 生产切片或契约合规；**P1** 生产硬化与证据链；**P2** 产品里程碑 §7 v1.1 与规模化。  
> **条目计数**：P0 **9**、P1 **15**、P2 **16**（合计 **40**）；另有 **追溯索引** 与 §2 能力域 **一对一映射** 防遗漏。  
> **GitHub**：导入步骤见 [`GITHUB-BACKLOG.md`](GITHUB-BACKLOG.md)；**视图/Project** [`GITHUB-PROJECT-RK3588.md`](GITHUB-PROJECT-RK3588.md)；**ID↔Issue** [`GITHUB-ISSUE-INDEX-RK3588.md`](GITHUB-ISSUE-INDEX-RK3588.md)。  
> **执行节奏（波次 / Sprint 映射）**：[`WORK-PLAN-RK3588-NEXT.md`](WORK-PLAN-RK3588-NEXT.md)。  
> **子任务（P0-01-A …）与证据映射**：[`ISSUE-BREAKDOWN-RK3588-P0PLUS.md`](ISSUE-BREAKDOWN-RK3588-P0PLUS.md)。  
> **P0 关单证据模板**：[`P0-ISSUE-EVIDENCE-CHECKLIST.md`](P0-ISSUE-EVIDENCE-CHECKLIST.md)；**center PR**：[`CENTER-IMPLEMENTATION-CHECKLIST.md`](CENTER-IMPLEMENTATION-CHECKLIST.md)；**P0 后 P1 路线**：[`P1-POST-P0-ROADMAP.md`](P1-POST-P0-ROADMAP.md)。  
> **P0 波次执行追踪**：[`RK3588-P0-TRIREPO-CLOSEOUT.md`](RK3588-P0-TRIREPO-CLOSEOUT.md)；**关 P0 文档同步**：[`POST-P0-DOC-SYNC-CHECKLIST.md`](POST-P0-DOC-SYNC-CHECKLIST.md)。  
> **勾选清单（可复制至 Issue）**：[`TODOS-RK3588-CHECKLIST.md`](TODOS-RK3588-CHECKLIST.md)；发版核对 [`RELEASE-CHECKLIST-three-repos.md`](../../docs/RELEASE-CHECKLIST-three-repos.md)。  
> **嵌入式产品线（创飞小智 / RK3588）**：Center **仅 SQLite**；**P2-03（Postgres）不作为本产品排期**。SQLite 运维与容量策略见 workspace [`WORKSPACE-ITERATIONS-06-15.md`](../../../docs/WORKSPACE-ITERATIONS-06-15.md) **迭代 15** 与 [`REQUIREMENTS-MILESTONE-INDEX.md`](../../../docs/REQUIREMENTS-MILESTONE-INDEX.md) 文首「产品部署假定」。

---

## P0 — 阻塞生产闭环或契约风险

| ID | 域 | 差距描述 | 验收/完成判据 | 依赖 |
|----|----|-----------|----------------|------|
| P0-01 | Git/流程 | 三仓 **submodule + 远端** 或等价的「发版 bundle tag（三仓库 SHA）」在团队内 **强制执行**；避免仅 meta 仓 `.gitignore` 忽略子目录长期无指针 | 发布 checklist 含三 commit/tag；新人可按 [`docs/WORKSPACE-GIT.md`](../../../docs/WORKSPACE-GIT.md) 拉齐构建 | 运维/负责人 |
| P0-02 | Git/流程 | **Schema 变更流程**：先 Kit PR → tag → 边侧/中心 bump；PR 模板或 CONTRIBUTING 明确禁止边侧长期手抄 Schema | 文档 + 至少一次 PR 模板合并 | Kit |
| P0-03 | CI | **center** 侧流水线对 ingest/校验 **必须** 设 **`INSPIREFACE_CO_REPO`**（与边侧一致；checkout 后使用运行时 `INSPIREFACE_REPO`），**禁止静默跳过** `validate_pipeline_event.py`（见 [`ci.yml`](../../../face-platform-center/.github/workflows/ci.yml)） | 未配 **`INSPIREFACE_CO_REPO`** 时 job **fail** | face-platform-center |
| P0-04 | M1 | **板端 N≥2 路 RTSP**（或 1 路生产 URL + 1 路文件循环）稳定 **≥30min** 证据：进程存活、`state.json` 多路 `frameCount` 持续增长 | 归档日志路径写入 [`input-sources-sla.md`](input-sources-sla.md) 或 b1 类目录；§9 可引用 | 板子、网络 |
| P0-05 | M1/M4 | 多路真实/准真实流下，**每条出站事件** 经 `validate_pipeline_event.py` **100%**（抽样脚本或 CI nightly） | 脚本 + 报告存档；失败即门禁失败 | P0-04 |
| P0-06 | M2 | **trackId** 与 **HF 生产跟踪** 对齐（非占位 seq）；与 [`platform/edge/README.md`](../edge/README.md)、[`examples/capture_golden`](../examples/capture_golden/golden_manifest.json) **字段语义一致** | SRS B-02～B-05 可勾选需附件；至少一路演示抓图路径正确 | M3a/HF |
| P0-07 | M3a | 板端 **WITH_INSPIREFACE** 连续流 **跑通**（decode → session → 事件），与 [`platform/.env.example`](../.env.example) 变量语义一致 | [`EDGE-M3A-BASELINE.md`](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) 与 [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md) 填 **非 TBD** 行 | InspireFace 构建/pack |
| P0-08 | M4 | **HTTP 出站**：与 center **稳定路径** 联调（超时、TLS 若生产需要）；失败重试现状保留并 **文档化 SLA**（与功能树 M4） | 端到端一条 `face.capture` 在 DB 可查询；Runbook 一步 | face-platform-center |
| P0-09 | 契约 | **`eventId` / 幂等**：若边侧标配 `eventId`，中心 **`INSERT OR IGNORE`** 行为与 Kit Schema **版本一致**（当前 center 部分已实现，需 **跨仓集成测试**） | 集成测试或 `event_publish_smoke` + center 双发验证 | Schema |

---

## P1 — 生产硬化、硬解、可观测与证据

| ID | 域 | 差距描述 | 验收/完成判据 | 依赖 |
|----|----|-----------|----------------|------|
| P1-01 | M1 | **硬件解码**：Rockchip **MPP** 或 **GStreamer mppvideodec** 接入 [`IFrameSource`](../../../face-engine-platform/edge-core/src/pipeline/iframe_source.hpp)，**替换 stub 为主路径**；与 [`nv12-hf-stream-notes.md`](nv12-hf-stream-notes.md) 统一中间格式 | 1080p 级 ≥2 路 CPU 显著低于纯 ffmpeg；文档更新 IPC | 板级 BSP/SDK |
| P1-02 | M1 | **Infer 有界队列**：除 `GlobalInferThrottle` 外，**帧/任务队列 max depth**，背压与 **O（内存）上界**（防 N 路压爆） | 配置项 + 压测报告；`memoryBudgetMb` **实现或删除占位** | P0-04 |
| P1-03 | M1 | **`stream.error` / 断流** 字段与 [`rtsp-resilience.md`](rtsp-resilience.md) **逐字段对齐**（含可选上报 center） | 文档 + 样例事件过 Schema | Kit schema 若需扩展先 PR |
| P1-04 | M2 | **Golden 自动化**：对抓拍目录或 JSON sidecar 与 `golden_manifest` **CI 对比**（允许容差规则写清） | Kit 或边侧 CI 一步 | P0-06 |
| P1-05 | M3a | **自托管 ARM64 CI**（可选）：短小真实流 / 文件循环 **nightly** | [`edge-ci.yml`](../../../face-engine-platform/.github/workflows/edge-ci.yml) `RUN_ARM64_CI` 就绪并有 runner | 基建 |
| P1-06 | M4 | **MQTT 生产客户端**：**libmqtt / paho** 等进程内 publish，**替代或并存** `mosquitto_pub`；topic/QoS 与 [`mqtt_subscribe_smoke.sh`](../scripts/mqtt_subscribe_smoke.sh) **文档锁定** | 板上 MQTT broker 演示；无 shell 依赖 | 网络 |
| P1-07 | M4 | **HTTP 幂等**：客户端侧 **key/header**（若 API 约定）与重试 **非重复副作用** 与 §7 对齐 | 与 §7 草案一致后实现 | v1.1 设计 |
| P1-08 | M5 | **edge-api 管控**：**策略拉取 + 本地缓存**（TTL/版本号），与 [`C2-C4-control-plane.md`](C2-C4-control-plane.md) **差异表同步更新**（含 OpenAPI `info.version`） | 弱网断中心可跑 **上一版缓存**；集成测试 | stub/center |
| P1-09 | M5 | **弱网边侧**：事件 **落盘 spool / 限长队列** 与重试策略（首版可文档 + 最小实现） | Runbook + 演示 | M4 |
| P1-10 | M6 | **pack 哈希门禁（生产级）**：进程内与 [`pack-version-guard.md`](pack-version-guard.md) **负例/正例**一致，不仅 `packGuardScript` shell | 版本不匹配 **可配置退出** | Pack 发布流程 |
| P1-11 | Kit | **SDK 容量文档**：**Session 线程安全**、**并发 Session 上限**、**内存峰值** 写入公开文档（非仅 IN-REPO 一句） | SDK 或 `platform/docs` 专页；矩阵 M3a 引用 | InspireFace SDK |
| P1-12 | M1 | **中心 QoS 汇聚（最小）**：边侧 **QoS 字段** 上送（若 Schema/扩展先行 Kit PR）或 **独立 metrics 端点** | §9 Center 列可从「未」推进 | Schema/center |
| P1-13 | M6 | **ingest / 管控 API 认证**：生产环境 **Token、mTLS 或 API Key**；拒绝匿名写库 | 威胁模型一页 + 默认安全配置 | 安全 |
| P1-14 | M1/M6 | **RTSP/URL 凭据**：配置文件权限、环境变量注入、**日志脱敏**（不打印完整 URL 密码） | 安全审计通过项 | edge-core |
| P1-15 | Kit | **`remote_plan_smoke` 可选扩展**：「边侧拉策略」一步（独立脚本或 env 开关），与 C2-C4 联调清单挂钩 | 文档 + 非默认段跑通 | P1-08 |

---

## P2 — §7 v1.1 与规模化 / 工程债

| ID | 域 | 差距描述 | 验收/完成判据 | 依赖 |
|----|----|-----------|----------------|------|
| P2-01 | M1 | **媒体子进程 / 路级崩溃隔离**（计划选项 B）：IPC（shm/socket）+ 主进程聚合 | 一路 ffmpeg 崩不拖死全进程；设计文档 | 架构 |
| P2-02 | M1 | **配置热更 inotify**（三仓计划曾列）：与 **SIGUSR1** 并存或替代策略写清 | edge-api 文档与行为一致 | 低优先级 |
| P2-03 | M4/M5 | **center Postgres**（或等价）替代/并存 SQLite；**迁移脚本**（*本产品嵌入式路线不采纳；SQLite 运维见文首注*） | 生产部署文档；ingest 性能基线 | DBA |
| P2-04 | M5 | **设备大盘**、**多租户占位**（§7） | UI 或 API 列表 + 权限模型草稿 | 产品 |
| P2-05 | M5 | **OTA** 流程占位或与 M5 API 对齐 | 决策文档 + 最小 API/状态机 | §7 |
| P2-06 | M6 | **审计日志**（谁改策略/谁查库） | 可查询存储 + 保留期策略 | 合规 |
| P2-07 | M6 | **Prometheus**（或等价）指标导出：center + 可选 edge 侧 | `/metrics` 或 sidecar；告警规则示例 | 运维 |
| P2-08 | M3b | **生产 FeatureHub / 管控 / 向量**（**非 Mock**） | 与 C1 Runbook 对齐的 **生产**证据 | 另项目 |
| P2-09 | Kit | **S 轨道**：[`cpp/sample`](../../cpp/sample) **薄示例**「图/短视频 → 符合 Schema 的 JSON」**不替代** face-engine-platform | 矩阵 Edge「演示」可标；CI 可选校验 | CMake |
| P2-10 | M4 | **批量事件 / 边界**（若 §7 Schema 扩展） | Schema PR 先行 + 全仓 bump | v1.1 |
| P2-11 | M2 | **选帧/质量** 与 Schema **face.match** 等后续 eventType（若在路线图） | §8 + 校验脚本 + 边侧 emitter | 产品 |
| P2-12 | 文档 | **FEATURE-TREE §9.1** 与实现 **逐季对齐**（例：M4 center「幂等」一句与 `eventId` 去重现状） | 双月 diff，避免表意落后 | 流程 |
| P2-13 | M6 | **影像/特征留存与合规**：对齐 SRS **NF-04** 与根 README 许可引用；**删除/导出** 流程 | 法务可读 Runbook | 合规 |
| P2-14 | M5 | **配置与策略版本号**：边侧应用策略时带 **version/rev**，可回放与排错 | 日志与 DB 可查询 | P1-08 |
| P2-15 | Kit | **IMPLEMENTATION-MATRIX 填「contracts pin 责任人」**（计划 1.3） | 矩阵或 MICROPLAN 表中具名 | 流程 |
| P2-16 | M5 | **部署形态 0.1 封口**：[`decisions/00-deployment-shape.md`](../decisions/00-deployment-shape.md) 干系人 **签字或执行跟踪闭环**（微计划 0.1） | 决策状态从「待定」→「已采纳/已部署」可证 | 管理 |

---

## 追溯索引（防遗漏对照表）

| 功能树 §2 能力域 | 本 backlog 主要 ID |
|------------------|---------------------|
| M1 CA-Stream | P0-04～05，P1-01～03、12，P2-01～02 |
| M2 CA-Capture | P0-06，P1-04，P2-11 |
| M3a CA-FaceAlgo | P0-07，P1-05、11 |
| M3b CA-Identity | P2-08 |
| M4 CA-Output | P0-08～09，P1-06～07，P2-10 |
| M5 CA-Mgmt | P1-08～09、15，P2-04～05、14、16 |
| M6 CA-OpsSec | P1-10、13～14，P2-06～07、13 |
| Kit/Git/契约/CI | P0-01～03，P1-15，P2-09、12、15 |

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-04 | 初版：P0-P2 全量差距项；与生产级/三仓/§9 走查对齐。 |
| 2026-04-04 | 增补：M6 安全/合规、remote_plan 策略步、矩阵责任人、部署形态 0.1 封口。 |
| 2026-04-04 | 文首链：后续执行节奏文档 `WORK-PLAN-RK3588-NEXT.md`。 |
| 2026-04-04 | 文首链：`TODOS-RK3588-CHECKLIST.md`、workspace `RELEASE-CHECKLIST-three-repos.md`。 |
| 2026-04-04 | 文首链：`GITHUB-PROJECT-RK3588.md`、`GITHUB-ISSUE-INDEX-RK3588.md`。 |
| 2026-04-04 | P0-03：验收句与 **`INSPIREFACE_CO_REPO`** / center `ci.yml` 对齐。 |
