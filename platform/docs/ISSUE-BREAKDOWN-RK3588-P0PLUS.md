# RK3588 子问题拆解与 GitHub 映射（P0+）

> 源自计划《RK3588 细化问题拆解、方案评估与执行计划》；父级 Backlog 见 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)；Issue 编号见 [GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。  
> **GitHub** 列：请在子任务关单时填入 `hpd840321/InspireFace#n` 或中心仓 PR 链接。  
> **关单证据清单**（含 P0-05 校验报告首行写法）：[P0-ISSUE-EVIDENCE-CHECKLIST.md](P0-ISSUE-EVIDENCE-CHECKLIST.md)。  
> **P0 波次总追踪（A→B→B续→C）**：[RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md)。

## 波次 A — 治理与 CI

| 子项 | 问题摘要 | 推荐方案要点 | GitHub / 证据 |
|------|----------|--------------|----------------|
| P0-01-A | 三仓事实源 | [WORKSPACE-GIT.md](../../../docs/WORKSPACE-GIT.md)（meta）+ [RELEASE-CHECKLIST-three-repos.md](../../docs/RELEASE-CHECKLIST-three-repos.md)（Kit `docs/`） | [#2](https://github.com/hpd840321/InspireFace/issues/2) 评论附 checklist 勾选或 PR |
| P0-01-B | 发版演练 | checklist「演练记录」节填三仓 tag/SHA | 同上；表内需可点击 SHA/tag |
| P0-02-A | Schema 流程 | [CONTRIBUTING.md](../../CONTRIBUTING.md) + PR 模板 | [#3](https://github.com/hpd840321/InspireFace/issues/3) |
| P0-02-B | pin 可追溯 | [CONTRACTS-PIN-OWNERS.md](CONTRACTS-PIN-OWNERS.md) 填责任人/SHA | 关单时填 commit；索引见 [GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md) |
| P0-03-A | center CI fail | [CENTER-CI-INSPIREFACE-REQUIRED.md](CENTER-CI-INSPIREFACE-REQUIRED.md) 落地 center workflow | [#4](https://github.com/hpd840321/InspireFace/issues/4) + **face-platform-center** workflow PR 链接 |
| P0-03-B | 与 edge-ci 对齐 | 同文档「与 edge-ci 对照」表 | 文档已链 |

## 波次 B — 数据面

| 子项 | 问题摘要 | 推荐方案要点 | GitHub / 证据 |
|------|----------|--------------|----------------|
| P0-04-A | N≥2 路固化 | [runbooks/P0-MULTISTREAM-EVIDENCE.md](runbooks/P0-MULTISTREAM-EVIDENCE.md) 可复制命令块 | #5 |
| P0-04-B | ≥30min 证据 | [input-sources-sla.md](input-sources-sla.md)「P0-04 证据」 | #5 |
| P0-05-A | 事件集合格式 | `validate_pipeline_event_dir.py` 目录/.jsonl；见 Runbook | #6 |
| P0-05-B | 100% 门禁 | CI nightly + 报告存档 | #6 |
| P0-05-C | minimal vs Schema | [VALIDATION-GATES.md](VALIDATION-GATES.md) | 本仓文档 |

## 波次 C — 抓拍与 HF

| 子项 | 问题摘要 | 推荐方案要点 | GitHub / 证据 |
|------|----------|--------------|----------------|
| P0-06-A | trackId 语义 | [edge-core/README.md](../../../face-engine-platform/edge-core/README.md) HF/stub 模式 | #7 |
| P0-06-B | 合成 trackId | `edge_core`：`FEP_WITH_INSPIREFACE` 时用 `0` 占位，HF 解析 | #7 |
| P0-06-C | 实路证据 | [P0-06-TRACKID-GOLDEN-ALIGNMENT.md](P0-06-TRACKID-GOLDEN-ALIGNMENT.md) + [`closeout-evidence/p0-06-stub-face-capture.json`](closeout-evidence/p0-06-stub-face-capture.json) | [#7](https://github.com/hpd840321/InspireFace/issues/7) |
| P0-07-A | HF 长生命周期 | `inspireface_runner.cpp` 进程级 Launch + thread_local Session | #8 |
| P0-07-B | env 对齐 | [.env.example](../.env.example) 与 Runbook | #8 |
| P0-07-C | 基线非 TBD | [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) 等 | #8 |
| P0-bbox | bbox 占位 | [BBOX-PAYLOAD-P0.md](BBOX-PAYLOAD-P0.md) + [event_json.cpp](../../../face-engine-platform/edge-core/src/events/event_json.cpp)；真值接线走 P0-02 | 文档闭环可关单；真值另开 PR |

## 波次 D — 中心与幂等

| 子项 | 问题摘要 | 推荐方案要点 | GitHub / 证据 |
|------|----------|--------------|----------------|
| P0-08-A/B | HTTP 联调 + SLA | [runbooks/P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md) | [#9](https://github.com/hpd840321/InspireFace/issues/9) + **face-platform-center** ingest PR 链接 |
| P0-09-A/B | eventId 幂等 | [runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md) | [#10](https://github.com/hpd840321/InspireFace/issues/10) + center `INSERT OR IGNORE` / 双发脚本证据 |

> center 任务：在 **face-platform-center** 开子 Issue 或 PR；本表填链接。核对表：[CENTER-IMPLEMENTATION-CHECKLIST.md](CENTER-IMPLEMENTATION-CHECKLIST.md)。

## 横向（不挡 P0 关键路径）

| 子项 | 说明 | GitHub / 证据 |
|------|------|----------------|
| OUT-01/02 | 产品默认「仅落盘」；**开启** `forwardStreamErrorsToSink: true` 时 `stream.error` 走 HTTP/MQTT（不重复写 emit 文件行，与 `emitOutputs` 一致） | [edge-core.yaml](../../../face-engine-platform/run/config/edge-core.yaml)、[edge-core/README.md](../../../face-engine-platform/edge-core/README.md) |
| OUT-03 | shell HTTP：`FEP_WITH_HTTP_CURL` 构建矩阵 | Backlog P1 |
| OUT-04 | 进程内 MQTT：路线图 P1-06 | Backlog |
| PERF-01～03 | 全局 throttle、memoryBudgetMb、MPP stub：**按 Sprint 穿插**，本 P0 波次不阻塞关单 | 见 [AUDIT-CODE-QUALITY-RK3588-CHAIN.md](AUDIT-CODE-QUALITY-RK3588-CHAIN.md) / P1 |
| QA-01～03 | 最小单测、golden job、C-1 策略：**按 Sprint 穿插**；门禁策略见 [VALIDATION-GATES.md](VALIDATION-GATES.md) | P1-04 |

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-07 | 初版：与执行计划波次对齐；实现仓库内文档与子任务锚点。 |
| 2026-04-07 | Runbook P0-08/P0-09 补子任务验收；横向 OUT/PERF/QA 链配置与 Sprint 说明。 |
| 2026-04-03 | 走查后续执行计划：波次 A 证据链、VALIDATION-GATES「P0-05+stream.error」、MULTISTREAM 校验报告模板、M3a 基线目标列、§9.2 单帧 HF 边界、矩阵 M2/M3a/M4、AUDIT §2.1、BBOX-PAYLOAD-P0。 |
| 2026-04-03 | 走查梳理与实现计划：链至 P0-ISSUE-EVIDENCE-CHECKLIST、CENTER-IMPLEMENTATION-CHECKLIST；TODOS 文首补充。 |
