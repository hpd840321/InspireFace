# P1-07：edge-core HTTP Sink（Center ingest）重试与抖动

> **范围**：`face-engine-platform/edge-core` 出站 `httpSinkUrl` POST；**不**修改 center 服务。  
> **目的**：在瞬时网络/Center 过载时自动重试，并用 **抖动** 降低多路 edge 同时唤醒的雷鸣效应。

## 为何可以安全重试

边侧事件携带稳定 **`eventId`**（及中心侧幂等语义）时，同一 body 的重复 POST 不应产生重复业务记录。验收与双发探测见：

- **[P0-EVENTID-IDEMPOTENCY-SMOKE.md](./P0-EVENTID-IDEMPOTENCY-SMOKE.md)**（双发 / `INSERT OR IGNORE` 等价语义）

若未满足幂等前提，请勿依赖重试掩盖重复写入风险。

## 默认策略摘要（与实现对齐）

| 项 | 默认 / 说明 |
|----|----------------|
| **最大尝试次数** | `httpSinkMaxRetries + 1`（配置项 `httpSinkMaxRetries`，默认 **3** → **4** 次尝试） |
| **初始退避基数** | `httpSinkRetryBaseMs`（默认 **500** ms），每次可重试失败后 **×2**，上限 **30s** |
| **抖动** | 每次睡眠额外加 **U(0, 250)** ms（含端点）；API 形参 `jitterMaxMs` 默认 **250**，置 **0** 可关闭抖动 |
| **单次请求超时** | `httpSinkConnectTimeoutMs` / `httpSinkRequestTimeoutMs`（与单次 `httpPostJson` 一致，不因重试而放大单次 perform 上限） |

## 何时重试

- **libcurl 路径**：实现内 **白名单** 的瞬时 `CURLE_*`（连接/超时/收发等）；**非** URL 格式、协议类错误。
- **HTTP 状态码**：仅 **429、502、503、504**。
- **其他 4xx**（除 429）与 **其他 5xx**（如 500）：**不重试**，首次得到响应即失败返回。

## `curl` CLI 回退（未链 libcurl 构建）

- POST 使用 `-w '%{http_code}'` 解析状态码，**尽量**与 libcurl 路径的 HTTP 重试策略一致。
- **限制**：进程退出码无法与 libcurl 错误一一对应；部分非 0 退出会被视为可重试。详见上文链接的运行说明与代码注释。

## 相关

- HTTP 出站冒烟：[P0-HTTP-CENTER-SMOKE.md](./P0-HTTP-CENTER-SMOKE.md)
- 生产级长稳与断连验收清单（It-24）：[`face-engine-platform/docs/HTTP-SINK-PRODUCTION-CHECKLIST.md`](../../../../face-engine-platform/docs/HTTP-SINK-PRODUCTION-CHECKLIST.md)
