# P0-06：`trackId`、HF 与 capture_golden 字段对照（关单 #7）

> **用途**：满足 [GitHub #7](https://github.com/hpd840321/InspireFace/issues/7)「实机/准实路样例 + golden 语义说明」；与 [edge-core/README](../../../face-engine-platform/edge-core/README.md) **trackId** 表、[`examples/capture_golden/golden_manifest.json`](../examples/capture_golden/golden_manifest.json) 一致。

## 1. 黄金集（策略层）

`golden_manifest.json` 中 `expectedCaptures[].trackId` 表示**同一物理目标在时间轴上的稳定跟踪 id**（Mock 示例取 `1`），用于**抓拍次数/帧间隔**验收，**不**要求与某一条生产 JSON 的字面值逐字节相同。

## 2. 实现层

| 构建 | `trackId` 来源 | 代码锚点 |
|------|----------------|----------|
| **`FEP_WITH_INSPIREFACE=OFF`（stub）** | 管道内按 `emitSeq`、路 `idx` 合成整数（`main.cpp`），保证出站 JSON 与抓拍 sidecar 同源 | [`main.cpp`](../../../face-engine-platform/edge-core/src/main.cpp)（`meta.trackId`）、[`capture_writer.cpp`](../../../face-engine-platform/edge-core/src/pipeline/capture_writer.cpp) |
| **`FEP_WITH_INSPIREFACE=ON`** | 送入 HF 前管道占位为 `0`；`HFExecuteFaceTrack` 后采用 **`faces.trackIds[0]`**（若存在） | [`inspireface_runner.cpp`](../../../face-engine-platform/edge-core/src/inspireface/inspireface_runner.cpp)（`HF_DETECT_MODE_LIGHT_TRACK`） |

## 3. 仓库内可复验样例（stub 多路）

| 产物 | 路径 |
|------|------|
| **单行 `face.capture`（已通过 Kit minimal）** | [`platform/docs/closeout-evidence/p0-06-stub-face-capture.json`](closeout-evidence/p0-06-stub-face-capture.json) |
| **复验命令** | `python3 platform/scripts/validate_pipeline_event.py platform/docs/closeout-evidence/p0-06-stub-face-capture.json`（期望 stdout 含 `OK:`） |
| **来源 batch** | 与 P0-04/P0-05 同源多路长跑 [`events-multistream-sample-local-20260404.jsonl`](../artifacts/p0-multistream/events-multistream-sample-local-20260404.jsonl) 首行对齐后落盘 |

## 4. 与 golden 的语义映射（关单摘录）

- **字段存在性**：出站 `face.capture` 必含整数 `trackId`，与 Schema / `capture_golden` 讨论维度一致。  
- **stub**：数值为**合成跟踪句柄**，与 golden 中示例 `1` **不要求相等**；验收点是「有稳定字段、与 sidecar 一致、minimal 校验通过」。  
- **HF**：数值为 **SDK 跟踪 id**；与 golden 的「同 clip 内稳定 id」**语义对齐**；数值是否等于 `1` 取决于 SDK 与场景。

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-08 | 初版：P0-06 关单对照 + 仓库内 stub 样例路径（#7）。 |
