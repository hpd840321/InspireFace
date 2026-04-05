# `face.capture` bbox 字段（P0-bbox 占位约定）

## 现状

- **边侧** [`face-engine-platform/edge-core/src/events/event_json.cpp`](../../../face-engine-platform/edge-core/src/events/event_json.cpp) 在 `buildFaceCaptureEventJson` 中对 `payload.bbox` 写入**固定常量**（占位），**非**检测管线输出的几何框。
- **Schema** [`schemas/event.schema.json`](../schemas/event.schema.json) 仍允许 `bbox` 对象（`x1,y1,x2,y2`）；占位值**通过**校验，但**审计含义≠生产人脸框**。

## P0 收口策略（二选一或组合）

1. **文档占位闭环（最低）**：本文件 + [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md) **P0-bbox** 行关单；对外材料写明「bbox 待真值」。
2. **真值接线（推荐中长期）**：从 `HFExecuteFaceTrack` / 检测管线取框，经 Kit **Schema + `validate_pipeline_event.py`** 收敛后改 `event_json.cpp`（须 **P0-02** 先 Kit PR，禁止边侧手抄 Schema）。
3. **Schema 标注（可选）**：若产品接受「可缺省 bbox」，可在 Kit 发 PR 将 `bbox` 改为非必填并更新样例；仍须边侧与中心同步 bump。

## 验收

- 走查 / 审计可追溯至本说明与源码注释；关单时链 GitHub Issue 或 PR。
