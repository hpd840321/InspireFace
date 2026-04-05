# P0 收口后的 P1 功能路线图（走查缺口映射）

> **单一事实源**：[BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) §「P1 — 生产硬化…」。  
> **Schema 变更**：一律 **先 Kit PR**（[CONTRIBUTING.md](../../CONTRIBUTING.md)），禁止边侧/中心手抄 [event.schema.json](../schemas/event.schema.json)。

## 与走查缺口的对应

| 走查缺口 | Backlog ID | 说明 |
|----------|------------|------|
| `bbox` 真值 | P1-04 协同 + 或 Kit Schema | 见 [BBOX-PAYLOAD-P0.md](BBOX-PAYLOAD-P0.md) |
| `GlobalInferThrottle` 全局互斥 | 与 P1-02 背压/队列、`maxTotalFps` 叙事一起评审 | 令牌桶 / 分路限额；见链式审核 |
| 硬解 MPP / GStreamer | P1-01 | `IFrameSource` |
| 进程内 MQTT、弱化 shell | P1-06 | 替代 `mosquitto_pub` |
| `stream.error` 字段与韧性文档 | P1-03 | Kit schema 若扩展先 PR |
| Golden CI | P1-04 | 依赖 P0-06 字段稳定 |
| ARM CI / 板端 nightly | P1-05 | 可选 |
| SDK 容量文档 | P1-11 | 公开 Session/并发/内存 |
| 中心 QoS 最小汇聚 | P1-12 | Schema/指标 |
| ingest 认证 | P1-13 | 威胁模型 |
| RTSP 凭据脱敏 | P1-14 | 与 M6 一致 |
| remote_plan_smoke 策略步 | P1-15 | C2-C4 |

## 推荐实施顺序（首 Sprint，代码 / 契约优先）

> 可与 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md) 并行调整；下列顺序突出 **边侧可编译交付** 与 **Kit 契约先行**。

| 顺序 | ID | 侧重点 |
|------|-----|--------|
| 1 | **P1-01** | 硬解 MPP/GStreamer 接 `IFrameSource`，降低 M1 CPU（边侧） |
| 2 | **P1-02** | 有界队列 / `memoryBudgetMb` 落实或删除占位，配合多路压测（边侧） |
| 3 | **P1-14** | RTSP 凭据与日志脱敏（边侧 + 审计） |
| 4 | **P1-06** | 进程内 MQTT，弱化 shell（边侧） |
| 5 | **P1-03** | `stream.error` 与韧性文档/Schema 对齐（**先 Kit PR**） |
| 6 | **P1-04** | Golden CI（Kit 或边侧 workflow） |
| 7 | **P1-08～09** | 策略缓存与弱网 spool（边侧 + 文档） |
| 8 | **P1-10、P1-13、P1-12、P1-11、P1-05、P1-07、P1-15** | 按各 squad 人力与依赖插入后续 Sprint |

**bbox 真值**：P0 文档闭环后，以 Kit Schema + [BBOX-PAYLOAD-P0.md](BBOX-PAYLOAD-P0.md) 为准进入实现，通常与 P1-04 同一时段。

## 执行建议

1. P0 **全部**关单后再开 P1 Milestone（或按 [ISSUE-SQUADS-P1.md](ISSUE-SQUADS-P1.md) squad 并行）；入口追踪：[RK3588-P0-TRIREPO-CLOSEOUT.md](RK3588-P0-TRIREPO-CLOSEOUT.md)。  
2. 每条 P1 Issue 描述中引用 **本表行** + 功能树 **M1～M6** 对应域。  
3. 涉及契约字段的边侧改动：**pin 到 Kit tag** 后 bump。

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：走查梳理与实现计划 — P1 与缺口映射。 |
| 2026-04-03 | 三仓走查收口计划：增加首 Sprint 推荐顺序表；链 P0 追踪。 |
