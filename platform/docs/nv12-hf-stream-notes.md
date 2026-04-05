# A.3 — NV12 / YUV 与 HFCreateImageStream / BGR 对齐说明

## SDK 行为

C API 在 [`cpp/inspireface/c_api/inspireface.cc`](../../cpp/inspireface/c_api/inspireface.cc) 中根据 `HFImageData.format` 设置 `SetDataFormat`，例如：

- `HF_STREAM_YUV_NV12` → `inspirecv::NV12`
- `HF_STREAM_YUV_NV21` → `inspirecv::NV21`
- `HF_STREAM_BGR` → `inspirecv::BGR`

缓冲区通过 `SetDataBuffer(data, height, width)` 绑定。

## 对齐方法（闭环 A.3）

1. 准备 **同一场景、同一帧** 的两份内存：  
   - 解码器输出的 **NV12**（无缩放）  
   - 可选：经 CPU 转 **BGR**（OpenCV `cvtColor`，仅作对照）
2. 分别创建 `HFImageStream`，执行 `HFExecuteFaceTrack`，比较：  
   - `detectedNum`  
   - 人脸框 IoU（或中心点偏差）  
3. 将 **允许偏差** 写入本页「结论」表。

## 结论表（在板端实测后填写）

| 项 | BGR | NV12 | 差异说明 |
|----|-----|------|----------|
| detectedNum | _Sprint-2 填_ | _Sprint-2 填_ | 须同一帧、同缩放策略 |
| 框 IoU / 偏差 | _Sprint-2 填_ | _Sprint-2 填_ | 建议 IoU≥0.95 视为等价 |
| 备注 | `a2`/缩略图路径已优先 **CPU 后端** 规避 RGA stride | NV12 注意 decoder `linesize` 与紧密缓冲 | 见 [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md) |

**Sprint-2 默认假设（未实测前）**：在 stride 正确对齐时，BGR 与 NV12 的 `detectedNum` 应一致；若不一致，优先排查 **stride/对齐** 而非算法差异。

## 实施提示

- 硬解码 NV12 的 stride/对齐可能与理论 `width*height*1.5` 不同，需按解码器 `linesize` 传入或先拷贝到紧密缓冲。
- 开启 `ISF_ENABLE_RGA` 时，对齐要求见 SDK 内 RGA 路径文档。
