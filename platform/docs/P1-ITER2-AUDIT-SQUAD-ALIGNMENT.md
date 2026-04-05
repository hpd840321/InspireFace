# 迭代 2 — P1 Squad 与 AUDIT 映射（仓内执行登记）

> **用途**：将 [AUDIT-CODE-QUALITY-RK3588-CHAIN.md](AUDIT-CODE-QUALITY-RK3588-CHAIN.md) §3～§5 与 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md) 对齐，并记录**本轮已在仓库内落地的证据**（不等价于 GitHub Issue 关闭，关单仍须按 Backlog 验收句执行）。

## AUDIT → P1 Issue → 本轮动作

| AUDIT 锚点 | P1 / Issue | 本轮（2026-04-12）仓内状态 |
|------------|------------|----------------------------|
| §3.3 性能与背压（`memoryBudgetMb` 占位、P1-02） | [#12](https://github.com/hpd840321/InspireFace/issues/12) P1-02 | **未闭合**：仍为占位；下迭代优先队列化上界设计与实现。 |
| §3.5 安全（shell `curl`、P1-14） | [#24](https://github.com/hpd840321/InspireFace/issues/24) P1-14 | **未闭合**：`FEP_WITH_HTTP_CURL=OFF` 时仍走 CLI；建议板端交付强制 libcurl 或与 Runbook 脱敏一致。 |
| §3.8 中心 ingest / 幂等 | [#17](https://github.com/hpd840321/InspireFace/issues/17) P1-07 | **部分硬化**：HTTP POST **连接/整次请求超时** 已在 `edge-core` 配置化（`httpSinkConnectTimeoutMs` / `httpSinkRequestTimeoutMs`）；Runbook [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md) SLA 节已互链。完整 **#17 关单**仍含幂等双写、监控等 Backlog 句。 |
| `stream.error` 可观测（P1-03） | [#13](https://github.com/hpd840321/InspireFace/issues/13) P1-03 | **文档复核**：本仓 [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md) §「`stream.error` 可观测性」与 `forwardStreamErrorsToSink` 已描述默认行为；**#13 关单**仍依赖产品与中心侧对断流事件的消费约定。 |

## 下一迭代建议认领（仍属 P1）

1. **P1-02**：`memoryBudgetMb` 或队列深度 **运行时** enforce 的最小增量（与 §3.3 一致）。
2. **P1-03**：在台架开启 `forwardStreamErrorsToSink: true` 时，`GET /v1/events/recent?eventType=stream.error` 的证据归档（若产品需要中心可见断流）。

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-12 | 初版：迭代 2 AUDIT×Squad 表 + HTTP sink 超时硬化 + stream.error 文档复核。 |
