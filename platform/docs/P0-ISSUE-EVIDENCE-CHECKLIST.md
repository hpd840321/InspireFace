# P0 Issue 关单证据核对表（#2～#10）

> 配合 [WORK-PLAN-RK3588-NEXT.md](WORK-PLAN-RK3588-NEXT.md) 波次与 [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md)。**关闭 Issue 前**建议在评论中贴齐本表对应行。

## 校验报告首行声明（P0-05 必填）

每次将 `validate_pipeline_event_dir.py`（或等价）的 **stdout 存档**为报告文件时，**第一行**须写明本次门禁口径，并与 [VALIDATION-GATES.md](VALIDATION-GATES.md)「P0-05 门禁目录与 `stream.error`」表一致，例如：

```text
VALIDATION_GATES: batch=face_capture_only | stream.error=excluded | tool=validate_pipeline_event.py minimal
```

或：

```text
VALIDATION_GATES: batch=mixed_jsonl | stream.error=minimal_only | disagreements resolved per Schema
```

## 按 Issue

| Issue | Backlog | 评论中建议附带 |
|-------|---------|----------------|
| [#2](https://github.com/hpd840321/InspireFace/issues/2) | P0-01 | [RELEASE-CHECKLIST-three-repos.md](../../docs/RELEASE-CHECKLIST-three-repos.md)；[`closeout-evidence/m0-workspace-verify-20260404.log`](closeout-evidence/m0-workspace-verify-20260404.log)（`verify-workspace-layout.sh` + HEAD 快照） |
| [#3](https://github.com/hpd840321/InspireFace/issues/3) | P0-02 | Schema 相关 PR 链接；[CONTRIBUTING.md](../../CONTRIBUTING.md) 合并证据 |
| [#4](https://github.com/hpd840321/InspireFace/issues/4) | P0-03 | **face-platform-center** workflow PR；缺变量 job 红的 Actions 链接 |
| [#5](https://github.com/hpd840321/InspireFace/issues/5) | P0-04 | ≥30min 日志/`state.json` 路径；[input-sources-sla.md](input-sources-sla.md) 或 Runbook 引用 |
| [#6](https://github.com/hpd840321/InspireFace/issues/6) | P0-05 | 目录校验 **退出码 0** + 报告文件；**首行**为上一节声明 |
| [#7](https://github.com/hpd840321/InspireFace/issues/7) | P0-06 | [P0-06-TRACKID-GOLDEN-ALIGNMENT.md](P0-06-TRACKID-GOLDEN-ALIGNMENT.md)；[`closeout-evidence/p0-06-stub-face-capture.json`](closeout-evidence/p0-06-stub-face-capture.json) |
| [#8](https://github.com/hpd840321/InspireFace/issues/8) | P0-07 | [EDGE-M3A-BASELINE.md](../../../face-engine-platform/docs/EDGE-M3A-BASELINE.md) stub 节 + [input-sources-sla P0-04](input-sources-sla.md#p0-04-多路长跑证据登记) |
| [#9](https://github.com/hpd840321/InspireFace/issues/9) | P0-08 | [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md)；[`center_http_smoke.py`](../scripts/center_http_smoke.py)；[`closeout-evidence/p0-08-center-http-smoke-20260408.log`](closeout-evidence/p0-08-center-http-smoke-20260408.log) |
| [#10](https://github.com/hpd840321/InspireFace/issues/10) | P0-09 | [P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md)；[`closeout-evidence/p0-09-pytest-idempotency-20260408.log`](closeout-evidence/p0-09-pytest-idempotency-20260408.log)（`test_ingest_idempotent_event_id`）；或 center CI 绿 |

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：走查梳理与实现计划 — P0 证据波次与 VALIDATION_GATES 报告首行规范。 |
| 2026-04-08 | #7～#9：链至 `closeout-evidence/`、`center_http_smoke.py`、EDGE-M3A stub 节。 |
