## 摘要

<!-- 简述变更 -->

## 变更类型

- [ ] **Schema / 契约**（`platform/schemas/`、校验脚本、示例 JSON）
- [ ] 仅文档 / 脚本 / CI
- [ ] SDK / cpp / Python（不涉及契约）
- [ ] 其他

## Schema 与契约（P0-02）

若修改 **`platform/schemas/event.schema.json`** 或与被仓外显引用的契约等价的文件：

- [ ] 已在本 PR **内** 更新 `platform/scripts/validate_events.py` / `validate_pipeline_event.py`（若适用）与相关示例
- [ ] 已计划或已执行 **Kit tag**，且 **face-engine-platform / face-platform-center** 将 **bump pin**（禁止边侧长期手抄 Schema 与主仓漂移）
- [ ] 已在发布说明或相关工作项中写明 **破坏性** 与迁移步骤（若有）

## 自检

- [ ] `python3 platform/scripts/validate_events.py`（或 CI 等价步骤）通过
- [ ] 与 [BACKLOG-RK3588-P0-P2.md](platform/docs/BACKLOG-RK3588-P0-P2.md) / [§9 功能树](platform/docs/FEATURE-TREE-RK3588-platform.md) 无未声明矛盾
