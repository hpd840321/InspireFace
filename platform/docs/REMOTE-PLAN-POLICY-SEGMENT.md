# Remote plan：Center 策略默认段与回滚（P1-15）

## 默认段样例

- YAML（可随 `platform/` 同步）：[`../plans/remote-plan-default-policies.v1.yaml`](../plans/remote-plan-default-policies.v1.yaml)
- Center 契约：`GET /v1/policies` 返回 `{ "policyKey": "default", "body": { ... } }`；`PUT /v1/policies` 的请求体为 **`body` 内的对象本身**（与 [`management-console` `centerApi.putPolicies`](../../../management-console/src/app/lib/centerApi.ts) 一致）。

## 拉取与对照（台架 / 板端）

编排入口：[`../scripts/remote_plan_smoke.sh`](../scripts/remote_plan_smoke.sh)。可选开启 **`RUN_REMOTE_POLICY_PULL=1`**，由 SSH 目标机对 **`CONTROL_PLANE_BASE_URL`**（默认 `http://127.0.0.1:8080`）执行 `GET /v1/policies`。若板端网络无法到达 Center，脚本会 **SKIP 并说明原因**，不将失败当作整段 smoke 通过（避免假绿）。

## 回滚（书面操作）

在修改策略前，保存当前 Center 上的文档：`GET /v1/policies` 的完整 JSON。回滚时，取出当时响应中的 **`body` 对象**，对其执行 **`PUT /v1/policies`**（请求体即为该对象，Content-Type `application/json`）。这与「覆盖写入」语义一致：用上一份已知良好的 `body` 再写回即可恢复，无需单独 DELETE API。

## 相关

- 编排背景与开关命名：[`P1-REMOTE-PLAN-POLICY-STEP.md`](P1-REMOTE-PLAN-POLICY-STEP.md)
