# P0 全绿后 — 文档与矩阵同步清单

> 在 [RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md) 四轮波次均可关单后执行本表；避免 §9 / 矩阵与实际脱节。

## 必做

| 文档 | 动作 |
|------|------|
| [FEATURE-TREE-RK3588-platform.md](FEATURE-TREE-RK3588-platform.md) §9.1 | 按实测更新 Kit / Edge / Center 列（尤其 M1 多路 SLA、M2/M3a、M4 center、M5/M6） |
| [IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md) | 更新 L3 行「下一动作」与 Edge/Center 状态；contracts 若 bump 则同步 pin |
| [input-sources-sla.md](input-sources-sla.md) | 「路数与资源」等 **实测**格填数；P0-04-B 证据行可归档链接 |

## 建议

| 文档 | 动作 |
|------|------|
| [AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md](AUDIT-TRIREVIEW-FEATURE-TREE-RK3588.md) | 若结论变化，增修订记录一行并指向关闭的 #2～#10 |
| [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md) | GitHub/证据列填入 PR、归档路径、commit |
| [TODOS-RK3588-CHECKLIST.md](TODOS-RK3588-CHECKLIST.md) | P0 段勾选为完成 |

## 执行登记

| 日期 | 执行人 | 已做（勾选 POST-P0 必做） |
|------|--------|---------------------------|
| 2026-04-08 | workspace | §9.1 / §9.3 已刷新（`FEATURE-TREE-RK3588-platform.md`）；实现矩阵已刷新（`IMPLEMENTATION-MATRIX-RK3588.md`）；`input-sources-sla` 路数行已与 P0-04 一致（复核，未改数）；`TODOS` **P0-DOC** 勾选。 |
| 2026-04-12 | workspace | **迭代 1**：里程碑索引 §4.0 **M2** 与 WBS **§5 台架**口径与 As-Built（**无** `devices` 表、`distinctSourceIds` / `events/recent`）对齐；**必做**三项（§9.1、实现矩阵、`input-sources-sla`）本轮为**例行复核无差分**（未改 FEATURE-TREE / 矩阵 / SLA 正文）。 |

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：三仓走查收口计划 — 关 P0 后文档同步。 |
| 2026-04-08 | 增 **执行登记** 表（首批 POST-P0 同步落盘）。 |
| 2026-04-12 | 登记 **迭代 1** 例行复核（索引/WBS 与 As-Built 对齐；FEATURE-TREE/矩阵/SLA 无正文差分）。 |
