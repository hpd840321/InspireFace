# D.3 — 模型 Pack 版本校验失败路径

## 要求

- 启动时读取 **期望 pack 校验和 / 版本号**（配置文件或编译期嵌入）。
- 调用 `HFLaunchInspireFace` 后若与期望不符，或文件缺失：**拒绝进入业务** 并打印明确错误（含路径与期望版本）。

## 负向测试

1. 将错误路径或损坏 pack 传入。
2. 预期：**非 0 退出码** / 健康检查失败；**不应** 进入拉流。

## 仓库内占位脚本

[`scripts/pack_version_guard_stub.sh`](../scripts/pack_version_guard_stub.sh)：在边侧启动脚本中于 `HFLaunchInspireFace` 之前探测 pack **文件**是否存在。`remote_plan_smoke` 在 `RUN_REMOTE_PACK_STUB=1` 时优先导出 **`DEVICE_INSPIREFACE_PACK_FILE`**，否则 `DEVICE_INSPIREFACE_PACK`（二者均须为实机上已存在的**文件**路径；与 A.2 常用目录型 pack 分离，见 [`.env.example`](../.env.example)）。

## 闭环 D.3

记录一次故意失败日志样例到运维 KB。
