# 决策 01 — Contracts 锁定与工作区 Git 策略

**状态**：已采纳（2026-04）  
**范围**：`workspace_craftlabs_inspireface` **四** 产品仓（含 **management-console**）与 InspireFace Kit 契约版本对齐；管理台消费事件契约但不复制 Schema 真源。

## Contracts 真源

- Schema：`platform/schemas/event.schema.json`
- 事件门禁：`platform/scripts/validate_pipeline_event.py`
- 管控开发期：`platform/api/control-plane-stub.yaml`

**禁止**：在边侧/中心仓库中长期手写第二份 Schema；变更须 **先合并 InspireFace `platform/` PR**，再打 tag，再 bump 边侧/中心依赖（子模块 SHA 或 `INSPIREFACE_REPO` / `INSPIREFACE_TAG`）。

## 二选一（团队须坚持其一并写入 CI）

1. **Submodule**：`face-engine-platform`（与/或 center）将 InspireFace 以 submodule 固定到 **tag 提交**。
2. **CI checkout**：流水线 `git checkout InspireFace@vX.Y.Z`，将 `platform/schemas` 与校验脚本路径注入 `INSPIREFACE_REPO`。

## 发版 bundle

对外里程碑发布时，记录 **四** 份 **commit**（或 tag）：InspireFace、face-engine-platform、face-platform-center、**management-console**，便于审计与回滚。

**Center HTTP（v1.0 工作区）**：`face-platform-center` **已移除** devices 注册类路径（**无** `POST /v1/devices/register`、**无** **`/v1/devices*`**）；设备/输入源维度以 **`POST /v1/events/ingest`** 载荷 **`source_id`** 为准，见 [`docs/MANAGEMENT-PLATFORM-AS-BUILT.md`](../../../docs/MANAGEMENT-PLATFORM-AS-BUILT.md) §1.3。

## 参考

- 工作区说明：仓库根 `docs/WORKSPACE-GIT.md`（与 InspireFace 并列时路径为 `../../../docs/WORKSPACE-GIT.md`）。
- 实现策略：`docs/IN-REPO-IMPLEMENTATION-STRATEGY-RK3588.md`
