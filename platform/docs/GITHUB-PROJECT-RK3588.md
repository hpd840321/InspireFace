# RK3588 Backlog 与 GitHub Project（阶段 0）

> 与 [GITHUB-BACKLOG.md](GITHUB-BACKLOG.md)、[WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md) 配套。  
> Issue 编号索引：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。  
> **按周排期、关键路径、P1 轮次与 Milestones**：[SCHEDULE-RK3588.md](SCHEDULE-RK3588.md)（**P0-A / P0-B / P0-C / P1-R1～R7 / P2-parallel** 已在 `hpd840321/InspireFace` 与 #2～#41 关联）。

## 仓库与范围

- **当前 Backlog Issue 仓**：`hpd840321/InspireFace`（与 Kit 同源便于契约追溯）。
- **范围标签**：仅纳入 **`rk3588-backlog`**，避免与其它工作项混排。

## 建议的 Saved searches（网页收藏）

将 `OWNER/REPO` 换成你的仓库（以下为 `hpd840321/InspireFace`）：

| 视图 | URL（`is:issue` + `is:open` 可自调） |
|------|--------------------------------------|
| 全部 Backlog | `https://github.com/hpd840321/InspireFace/issues?q=is%3Aissue+label%3Ark3588-backlog` |
| P0 | 同上再加 `+label%3Apriority-p0` |
| P1 | `+label%3Apriority-p1` |
| P2 | `+label%3Apriority-p2` |

## 新建 Project（任选）

1. 仓库 **Projects** → **New project**（或组织级 Project 「链接仓库」）。
2. 列建议：**Backlog / In progress / In review / Done**（或简化为 TODO / Doing / Done）。
3. 自动加入：用「筛选」`label:rk3588-backlog`，批量加入看板；或工作流由负责人手工拖入。
4. **优先级**：先做 `priority-p0`，同一优先级内遵守 [WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md) 波次 B 顺序（P0-04→…）。
5. **Milestone**：以 [SCHEDULE-RK3588.md](SCHEDULE-RK3588.md) 的「GitHub Milestones」表为准；视图可按 `milestone:"P0-A"` 等筛选。
6. **WIP**：`priority-p0` 在制建议 **≤3**（见 [SCHEDULE-RK3588.md](SCHEDULE-RK3588.md) 第 1～2 周 Kickoff）。

## 关闭 Issue 的约定

- **禁止**仅凭「感觉做完」关闭；必须以 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) 对应 ID 的 **验收/完成判据** 为准。
- 关闭时请在 Issue **评论**中贴 **证据**：PR 链接、文档路径、SLA 表行、板端日志归档路径、DB 查询说明、CI run 等（至少一项可复核）。
- 文档同步：P0 全部关闭后执行 WORK-PLAN **P0 收口定义**（§9、实现矩阵、SLA 实测）。

## 修订

| 日期 | 摘要 |
|------|------|
| 2026-04-04 | 初版：视图 URL、Project 步骤、关单约定。 |
| 2026-04-05 | 链接 [SCHEDULE-RK3588.md](SCHEDULE-RK3588.md)；补充 Milestone / WIP 操作项。 |
