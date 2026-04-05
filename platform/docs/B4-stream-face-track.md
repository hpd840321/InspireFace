# B.4 — 真实流 + HFExecuteFaceTrack

## 目标

在 RTSP 或本地文件解出的帧上，调用 `HFExecuteFaceTrack`（及必要时的 `HFMultipleFacePipelineProcess`），输出 bbox / trackId（日志或简单 OSD）。

## 集成检查

- [ ] `HFImageStream` 与解码格式一致（参见 [nv12-hf-stream-notes.md](nv12-hf-stream-notes.md)）
- [ ] `HF_DETECT_MODE_VIDEO` 已启用（若用跟踪模式）
- [ ] 单路 session 生命周期与流一致，释放顺序符合 [inspireface.h](../../cpp/inspireface/c_api/inspireface.h) 约定

## 闭环 B.4

真实流上连续运行 ≥10 min，稳定输出跟踪信息，无 HERR 风暴。
