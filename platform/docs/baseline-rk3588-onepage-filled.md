# A.4 — RK3588 单路基线（已填快照 · NanoPC-T6）

**板卡**: FriendlyElec NanoPC-T6（RK3588，aarch64）  
**内核**: 6.1.118（示例环境，以实机 `uname -r` 为准）  
**InspireFace**: Python 绑定 Community Edition **v1.2.3**（动态库 BuildID `5ced10939bf37c453ba1156b9de89391df16ab3a`）  
**模型包**: `Gundam_RK3588-t4`（`face-engine-platform/models/pack/Gundam_RK3588`）  
**构建选项（预编译 wheel）**: 后端 **RKNN(RKNPU)**；图像后端可先切 **CPU** 规避小图 RGA stride 对齐问题（见 `a2_featurehub_image_smoke.py`）  

## 配置（与 A.2 冒烟一致）

| 参数 | 值 |
|------|-----|
| detectPixelLevel / preview size | 320 |
| maxDetectNum | 5 |
| HF_DETECT_MODE | ALWAYS_DETECT |
| 输入 | 本地 JPG 缩略图（多脸）；连续视频流待填 |

## 指标（A.2 单图烟测 · 非满负荷 FPS）

| 指标 | 值 |
|------|-----|
| A.2  wall 时间（目测量级） | 约 4–8 s（含加载 pack / 首帧推理） |
| 检出人脸数（样图） | 3 |
| 特征维度 | 512 |
| 1:1 检索置信度（同图） | 1.0 |
| 解码 FPS（单路 RTSP） | 见 B.1 `rtsp_decode_smoke.sh` / `/tmp/rtsp_decode_smoke.log` |
| 跟踪 + 管线 FPS | 待视频流基线下填 |
| CPU / NPU 占用 | 待 `top`/`sudo cat /sys/kernel/debug/rknpu/load` 等采集 |

## 备注 / 风险

- 默认日志会出现 **RGA** 与 **GeneralImageProcessor::SetAlignedWidth** 提示；冒烟脚本已 `switch_image_processing_backend(CPU)`。  
- FeatureHub 烟测使用 `HF_PK_MANUAL_INPUT` + 自定义 id `90001`。  

## 闭环 A.4

- **静态图 + Hub**：已通过 `a2_featurehub_image_smoke.py`。  
- **连续视频单路**：需在本表补「解码 FPS / 算法 FPS」并附一段日志；可配合 `DEVICE_RTSP_URL` 跑 B.1；执行项见 [`sprint2-baseline-checklist.md`](sprint2-baseline-checklist.md)。  

## Sprint-2 追踪（修订版计划）

| 条目 | 状态 |
|------|------|
| A.4 连续流指标 | 待填（依赖 B.1 + 边侧跟踪循环） |
| A.3 NV12 表 | 见 `nv12-hf-stream-notes.md` 结论表 |
| A.5 Session 策略 | 已写入默认推荐：独立 Session / 进程 |
| A.6 RGA | 见 `rga-benchmark-template.md` |

*本文件为快照，正式版请以 `baseline-rk3588-onepage-template.md` 誊写并评审。*
