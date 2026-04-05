# RK3588 后续工作计划（源自 Backlog 执行节奏）

> **单一事实源（条目级）**：[BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)（40 条，P0～P2）。  
> **本文件**：把 Backlog **排成可执行波次**、标 **依赖与并行边界**、对齐 **三仓** 与 [MICROPLAN-STATUS.md](MICROPLAN-STATUS.md) Sprint；**不替代** Backlog 表格中的验收原文。  
> **GitHub**：登录 `gh` 后可选将条目导入 Issues，见 [GITHUB-BACKLOG.md](GITHUB-BACKLOG.md)；**Project 与视图**：[GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)；**ID↔Issue 编号**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。  
> **按周 / Sprint 排期与 GitHub Milestone 映射**：[SCHEDULE-RK3588.md](SCHEDULE-RK3588.md)。  
> **勾选清单**：[TODOS-RK3588-CHECKLIST.md](TODOS-RK3588-CHECKLIST.md)；**P1 分组与 Issue**：[ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md)。  
> **P0 Issue 关单证据**：[P0-ISSUE-EVIDENCE-CHECKLIST.md](P0-ISSUE-EVIDENCE-CHECKLIST.md)；**center 仓 PR**：[CENTER-IMPLEMENTATION-CHECKLIST.md](CENTER-IMPLEMENTATION-CHECKLIST.md)；**P0 后 P1**：[P1-POST-P0-ROADMAP.md](P1-POST-P0-ROADMAP.md)。  
> **三仓走查收口 — P0 波次追踪**：[RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md)；**关 P0 后文档同步**：[POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md)。

---

## 0. 前置（手工）

1. **GitHub CLI**：`gh auth login`；`gh auth status` 通过。  
2. **（可选）** 在目标仓执行 [github_publish_backlog.sh](../scripts/github_publish_backlog.sh)：先 `DRY_RUN=1`，确认仓库与标签无误后再正式跑；**禁止重复整批导入**。  
3. **环境**：板端、网络、中心测试环境按各 P0 条目的「依赖」列预备。

---

## 1. P0 波次（必须先收口）

### 波次 A — 治理与门禁（可并行）

| 顺序建议 | Backlog ID | GitHub（hpd840321/InspireFace） | 主责仓 / 角色 | 产出 |
|----------|------------|-----------------------------------|-----------------|------|
| A1 | [P0-01](BACKLOG-RK3588-P0-P2.md) | [#2](https://github.com/hpd840321/InspireFace/issues/2) | workspace / 三仓流程 | 发布 checklist、新人可按 [WORKSPACE-GIT.md](../../../docs/WORKSPACE-GIT.md) 构建 |
| A2 | [P0-02](BACKLOG-RK3588-P0-P2.md) | [#3](https://github.com/hpd840321/InspireFace/issues/3) | InspireFace（Kit） | Schema 变更流程文档 + PR 模板合并证据 |
| A3 | [P0-03](BACKLOG-RK3588-P0-P2.md) | [#4](https://github.com/hpd840321/InspireFace/issues/4) | face-platform-center | center CI 未配 `INSPIREFACE_REPO` 等变量时 **fail**，与边侧 CI 语义对齐 |

**退出波次 A**：三条各自的「验收/完成判据」在 Backlog 中可勾选或附链接。

### 波次 B — 边侧多路与算法基线（强依赖顺序）

| 顺序 | Backlog ID | GitHub | 说明 |
|------|------------|--------|------|
| B1 | [P0-04](BACKLOG-RK3588-P0-P2.md) | [#5](https://github.com/hpd840321/InspireFace/issues/5) | N≥2 路 RTSP/文件循环 **≥30min** 稳定证据；写入 [input-sources-sla.md](input-sources-sla.md) 或 b1 类归档；[runbooks/P0-MULTISTREAM-EVIDENCE.md](runbooks/P0-MULTISTREAM-EVIDENCE.md) |
| B2 | [P0-05](BACKLOG-RK3588-P0-P2.md) | [#6](https://github.com/hpd840321/InspireFace/issues/6) | **依赖 B1**：多路流下事件 **100%** 过 `validate_pipeline_event.py`（[validate_pipeline_event_dir.py](../scripts/validate_pipeline_event_dir.py)） |
| B3 | [P0-06](BACKLOG-RK3588-P0-P2.md) | [#7](https://github.com/hpd840321/InspireFace/issues/7) | trackId 与 HF / golden 字段语义对齐；实路抓图证据 |
| B4 | [P0-07](BACKLOG-RK3588-P0-P2.md) | [#8](https://github.com/hpd840321/InspireFace/issues/8) | `WITH_INSPIREFACE` 连续流跑通；[EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)、[sprint2-baseline-checklist.md](sprint2-baseline-checklist.md) **非 TBD** |

### 波次 C — 中心出站与契约（依赖 B 与 Schema）

| 顺序 | Backlog ID | GitHub | 说明 |
|------|------------|--------|------|
| C1 | [P0-08](BACKLOG-RK3588-P0-P2.md) | [#9](https://github.com/hpd840321/InspireFace/issues/9) | HTTP 出站与 center 稳定路径；[runbooks/P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md)；DB 可查 `face.capture` |
| C2 | [P0-09](BACKLOG-RK3588-P0-P2.md) | [#10](https://github.com/hpd840321/InspireFace/issues/10) | `eventId`/幂等；[runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md)；跨仓集成测试 |

**P0 收口定义**：P0-01～09 共 9 条（Issue [#2](https://github.com/hpd840321/InspireFace/issues/2)～[#10](https://github.com/hpd840321/InspireFace/issues/10)）全部满足 Backlog 判据后在 GitHub **关闭对应 Issue**（评论附证据链接）；并回头更新 [FEATURE-TREE-RK3588-platform.md](FEATURE-TREE-RK3588-platform.md) §9、[IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md) 与 [input-sources-sla.md](input-sources-sla.md) 实测格。

```mermaid
flowchart TB
  subgraph waveA [WaveA_Governance]
    P001[P0-01_Git]
    P002[P0-02_SchemaProcess]
    P003[P0-03_CenterCI]
  end
  subgraph waveB [WaveB_Edge]
    P004[P0-04_MultiStream]
    P005[P0-05_Validate100]
    P006[P0-06_trackId]
    P007[P0-07_WITH_INSPIREFACE]
  end
  subgraph waveC [WaveC_CenterContract]
    P008[P0-08_HTTP]
    P009[P0-09_eventId]
  end
  P004 --> P005
  P004 --> P007
  P005 --> P006
  waveA --> waveB
  P005 --> P008
  P002 --> P009
  P008 --> P009
```

---

## 2. P1 波次（P0 后或经评估局部并行）

建议按 **能力域成组** 开_issue/分支，减少跨仓冲突（**Issue 表**见 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md)）：

1. **M1 硬能力与韧性**：[P1-01](BACKLOG-RK3588-P0-P2.md)～03、12、14 — [#11](https://github.com/hpd840321/InspireFace/issues/11) [#12](https://github.com/hpd840321/InspireFace/issues/12) [#13](https://github.com/hpd840321/InspireFace/issues/13) [#22](https://github.com/hpd840321/InspireFace/issues/22) [#24](https://github.com/hpd840321/InspireFace/issues/24)。  
2. **M2 证据链**：[P1-04](BACKLOG-RK3588-P0-P2.md) — [#14](https://github.com/hpd840321/InspireFace/issues/14)。  
3. **M3a 与 Kit 文档**：[P1-05](BACKLOG-RK3588-P0-P2.md)、[P1-11](BACKLOG-RK3588-P0-P2.md) — [#15](https://github.com/hpd840321/InspireFace/issues/15) [#21](https://github.com/hpd840321/InspireFace/issues/21)。  
4. **M4 出站硬化**：[P1-06](BACKLOG-RK3588-P0-P2.md)～07 — [#16](https://github.com/hpd840321/InspireFace/issues/16) [#17](https://github.com/hpd840321/InspireFace/issues/17)。  
5. **M5 管控与弱网**：[P1-08](BACKLOG-RK3588-P0-P2.md)～09、[P1-15](BACKLOG-RK3588-P0-P2.md) — [#18](https://github.com/hpd840321/InspireFace/issues/18) [#19](https://github.com/hpd840321/InspireFace/issues/19) [#25](https://github.com/hpd840321/InspireFace/issues/25)。  
6. **M6 与运营安全**：[P1-10](BACKLOG-RK3588-P0-P2.md)、[P1-13](BACKLOG-RK3588-P0-P2.md) — [#20](https://github.com/hpd840321/InspireFace/issues/20) [#23](https://github.com/hpd840321/InspireFace/issues/23)。

每条仍以 Backlog 表格的 **验收** 为关闭标准。

---

## 3. P2 轨道（与 P1 并行推进的工程债 / v1.1）

- **非阻塞 P0 闭包**：文档对齐（[P2-12](BACKLOG-RK3588-P0-P2.md) [#37](https://github.com/hpd840321/InspireFace/issues/37)）、矩阵责任人（[P2-15](BACKLOG-RK3588-P0-P2.md) [#40](https://github.com/hpd840321/InspireFace/issues/40)）、cpp sample（[P2-09](BACKLOG-RK3588-P0-P2.md) [#34](https://github.com/hpd840321/InspireFace/issues/34)）可与波次 A/B 穿插。  
- **架构/产品决策项**：子进程隔离 [#26](https://github.com/hpd840321/InspireFace/issues/26)、热更 [#27](https://github.com/hpd840321/InspireFace/issues/27)、Postgres [#28](https://github.com/hpd840321/InspireFace/issues/28)（**嵌入式 SKU 以 SQLite 为准**；Postgres 保留给其他部署形态 / 全局路线图）、设备大盘/OTA [#29](https://github.com/hpd840321/InspireFace/issues/29) [#30](https://github.com/hpd840321/InspireFace/issues/30)、FeatureHub [#33](https://github.com/hpd840321/InspireFace/issues/33)、批量事件 [#35](https://github.com/hpd840321/InspireFace/issues/35)、face.match [#36](https://github.com/hpd840321/InspireFace/issues/36) — 见 [P2-TRACKING-BACKLOG.md](P2-TRACKING-BACKLOG.md) **先评审再排期**。  
- **运维合规**：[#31](https://github.com/hpd840321/InspireFace/issues/31) [#32](https://github.com/hpd840321/InspireFace/issues/32) [#38](https://github.com/hpd840321/InspireFace/issues/38)。  
- **封口类**：策略 version [#39](https://github.com/hpd840321/InspireFace/issues/39)、部署形态 [#41](https://github.com/hpd840321/InspireFace/issues/41) 与 `decisions/00-deployment-shape.md`、微计划 0.1 同步。  
- **全文索引**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。

---

## 4. 与 MICROPLAN Sprint 的对应关系

| 微计划 Sprint | 本工作计划的重心 |
|---------------|------------------|
| Sprint-1 封口 | 波次 A 部分 + 0.1/0.3/B.1 证据，与 P0-01、P0-04 文案对齐 |
| Sprint-2 | 波次 B 的 B1～B4 与清单：[sprint2-baseline-checklist.md](sprint2-baseline-checklist.md) |
| Sprint-3 | 波次 C + P1 的 M4/M5 初齿，与 [edge/README.md](../edge/README.md)、C1 Runbook、D 链路 |

详细脚本顺序仍以 [MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)「远程一键顺序」为准。

---

## 5. 节奏建议（管理视角）

- **周节奏**：每周选择 1～2 个 Backlog ID 为「承诺关闭」，门禁失败不扩 scope。  
- **三仓协调**：任何 Schema 变更走 P0-02；合并后 bump 边侧/中心 pinned 版本。  
- **证据留存**：板端长稳、校验报告、集成测试日志路径写入 SLA/Runbook，避免口头条目「完成」。

---

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-04 | 初版：P0 三波次 + P1 分组 + P2 轨道 + 与 MICROPLAN 映射。 |
| 2026-04-04 | 增补：GitHub Issue 列（hpd840321/InspireFace #2–#41）与 Runbook/脚本链。 |
