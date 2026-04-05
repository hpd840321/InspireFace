# RK3588 三仓功能走查收口 — P0 波次执行追踪

> 对应计划《RK3588 三仓走查收口计划》（本仓库 `.cursor/plans`）；**不替代** [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) 验收原文。  
> **关单证据通用要求**：[P0-ISSUE-EVIDENCE-CHECKLIST.md](P0-ISSUE-EVIDENCE-CHECKLIST.md)。

## 波次 A — 治理与门禁（P0-01～P0-03）

| 项 | Issue | 自检（关单前） |
|----|-------|----------------|
| P0-01 | [#2](https://github.com/hpd840321/InspireFace/issues/2)（**已关闭**） | [x] [RELEASE-CHECKLIST-three-repos.md](../../docs/RELEASE-CHECKLIST-three-repos.md) **演练表**已填三 SHA（2026-04-04）；[`closeout-evidence/m0-workspace-verify-20260404.log`](closeout-evidence/m0-workspace-verify-20260404.log)（复验 stdout + 当前 HEAD 快照） |
| P0-02 | [#3](https://github.com/hpd840321/InspireFace/issues/3)（**已关闭**） | [x] [CONTRIBUTING.md](../../CONTRIBUTING.md) + [`.github/pull_request_template.md`](../../.github/pull_request_template.md) + [CONTRACTS-PIN-OWNERS.md](CONTRACTS-PIN-OWNERS.md) pin 行已填 |
| P0-03 | [#4](https://github.com/hpd840321/InspireFace/issues/4)（**已关闭**） | [x] **face-platform-center**：[`ci.yml`](../../../face-platform-center/.github/workflows/ci.yml) 已实现；缺 **`INSPIREFACE_CO_REPO`** 则 fail（与 [CENTER-CI-INSPIREFACE-REQUIRED.md](CENTER-CI-INSPIREFACE-REQUIRED.md) 一致）；**请保留** 远端 Variable + 绿 build 作为运行态证据 |

**退出波次 A**：Issue #2～#4 **已由团队手工关闭**；后续审计可对照本表链接与中心仓 Actions。**理想**关单仍建议在 Issue 内补评论链（RELEASE / Actions run）。

---

## 波次 B — 数据面（P0-04～P0-05）

| 项 | Issue | 自检（关单前） |
|----|-------|----------------|
| P0-04 | [#5](https://github.com/hpd840321/InspireFace/issues/5)（**已关闭**） | [x] [input-sources-sla.md — P0-04](input-sources-sla.md#p0-04-多路长跑证据登记) + artifacts 镜像 |
| P0-05 | [#6](https://github.com/hpd840321/InspireFace/issues/6)（**已关闭**） | [x] [input-sources-sla — P0-05](input-sources-sla.md#p0-05-出站事件-minimal-门禁100) + `VALIDATION_GATES` |

**退出波次 B**：#5、#6 **均已关闭**（远端 2026-04-04）；证据以 `input-sources-sla` P0-04/05 节为准。

---

## 波次 B 续 — 抓拍与 HF（P0-06～P0-07）

| 项 | Issue | 自检（关单前） |
|----|-------|----------------|
| P0-06 | [#7](https://github.com/hpd840321/InspireFace/issues/7)（**已关闭**） | [x] [P0-06-TRACKID-GOLDEN-ALIGNMENT.md](P0-06-TRACKID-GOLDEN-ALIGNMENT.md) + [`closeout-evidence/p0-06-stub-face-capture.json`](closeout-evidence/p0-06-stub-face-capture.json) |
| P0-07 | [#8](https://github.com/hpd840321/InspireFace/issues/8)（**已关闭**） | [x] [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)；HF 数值第二节待 pack 补登 |

**退出波次 B 续**：#7、#8 **已由团队手工关闭**；**HF 数值**仍在 [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) 第二节补登。

---

## 波次 C — 中心出站与幂等（P0-08～P0-09）

| 项 | Issue | 自检（关单前） |
|----|-------|----------------|
| P0-08 | [#9](https://github.com/hpd840321/InspireFace/issues/9)（**已关闭**） | [x] [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md) + [`center_http_smoke.py`](../scripts/center_http_smoke.py)；日志 [`closeout-evidence/p0-08-center-http-smoke-20260408.log`](closeout-evidence/p0-08-center-http-smoke-20260408.log) |
| P0-09 | [#10](https://github.com/hpd840321/InspireFace/issues/10)（**已关闭**） | [x] **台架**：[`closeout-evidence/p0-09-pytest-idempotency-20260408.log`](closeout-evidence/p0-09-pytest-idempotency-20260408.log)（`test_ingest_idempotent_event_id`）；Issue **#10** 关单评论链 pytest/Runbook；生产双发见 [P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md) |

**退出波次 C**：#9、#10 **均已关闭**；中心仓见 [CENTER-IMPLEMENTATION-CHECKLIST.md](CENTER-IMPLEMENTATION-CHECKLIST.md)。  
**说明**：工作区应并列 `face-platform-center/`（与根 `README.md` 一致）；若团队仅用远程仓开发，验收仍以 **PR + Issue** 证据为准。

---

## P0 全部退出后

执行 [POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md)，并按 [P1-POST-P0-ROADMAP.md](P1-POST-P0-ROADMAP.md) 排 P1。

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：三仓走查收口计划 — P0 波次执行追踪表。 |
| 2026-04-04 | 波次 A 自检列：P0-01～03 与工作区 RELEASE / Pin / CI 文档同步；P0-03 强调远端 Variable + 绿 run。 |
| 2026-04-08 | Issue #2～#4 标记为团队手工关闭；退出条件句改为「可审计对照」说明。 |
| 2026-04-08 | 波次 B 续/C：#7～#9 证据 — `P0-06-TRACKID-GOLDEN-ALIGNMENT`、`EDGE-M3A` stub 表、`center_http_smoke.py` + 日志。 |
| 2026-04-08 | #7～#9 手工关闭；波次 B「#5/#6」与 `input-sources-sla` 对齐；P0-09 增加 pytest 日志；推进 #10 / POST-P0。 |
| 2026-04-04 | **M0**：波次 A P0-01 自建 `m0-workspace-verify-20260404.log`（便于 Issue #2 评论或索引引用）。 |
| 2026-04-04 | **#10** 已关；波次 C 退出句与 P0-09 自检列同步。 |
