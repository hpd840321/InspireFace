# RK3588 Backlog 代办排期与执行计划

> **依据**：[WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md)、[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)、[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)、[BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)。  
> **GitHub**：`hpd840321/InspireFace`；**Milestone ↔ Issue** 见本文末「GitHub Milestones」；Project 操作见 [GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)。

## 约定

- **时间单位**：「第 N 周」为相对周次；团队将 **第 0 周周一** 定为排期起点后，所有周次平移即可。
- **承诺粒度**：每周力争 **关闭 1～2 条** Issue（对应 Backlog ID），以 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) 验收为准；关单时评论附证据（与 [GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md) 一致）。
- **Issue 编号**：以下 `#n` 与 [GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md) 一致；若换仓，仅替换索引文件中的链接。

## 总览：Sprint 与 P0 波次对齐

| 微计划 Sprint（[MICROPLAN-STATUS.md](MICROPLAN-STATUS.md)） | 建议周次（相对） | 与 Backlog / Issue 的对应 |
|----------------|------------------|---------------------------|
| Sprint-1 封口（0.1、0.3、B.1） | 第 1～2 周 | 与 **P0 波次 A** 重叠：#2 #3 #4；穿插 **P0-04 前置**（环境/B.1）；文档项 P2-16 #41、P2-15 #40 可启动 |
| Sprint-2 基线（连续流、清单） | 第 3～5 周 | **P0 波次 B**：#5 → #6 → #7 → #8（严格顺序）；对齐 sprint2-baseline、EDGE-M3A |
| Sprint-3 出站/契约 | 第 6～7 周 | **P0 波次 C**：#9 → #10；随后 **P0 收口文档**（§9、矩阵、SLA，无单独 Issue 时可记在里程碑描述） |
| P1 硬化（多轮） | 第 8 周起 | 按 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md) 分 M1～M6 **每轮 1～2 个 squad**（见下表） |
| P2 并行 | 全流程穿插 | 文档/流程类 #34 #37 #40；架构类需 **评审周** 后再进开发排期 |

## 关键路径（必须顺序遵守的部分）

```mermaid
flowchart LR
  W1[Wk1-2_P0A]
  W3[Wk3_P04]
  W4[Wk4_P05]
  W45[Wk4-5_P06-P07]
  W6[Wk6_P08]
  W7[Wk7_P09]
  Doc[P0_doc_sweep]
  W1 --> W3
  W3 --> W4
  W3 --> W45
  W4 --> W45
  W45 --> W6
  W6 --> W7
  W7 --> Doc
```

- **P0-04 #5** 解锁 **P0-05 #6** 与 **P0-07 #8**（可与 #6、#7 部分重叠，但 #5 的长跑证据须先有）。
- **P0-05 #6** 后再紧实关闭 **P0-06 #7**（验收上依赖多路真实流校验）。
- **P0-08 #9** 建议在 **P0-05** 有稳定事件后再做 center 联调（避免无效联调）。

## 按周排期（建议默认）

| 周次 | 目标 Issue（主） | 次要 / 并行 |
|------|------------------|-------------|
| 1 | #2 #3 #4（P0-A 全开；至少推进到可验收状态） | #40 #41；#34 #37 任选其一轻量启动 |
| 2 | #2 #3 #4 **关闭**（附证据）；center #4 若滞后则延续到此周 | B.1 环境、归档脚本演练 |
| 3 | #5 P0-04 长跑 + SLA 填报 | — |
| 4 | #6 P0-05 100% 校验报告 | #7 与板端并行核对 |
| 5 | #7 #8 **关闭**（HF/track + 基线表非 TBD） | #14 仅可在 #7 实路证据就绪后进入开发 |
| 6 | #9 P0-08 HTTP + DB | M1 squad 预备（#11～#13）设计评审 |
| 7 | #10 P0-09 幂等 | **P0 收口**：更新 §9、矩阵、SLA |
| 8+ | P1：优先 **M4** #16 #17（出站硬化）或 **M1** #11～#13（硬解/韧性）二选一为主轴 | M5 #18～#20、M6 #20 #23 按人力并行 |

### 第 1～2 周执行要点（Kickoff）

- **闭环**：#2 #3 #4 满足 Backlog 判据后关单（评论附证据）。
- **并行启动**：#40（P2-15）、#41（P2-16）可在 Sprint-1 同时立项/拆任务；可选轻量启动 #34、#37（与 P2 评审/文档轨道一致）。
- **WIP**：Project 的 **priority-p0** 列本周在制建议 ≤3（见 [GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)）。

### 第 3～5 周（P0-B 窗口）

- 严格顺序 **#5 → #6 → #7 / #8**；#7 与 #8 可在 #6 稳定后与板端并行推进。
- **退出 P0-B**：#5～#8 均关单且 BACKLOG 验收可追溯（多路证据、校验报告、HF/track、基线表非 TBD）。

### 第 6～7 周（P0-C 与收口）

- **#9 → #10** 按 WORK-PLAN 波次 C 执行。
- **文档收口**：更新 [FEATURE-TREE-RK3588-platform.md](FEATURE-TREE-RK3588-platform.md) §9、[IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md)、[input-sources-sla.md](input-sources-sla.md) 实测格（与 WORK-PLAN「P0 收口定义」一致）。

## P1 多 Sprint 拆分建议（第 8 周起，每 2 周一轮）

| 轮次 | 主 squad | Issue |
|------|-----------|------|
| P1-R1 | M4 出站 | #16 #17 |
| P1-R2 | M1 核心 | #11 #12 #13 |
| P1-R3 | M1 扩展 | #22 #24 |
| P1-R4 | M5 | #18 #19 #25 |
| P1-R5 | M6 | #20 #23 |
| P1-R6 | M3a+Kit | #15 #21 |
| P1-R7 | M2 | #14（强依赖 P0-06 已关） |

可根据团队人数 **合并 R1+R2** 或 **并行 R1 与 R4**（注意 Schema 变更仍走 #3 流程）。

### 第 8 周起轮替节奏

- 默认顺序与上表一致：**M4 → M1（核心）→ M1（扩展）→ M5 → M6 → M3a+Kit → M2**（见 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md)）。
- 每轮视人力关闭 **1～2 条** Issue，避免与 P0 未结项抢 Critical Path。

## P2 排期原则

- **评审闸门**（占满 0.5～1 周、不出代码）：#26 #27 #28 #33 #35 #36 — 在 [P2-TRACKING-BACKLOG.md](P2-TRACKING-BACKLOG.md) 记决议与目标日期。
- **文档/流程**（与 P0-A 同周可开工）：#34 #37 #40。
- **合规运维**：#31 #32 #38 排在 P1 出站稳定之后更稳妥。
- **封口**：#39 #41 与微计划 0.1、部署形态决策同一里程碑。

## GitHub Milestones（仓库内已建）

以下 Milestone 已在 **`hpd840321/InspireFace`** 创建，并已关联对应 Issue（#2～#41 全覆盖）：

| Milestone | GitHub Issue |
|-------------|--------------|
| **P0-A** | #2, #3, #4 |
| **P0-B** | #5, #6, #7, #8 |
| **P0-C** | #9, #10 |
| **P1-R1** | #16, #17 |
| **P1-R2** | #11, #12, #13 |
| **P1-R3** | #22, #24 |
| **P1-R4** | #18, #19, #25 |
| **P1-R5** | #20, #23 |
| **P1-R6** | #15, #21 |
| **P1-R7** | #14 |
| **P2-parallel** | #26～#41（评审 / 其它 P2 / 文档 / 合规 / 封口；执行顺序以本节「P2 排期原则」为准） |

**落地提醒**：

1. 在 Project 视图将本周 **priority-p0** 拖入 In progress，**WIP≤3**。
2. P2 单轨 Milestone 仅为归类；**#31 #32 #38** 等仍建议排在 P1 出站稳定之后，并在 [P2-TRACKING-BACKLOG.md](P2-TRACKING-BACKLOG.md) 跟踪闸门日期。
