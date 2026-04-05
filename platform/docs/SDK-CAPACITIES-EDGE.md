# SDK / edge_core 容量与并发（P1-11 草案）

> 真源仍以 InspireFace 官方 SDK 文档为准；本页为 **边侧集成** 可测试边界，便于矩阵 M3a 引用。

## Session 与线程

- **当前 `edge_core` 实现**：`WITH_INSPIREFACE` 路径在 `hfCaptureJson` 内 **每帧** `HFLaunch` / `HFCreateSession` / `HFTerminate`（偏重）；生产应演进为 **每线程单 Session 长生命周期**（待 Backlog）。
- **线程模型**：多路时为 **一路一线程**；共享 `GlobalInferThrottle`（`maxTotalFps`）。

## 并发与队列

| 机制 | 配置键 | 说明 |
|------|--------|------|
| 解码后环形缓冲 | `ringBufferFrames`、`ringBufferPolicy` | 背压与丢帧策略；多路可 per-stream 覆盖 |
| 全局限流 | `maxTotalFps` | 多路共享近似 FPS 上限 |
| 内存预算 | `memoryBudgetMb` | 当前 **日志提示**；强制上界待实现（P1-02） |

## 内存峰值

- 与路数、解码分辨率（`decodeWidth`×`decodeHeight`×3）、`ringBufferFrames` 线性相关；板端实测填入 [input-sources-sla.md](input-sources-sla.md)。

## 修订

| 日期 | 摘要 |
|------|------|
| 2026-04-04 | 初版：与 edge `EdgeConfig` 对齐的集成侧说明。 |
