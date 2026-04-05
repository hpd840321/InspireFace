# P0-08：HTTP 出站与 center 联调 Runbook

> 子任务：**P0-08-A**（联调证据）、**P0-08-B**（SLA 文档）。**face-platform-center** 若不在本 workspace，请在中心仓开 PR/Issue 完成 ingest 侧验证，本页填回看链接。

## P0-08-A（验收）

1. 按下方「边侧 / 中心」执行，**DB 可查询**一条与 Backlog 一致的 `face.capture`（或团队约定类型）。
2. 在 [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](../ISSUE-BREAKDOWN-RK3588-P0PLUS.md) 或 GitHub #9 评论中贴：配置片段、`httpSinkUrl`（脱敏）、SQL/API 截图说明、时间窗。

## P0-08-B（SLA / 运维）

将以下写入功能树 M4 段落或运维 Wiki（与矩阵「下一动作」一致）：

- 超时（connect / 整体请求）
- `httpSinkMaxRetries`、`httpSinkRetryBaseMs` 含义与上限
- TLS / 证书更新责任
- 失败是否告警、是否降级仅写 `emitEventsPath`

## 边侧

1. 在 `edge-core` 配置 `httpSinkUrl` 指向 **center ingest**（或 staging 等价路径）。
2. 配置 `httpSinkMaxRetries` / `httpSinkRetryBaseMs` 与生产策略一致；TLS 若启用，确认板端 CA。
3. 多路场景下确认 **每路** `sourceId` 在 JSON 中可区分。
4. **Ingest API Key**：若 Center 配置了 `FACE_CENTER_INGEST_API_KEY`，边侧须设置同名密钥于 **`httpSinkApiKey`**（出站头 **`X-Api-Key`**，与 `face-engine-platform/edge-core/src/sink/http_sink.cpp` 一致）。**不要**把生产密钥写进 Git；示例仅保留注释键名。

## 中心

1. 启动 ingest 服务，确认 **无 5xx** 持续风暴；必要时抓包或代理日志。
2. **验收**：至少一条 `face.capture`（或团队约定 eventType）在中心 **持久化** 中可查询（SQLite/DB SQL 或 API）。并列 workspace 时可直接：`curl -sS "http://127.0.0.1:9090/v1/events/recent?eventType=face.capture&limit=5"`（端口以实际为准）。

## Runbook 一步（本机/台架）

1. 启动 center（`INSPIREFACE_REPO` 指向 Kit 根），默认 `http://127.0.0.1:9090`。
2. 执行 Kit 脚本：  
   - **首选（curl）**：`bash InspireFace/platform/scripts/center_http_smoke.sh`  
   - **curl 不可用 / SSL 异常**：`python3 InspireFace/platform/scripts/center_http_smoke.py`（stdlib，语义一致）  
   - 环境变量：`CENTER_BASE_URL`、`CENTER_INGEST_URL`、`CENTER_SMOKE_SAMPLE`（可选覆盖）。
3. **与边侧 HttpSink 对齐**：`edge_core` HttpSink 使用 **`Content-Type: application/json` + POST body = 出站事件 JSON**（见 `face-engine-platform/edge-core/src/sink/http_sink.cpp`），与本步骤 POST 形态一致。若启用 ingest 密钥，边侧另发 **`X-Api-Key`**（`httpSinkApiKey`）；冒烟脚本侧用环境变量或 `curl -H` 对齐中心校验。
4. **关单证据（#9）**：stdout 可存档为 [`platform/docs/closeout-evidence/p0-08-center-http-smoke-20260408.log`](../closeout-evidence/p0-08-center-http-smoke-20260408.log)；或在 Issue 贴 `GET …/v1/events/recent?eventType=face.capture` JSON 片段。
5. 亦可用 [webhook_sink_validate.py](../../scripts/webhook_sink_validate.py) 先验证 JSON 形态，再切生产 ingest URL。

## SLA

将超时、重试、失败告警写入运维文档（与功能树 M4 一致）。

**边侧实现（迭代 2 / P1-07 相关）**：`edge_core` 对 `httpSinkUrl` 的 POST 已支持可配置超时（默认 **连接 5000 ms**、**整次请求 30000 ms**），键名 `httpSinkConnectTimeoutMs`、`httpSinkRequestTimeoutMs`（见 `face-engine-platform/run/config/edge-core.yaml`）；libcurl 与 **无 libcurl** 的 `curl` CLI 路径均会施加 `--connect-timeout` / `--max-time`（秒级向上取整）。

## `stream.error` 可观测性（OUT-01/02，产品默认）

- **默认** `forwardStreamErrorsToSink: false`（见 `face-engine-platform/run/config/edge-core.yaml`）：`stream.error` **仅**写入 `emitEventsPath`（若配置）；中心只拉 HTTP ingest **不会**收到断流事件。
- **需要中心可见断流时**：边侧置 `forwardStreamErrorsToSink: true`，并在本 Issue [#9](https://github.com/hpd840321/InspireFace/issues/9) 或运维 Wiki 说明环境差异；语义见 [face-engine-platform/edge-core/README.md](../../../../face-engine-platform/edge-core/README.md)。
- **中心侧举证（P1-03）**：与 `face.capture` 相同端口上，可查 `curl -sS "http://127.0.0.1:9090/v1/events/recent?eventType=stream.error&limit=5"`（返回 `items[].eventType` 均为 `stream.error`）。自动化：`face-platform-center/tests/test_center_read.py` 中 `test_stream_error_recent_event_type_filter`。
