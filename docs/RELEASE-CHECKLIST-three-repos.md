# 四仓发版 Checklist（Backlog P0-01）

> **文件名**历史为 `three-repos`；**例行含第四仓 `management-console`**。  
> 与 [WORKSPACE-GIT.md](../../docs/WORKSPACE-GIT.md)（工作区 meta）、[platform/decisions/01-contracts-pin-and-workspace-git.md](../platform/decisions/01-contracts-pin-and-workspace-git.md) 一致。  
> 子任务拆解：[platform/docs/ISSUE-BREAKDOWN-RK3588-P0PLUS.md](../platform/docs/ISSUE-BREAKDOWN-RK3588-P0PLUS.md)（P0-01-A/B）。  
> **说明**：若仓库以 **meta 工作区根** 存放文档，可与 workspace `docs/RELEASE-CHECKLIST-three-repos.md` 保持同文镜像。

## 每次对外发版或里程碑合并前（例行）

下列项在 **每一次** 对外发布或重大合并前仍需人工逐条核对（勿依赖下文「已演练」一次性结论）：

- [ ] **InspireFace（Kit）**：`git rev-parse HEAD`、若在 tag 上则记 **tag 名**（契约真源以 tag 为准）。
- [ ] **face-engine-platform**：`git rev-parse HEAD`（或 release tag）。
- [ ] **face-platform-center**：`git rev-parse HEAD`（或 release tag）。
- [ ] **management-console**（第四仓）：`git rev-parse HEAD`（或 release tag）。
- [ ] **元信息**：发布说明或 `platform-bundle-YYYYMMDD` 标签下列出 **四仓库 SHA**（及 Kit **tag**）；禁止仅 meta 仓可见而子仓无指针。
- [ ] **contracts**：边侧/中心对 InspireFace **pin** 与本次 SHA/tag 一致（见 contracts 决策文档）。
- [ ] **P0-03（center CI）**：`face-platform-center` 流水线已按 [platform/docs/CENTER-CI-INSPIREFACE-REQUIRED.md](../platform/docs/CENTER-CI-INSPIREFACE-REQUIRED.md) 落地 **未设 `INSPIREFACE_CO_REPO`（或等价）则 fail**；关单证据可链 [InspireFace #4](https://github.com/hpd840321/InspireFace/issues/4) 评论或中心仓 workflow PR。
- [ ] **P1-15 / It-28（remote_plan 策略段）**：默认段 [`platform/plans/remote-plan-default-policies.v1.yaml`](../platform/plans/remote-plan-default-policies.v1.yaml) 与回滚说明 [`platform/docs/REMOTE-PLAN-POLICY-SEGMENT.md`](../platform/docs/REMOTE-PLAN-POLICY-SEGMENT.md)；可选台架验证 `RUN_REMOTE_POLICY_PULL=1`（见 [`platform/scripts/remote_plan_smoke.sh`](../platform/scripts/remote_plan_smoke.sh) 头部注释）。

## 新人克隆验证

- [x] 按 [WORKSPACE-GIT.md](../../docs/WORKSPACE-GIT.md) 方案 A 或 B 拉齐后，`bash scripts/verify-workspace-layout.sh` 通过（**2026-04-04** 工作区演练：`exit 0`）。

## 发版演练记录（P0-01-B，至少每季度或 major 里程碑一次）

完成一次「可复制」演练后在下方填链接（或贴四仓 tag 名 + `git rev-parse` 输出片段）：

| 日期 | Kit tag / SHA | face-engine-platform SHA | face-platform-center SHA | management-console SHA | 操作人 | 备注 / Issue |
|------|-----------------|---------------------------|---------------------------|-------------------------|--------|----------------|
| 2026-04-04 | `23ff2af2fa42037a1fa0913f71e5bc3208d8b983`（分支 `audit/rk3588-craftlabs-alignment-20260403`） | `505f972403aacc6fc9661438233edc5cb6142896`（本工作区 `face-engine-platform` **首次 `git init` 根提交**，见 `.gitignore` 补充 `edge-core/build-*/`） | `8dd54a9501fddba6c4a7ca9e7565aed741892ab9`（`main`） | —（第四仓此时尚未独立 Git） | workspace | P0-01-B；三仓 SHA 与 [CONTRACTS-PIN-OWNERS.md](../platform/docs/CONTRACTS-PIN-OWNERS.md) 同步；关单评论可链本表与 [#2](https://github.com/hpd840321/InspireFace/issues/2)。 |

**本轮已执行的 P0-01 子项（便于 Issue #2 摘录）**：历史行仍为三仓快照；**第四仓**纳入后请在后续发版行补 `management-console` SHA。`verify-workspace-layout.sh`（工作区根）已要求 `management-console/.git`。**M0 复验存档**（可随时重跑覆盖）：[`m0-workspace-verify-20260404.log`](../platform/docs/closeout-evidence/m0-workspace-verify-20260404.log)。后续正式发版仍须完成本节上方「例行」勾选项并更新本表或发布说明。
