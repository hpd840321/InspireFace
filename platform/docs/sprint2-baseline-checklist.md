# Sprint-2 — 视频与算法基线检查清单（修订版计划）

本清单对应「沟通记录修订版」**Sprint-2**。完成后将数字同步到 [`baseline-rk3588-onepage-template.md`](baseline-rk3588-onepage-template.md) 或更新 [`baseline-rk3588-onepage-filled.md`](baseline-rk3588-onepage-filled.md)。

**P0-06-C（实机 + golden）关单时请在 [GitHub #7](https://github.com/hpd840321/InspireFace/issues/7) 评论贴**：[`P0-06-TRACKID-GOLDEN-ALIGNMENT.md`](P0-06-TRACKID-GOLDEN-ALIGNMENT.md) 与 [`closeout-evidence/p0-06-stub-face-capture.json`](closeout-evidence/p0-06-stub-face-capture.json) 复验命令；并对照 [`examples/capture_golden`](../examples/capture_golden) 字段语义说明。

## A.4 连续流

- [x] 固定输入：`DEVICE_RTSP_URL` 或本地循环文件；记录 URL / 文件路径 — **参见** [input-sources-sla.md — P0-04](input-sources-sla.md#p0-04-多路长跑证据登记)（双路 MP4 文件 URL，2026-04-04）
- [x] 解码：ffprobe 或 B.1 日志中的 **fps**、**丢包/断开** 摘要 — **参见** 同上 `edge_core.log` / `p0-04-run-window.txt`；汇总见 [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) stub 节
- [ ] 算法：单路 `HFExecuteFaceTrack` **平均 FPS**、CPU%、NPU（若可观测）— **详表与登记口径见** [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) **§ P0-07 — HF / `WITH_INSPIREFACE=ON`**（当前 HF 性能格为 **未测+原因+登记日**，与 workspace EXECUTION 一致）
- [x] 将结果填入基线表「指标（单路）」— **stub 路径已填** [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md)；**HF 数值以 edge 仓上表为真源**，本清单不重复填数，避免双份矛盾

## A.3 NV12 vs BGR

- [ ] 按 [`nv12-hf-stream-notes.md`](nv12-hf-stream-notes.md) 同一帧双路径
- [ ] 结论表填 **detectedNum / IoU 或偏差**

## A.5 多线程

- [ ] 跑通或引用 [`sample_cpp_multithreading`](../../cpp/sample/api/sample_cpp_multithreading.cpp) 思路
- [ ] 在 [`session-multithreading.md`](session-multithreading.md) 写明 **推荐 Session 模型** 与压测时长

## A.6 RGA（可选）

- [ ] 同场景 CPU 图像后端 vs RGA **预处理耗时** 两行数据写入 [`rga-benchmark-template.md`](rga-benchmark-template.md)
