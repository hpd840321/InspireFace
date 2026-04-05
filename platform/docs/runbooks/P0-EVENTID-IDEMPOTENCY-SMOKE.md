# P0-09：eventId 与中心幂等 Smoke

> 子任务：**P0-09-A**（集成测或脚本证据）、**P0-09-B**（HTTP+MQTT 双写时的去重责任，若有）。中心逻辑在 **face-platform-center** 仓落地；本 workspace 未检出时仅保留本 Runbook 与 [CENTER-CI-INSPIREFACE-REQUIRED.md](../CENTER-CI-INSPIREFACE-REQUIRED.md)。

## P0-09-A（关单证据）

- 双发探测步骤跑通，结果写入 PR 或 Issue #10 评论；或
- 自动化 job：`curl` 两次 + DB count 断言（center 仓 CI）。

## P0-09-B（双写）

若边侧同时配置 **HTTP ingest** 与 **MQTT**，须在架构文档中写明：**中心侧**以何种键去重、是否仅一路算业务真相（避免 P0-09 未绿时双通道放大重复）。

## 前置

- 边侧为出站事件配置 **`eventIdPrefix`**（或等价），保证每条事件带 **稳定且可复现** 的 `eventId`（双发探测时用同一 ID）。
- Schema 与中心 `INSERT OR IGNORE`（或等价）语义以 **当前 Kit `event.schema.json` 版本** 为准。

## 双发探测（示例）

1. 取一条已通过 `validate_pipeline_event.py` 的 JSON，记下 `eventId`。
2. 对 center ingest **连续 POST 两次** 相同 body（`curl` 或 `httpie`）。
3. **期望**：数据库中 **仅一条** 业务记录（或 center 文档声明的幂等行为）；无重复告警、无未处理异常。

```bash
# 示例（URL/Token 按环境替换）
curl -sS -X POST "$CENTER_INGEST_URL" -H 'Content-Type: application/json' -d @event.json
curl -sS -X POST "$CENTER_INGEST_URL" -H 'Content-Type: application/json' -d @event.json
```

4. 将结果（HTTP 码、DB count、时间）记入测试记录或 PR 描述。

## Kit 侧

双发探测可与 `event_publish_smoke`（若有）或边侧集成测试共用同一固件事件。

**一键台架**（center 已启动、`examples/events/face-capture-with-eventid.json`）：  
`bash InspireFace/platform/scripts/center_eventid_idempotency_smoke.sh`（`CENTER_BASE_URL` 可覆盖）。
