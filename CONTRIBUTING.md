# Contributing to InspireFace（Kit）

## Schema 与契约（P0-02-A）

修改 **`platform/schemas/event.schema.json`** 或与仓外共享的等价契约时：

1. **必须**同步更新 `platform/scripts/validate_events.py`、`validate_pipeline_event.py`（若适用）及 `platform/examples/events/` 等样例。
2. **禁止**仅在 face-engine-platform / face-platform-center 手抄 Schema；边侧与中心应 bump 到 Kit **tag** 或 pin commit（见 [platform/docs/CONTRACTS-PIN-OWNERS.md](platform/docs/CONTRACTS-PIN-OWNERS.md)）。
3. 发起 PR 时勾选 [`.github/pull_request_template.md`](.github/pull_request_template.md) 中 **Schema 与契约** 全部相关项。

`face.capture` 中 **`bbox` 占位与真值策略**：[platform/docs/BBOX-PAYLOAD-P0.md](platform/docs/BBOX-PAYLOAD-P0.md)（P0-bbox）。

## 工作区与发版（P0-01）

- 克隆与三仓布局：[workspace `docs/WORKSPACE-GIT.md`](../docs/WORKSPACE-GIT.md)。
- 里程碑发版核对：[workspace `docs/RELEASE-CHECKLIST-three-repos.md`](../docs/RELEASE-CHECKLIST-three-repos.md)。

## 执行 Backlog 与功能树

- 差距列表：[platform/docs/BACKLOG-RK3588-P0-P2.md](platform/docs/BACKLOG-RK3588-P0-P2.md)。
- 子任务拆解：[platform/docs/ISSUE-BREAKDOWN-RK3588-P0PLUS.md](platform/docs/ISSUE-BREAKDOWN-RK3588-P0PLUS.md)。
