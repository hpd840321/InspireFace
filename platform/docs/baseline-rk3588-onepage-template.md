# A.4 — RK3588 单路视频基线（一页纸模板）

填好后的快照示例见 [baseline-rk3588-onepage-filled.md](baseline-rk3588-onepage-filled.md)（可随时覆盖更新）。

**板卡**: RK3588  
**镜像 / 内核**:  
**InspireFace 版本 / commit**:  
**构建选项**: `ISF_ENABLE_RKNN`, `ISF_RK_DEVICE_TYPE=RK3588`, `ISF_ENABLE_RGA=on|off`  

## 配置

| 参数 | 值 |
|------|-----|
| detectPixelLevel / preview size | |
| maxDetectNum | |
| HF_DETECT_MODE | VIDEO / ALWAYS_DETECT |
| 输入分辨率和 FPS | |

## 指标（单路）

| 指标 | 值 |
|------|-----|
| 解码 FPS | |
| 跟踪 + 管线 FPS | |
| CPU 占用 % | |
| NPU 占用（若可观测） | |
| 端到端延迟 ms（可选） | |

## 备注 / 风险

-  

## 闭环 A.4

本页在**摄像头或文件**连续跑通后填满，并附日志片段或监控截图。
