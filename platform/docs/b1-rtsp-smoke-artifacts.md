# B.1 RTSP 解码冒烟 — 日志归档约定

## 板上位置

[`rtsp_decode_smoke.sh`](../scripts/rtsp_decode_smoke.sh) 将 ffmpeg 输出写入 **`/tmp/rtsp_decode_smoke.log`**。

## 拉取到开发机（归档 Sprint-1）

配置好 `platform/.env` 后：

```bash
set -a && source platform/.env && set +a
./platform/scripts/archive_b1_remote_log.sh
```

产物写入 **`platform/artifacts/b1/`**（目录已 gitignore，可随工单附件上传）。

## SLA 关联

将日志中的 **fps / drop / 持续秒数** 摘要写入 [`input-sources-sla.md`](input-sources-sla.md) 对应行的「实测 / 日期」列。

## P0-04（与 B.1 并列的板上归档根）

多路 `edge_core` ≥30min 长跑证据与 B.1 类似，默认落在**板端固定根目录**（便于 `scp` 与工单引用）：

| 用途 | 板上路径 |
|------|----------|
| 归档根 | `/home/pi/artifacts/p0-multistream/` |
| 配置 | `…/run/edge-core-p0-multistream.yaml`（或等价命名） |
| 运行态 `state.json` | `…/run/state.json` |
| 证据快照 / 时间窗 / `nohup` 日志 | `…/evidence/`（如 `state-snapshot-t0.json`、`state-snapshot-t30m.json`、`p0-04-run-window.txt`、`edge_core.log`） |

**登记真源**（起止 UTC、两路 `frameCount` 对比、无敏感片段）：[`input-sources-sla.md` — P0-04 多路长跑证据登记](input-sources-sla.md#p0-04-多路长跑证据登记)。

## P0-05（`events.jsonl` 与校验报告）

板上多路长跑产出的 `emitEventsPath`（通常为 `…/run/events.jsonl`）与 **`VALIDATION_GATES`** 报告路径的约定与 P0-04 **同一归档根**：`/home/pi/artifacts/p0-multistream/`（报告示例：`…/evidence/validate-report-board-YYYYMMDD.txt`）。**登记真源**：[input-sources-sla.md — P0-05](input-sources-sla.md#p0-05-出站事件-minimal-门禁100)。

**拉回开发机分析**：在 InspireFace 根执行 [`sync_p0_multistream_artifacts_from_board.sh`](../scripts/sync_p0_multistream_artifacts_from_board.sh)（需 `platform/.env`），产物落在 `platform/artifacts/p0-multistream/board-pull-<UTC>/`，与 Runbook [P0-MULTISTREAM-EVIDENCE — 从板端自动拉回证据](runbooks/P0-MULTISTREAM-EVIDENCE.md) 一致。
