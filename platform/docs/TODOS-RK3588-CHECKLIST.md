# RK3588 Backlog 勾选清单（与计划同源）

> **验收原文**以 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) 为准。  
> **波次与依赖**见 [WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md)。  
> **GitHub Issues**：[GITHUB-BACKLOG.md](GITHUB-BACKLOG.md)；**Project 视图**：[GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)；**编号索引**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)；**P1 分组**：[ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md)。  
> **关单证据（#2～#10）**：[P0-ISSUE-EVIDENCE-CHECKLIST.md](P0-ISSUE-EVIDENCE-CHECKLIST.md)。

## 前置

- [x] **PRE-1** `gh auth login` 且 `gh auth status` 通过（本机账号已验证）
- [x] **PRE-2**（可选）已导入 **hpd840321/InspireFace** Issues（40 条，`rk3588-backlog`）；勿重复整批执行脚本

## M0 里程碑（= P0-01～P0-03）

- [x] **M0 工程基座** — 出口见 [REQUIREMENTS-MILESTONE-INDEX.md](../../../docs/REQUIREMENTS-MILESTONE-INDEX.md) §4.1 **M0**；布局复验 [closeout-evidence/m0-workspace-verify-20260404.log](closeout-evidence/m0-workspace-verify-20260404.log)

## M1 里程碑（= P0-04～P0-09 + P0-DOC）

- [x] **M1 边侧数据面（P0）** — 进度快照见 [REQUIREMENTS-MILESTONE-INDEX.md](../../../docs/REQUIREMENTS-MILESTONE-INDEX.md) **§4.0**；Issue [#5](https://github.com/hpd840321/InspireFace/issues/5)～[#10](https://github.com/hpd840321/InspireFace/issues/10) **已关闭**

## P0（9）

- [x] **P0-01** Git/流程 — [RELEASE-CHECKLIST-three-repos.md](../../docs/RELEASE-CHECKLIST-three-repos.md)；Issue [#2](https://github.com/hpd840321/InspireFace/issues/2) **已关闭**（手工）
- [x] **P0-02** Schema 流程与 PR 模板 — [CONTRIBUTING.md](../../CONTRIBUTING.md)、[PR 模板](../../.github/pull_request_template.md)、[CONTRACTS-PIN-OWNERS.md](CONTRACTS-PIN-OWNERS.md)；[#3](https://github.com/hpd840321/InspireFace/issues/3) **已关闭**（手工）
- [x] **P0-03** center CI **`INSPIREFACE_CO_REPO`** — [CENTER-CI-INSPIREFACE-REQUIRED.md](CENTER-CI-INSPIREFACE-REQUIRED.md)、[`ci.yml`](../../../face-platform-center/.github/workflows/ci.yml)；[#4](https://github.com/hpd840321/InspireFace/issues/4) **已关闭**（手工）；运行态请以中心仓 Actions 为准
- [x] **P0-04** 多路 ≥30min — [input-sources-sla.md — P0-04](input-sources-sla.md#p0-04-多路长跑证据登记)；[#5](https://github.com/hpd840321/InspireFace/issues/5) **已关闭**
- [x] **P0-05** 事件 minimal 门禁 — [input-sources-sla — P0-05](input-sources-sla.md#p0-05-出站事件-minimal-门禁100)；[#6](https://github.com/hpd840321/InspireFace/issues/6) **已关闭**
- [x] **P0-06** — [#7](https://github.com/hpd840321/InspireFace/issues/7) **已关闭**（手工）；[P0-06-TRACKID-GOLDEN-ALIGNMENT.md](P0-06-TRACKID-GOLDEN-ALIGNMENT.md)
- [x] **P0-07** — [#8](https://github.com/hpd840321/InspireFace/issues/8) **已关闭**（手工）；[EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)
- [x] **P0-08** — [#9](https://github.com/hpd840321/InspireFace/issues/9) **已关闭**（手工）；[`center_http_smoke.py`](../scripts/center_http_smoke.py)
- [x] **P0-09** eventId/幂等 — [closeout-evidence/p0-09-pytest-idempotency-20260408.log](closeout-evidence/p0-09-pytest-idempotency-20260408.log)、[P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md)；[#10](https://github.com/hpd840321/InspireFace/issues/10) **已关闭**（Issue 评论贴台架日志 / Runbook 链）

## P0 收口文档

- [x] **P0-DOC** §9、实现矩阵、SLA 复核 — [POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md) **执行登记**（2026-04-08）；残余 **TBD** 见 `input-sources-sla` / **P1**

## P1（15）

- [ ] **P1-01**～**P1-15** 见 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)；工程说明 [SDK-CAPACITIES-EDGE.md](SDK-CAPACITIES-EDGE.md)、[GOLDEN-CI.md](GOLDEN-CI.md)

## P2（16）

- [ ] **P2-01**～**P2-16** 见 Backlog；汇总 [P2-TRACKING-BACKLOG.md](P2-TRACKING-BACKLOG.md)；责任人 [CONTRACTS-PIN-OWNERS.md](CONTRACTS-PIN-OWNERS.md)
