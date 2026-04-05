# remote_plan_smoke：策略拉取步骤扩展（P1-15）

## 目标

在 [scripts/remote_plan_smoke.sh](../scripts/remote_plan_smoke.sh) 编排中，增加可选一步：边侧或台架 **拉取 Center 策略** 并（人工）与 [C2-C4-control-plane.md](C2-C4-control-plane.md) 字段对齐。

## 开关与默认段

- **`RUN_REMOTE_POLICY_PULL=1`**：在 SSH 目标机上对 **`CONTROL_PLANE_BASE_URL`**（默认 `http://127.0.0.1:8080`）请求 `GET /v1/policies`；不可达则 **SKIP**（不误报绿）。详见 [REMOTE-PLAN-POLICY-SEGMENT.md](REMOTE-PLAN-POLICY-SEGMENT.md)。
- 默认策略段样例与回滚说明：[REMOTE-PLAN-POLICY-SEGMENT.md](REMOTE-PLAN-POLICY-SEGMENT.md)、[`../plans/remote-plan-default-policies.v1.yaml`](../plans/remote-plan-default-policies.v1.yaml)。

## 可选增强（未强制）

1. 将响应 JSON 与边侧 `edge-core` 本地配置 **diff 清单** 写入日志或归档目录。
2. 在 [MICROPLAN-STATUS.md](MICROPLAN-STATUS.md) 「远程一键顺序」中追加序号（若仍维护该表）。
