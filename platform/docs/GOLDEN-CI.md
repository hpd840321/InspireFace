# Golden / 示例事件 CI（P1-04 基底）

## 已存在

- **契约校验**：[`../../.github/workflows/platform_examples_validate.yml`](../../.github/workflows/platform_examples_validate.yml) 对 `platform/examples/events/*.json` 运行 `validate_pipeline_event.py`。
- **manifest**：`examples/capture_golden/golden_manifest.json` 描述 **策略级** 期望（帧/ trackId）；与真实 clip 对比需在边侧实现策略引擎后扩展。

## 后续（全量 P1-04）

- 在边侧或 Kit CI 增加一步：对固定抓拍目录 + sidecar 与 manifest **容差对比**（容差规则写入脚本注释或 md）。
- 与 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) P1-04 验收对齐。
