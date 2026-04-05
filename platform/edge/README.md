# 边侧流与抓拍引擎（B.2–B.5 对接范围）

本 InspireFace 主仓库 **不包含** 生产级 RTSP/环形缓冲/抓拍策略实现；本目录约定 **接口与依赖**，便于与板上既有工程（如 `~/face-engine-platform`）或自研二进制对接。

## 与功能树能力域对应

| 功能树 | 本目录 / B 段 |
|--------|----------------|
| **M2 / CA-Capture** | B.2～B.5（边侧流与抓拍引擎） |
| **M3a / CA-FaceAlgo** | B.4 接入 `HFExecuteFaceTrack`；NV12 见 `nv12-hf-stream-notes.md` |
| **M4 / CA-Output** | 事件契约（`event.schema.json`、`validate_pipeline_event.py`） |

完整树见 [`docs/FEATURE-TREE-RK3588-platform.md`](../docs/FEATURE-TREE-RK3588-platform.md)。

## 模块映射（修订版微计划）

| ID | 职责 | 实现位置建议 |
|----|------|----------------|
| B.2 | 环形缓冲与背压 | 边侧 C++；设计见 [`docs/ring-buffer-backpressure.md`](../docs/ring-buffer-backpressure.md) |
| B.3 | 抓拍策略（间隔/质量/track） | 边侧 C++；黄金集见 [`examples/capture_golden/`](../examples/capture_golden/) |
| B.4 | `HFExecuteFaceTrack` 接入 | 解码线程 → `HFImageStream` / NV12 见 [`docs/nv12-hf-stream-notes.md`](../docs/nv12-hf-stream-notes.md) |
| B.5 | 抓拍落盘 + sidecar | 布局见 [`docs/snapshot-metadata-layout.md`](../docs/snapshot-metadata-layout.md) |

## 事件契约

出站 JSON **必须** 通过 [`schemas/event.schema.json`](../schemas/event.schema.json) 校验：

```bash
python3 platform/scripts/validate_pipeline_event.py path/to/event.json
# 或边侧进程：echo '{"schemaVersion":"1.0.0",...}' | python3 platform/scripts/validate_pipeline_event.py
```

## SDK 边界

- 仅通过 **C API**（[`cpp/inspireface/c_api/inspireface.h`](../../cpp/inspireface/c_api/inspireface.h)）调用检测/特征/Hub。
- 与修订版计划一致：**实时链 C++**，管控 **Python/Go**。
