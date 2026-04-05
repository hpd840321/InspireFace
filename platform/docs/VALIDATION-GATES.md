# 事件校验门禁：minimal 与 JSON Schema（P0-05-C）

## 单一事实源（当前约定）

| 场景 | 使用工具 | 说明 |
|------|----------|------|
| **边侧 / ingest 流水线门禁**、PR 快速检查 | [scripts/validate_pipeline_event.py](../scripts/validate_pipeline_event.py) | **minimal 规则**：根字段；`face.capture`（含可选 `attributes`）/`face.match` / **`face.verify`** 的 payload 必填键；**不**深度校验 `stream.error` 的 payload 与 Schema `allOf` 分支逐字段一致。 |
| **全量契约回归**、发版前 | [scripts/validate_events.py](../scripts/validate_events.py)（若 CI 已接 `event.schema.json`） | 以 [schemas/event.schema.json](../schemas/event.schema.json) 为准。 |

若两条链路对同一文件结论不同，**以全量 Schema 为最终契约解释**，并提 Kit PR 收敛 `validate_pipeline_event.py` 或样例事件。

## stream.error

- minimal 校验器仅检查 `eventType` 在枚举内与根字段存在；**不**校验 `payload.code` / `payload.detail` 与 Schema 扩展是否一致。
- 产品中若以 `stream.error` 做 center 告警，建议在 CI 中 **增加** 针对该类型的 fixture 与 Schema 或 minimal 的显式断言（见 Backlog P1-03）。

## P0-05 门禁目录与 `stream.error`（走查执行计划）

做门限时必须在报告或 Issue 中**写明批次口径**，避免 minimal 与运维预期不一致：

| 批次类型 | 建议 | `stream.error` |
|----------|------|----------------|
| **仅 `face.capture`** | `validate_pipeline_event_dir.py` 仅扫描产出抓拍/算法的 JSONL 片段，或 grep 后再跑目录 | **不包含**；断流类事件另仓/另文件全量验 |
| **混合 JSONL**（`face.capture` + `stream.error` 同行） | 同上脚本每行均走 `validate_pipeline_event.py`；`stream.error` 仅过 **minimal**（根字段 + `eventType` 枚举），见上表「minimal」行 | **包含**；若需 payload 与 Schema `allOf` 逐字段一致，须对该行改用 `validate_events.py` 或扩充 minimal（Kit PR，走 P0-02） |

**单一事实源**：门禁失败的最终契约解释仍以 [schemas/event.schema.json](../schemas/event.schema.json) 为准；minimal 与全量结论分歧时开 Kit PR 收敛。

## 目录批跑

- [scripts/validate_pipeline_event_dir.py](../scripts/validate_pipeline_event_dir.py)：目录内每个 `*.json` 或 **按行** `.jsonl` 均执行与 `validate_pipeline_event.py` **相同的** `minimal_validate`（实现为 `importlib` 加载 `validate_pipeline_event.minimal_validate`，避免对大文件逐行 `subprocess`；**不**改变 minimal 规则）。
- **约定目录布局**：长跑证据可为 `artifacts/events/*.json` 单行文件，或一个 `events.jsonl`（每行一个完整 JSON 对象）。

## `VALIDATION_GATES` 摘要行（P0-05）

批跑结束后 **`validate_pipeline_event_dir.py` 向 stdout 打印一行且仅在该行汇总**（便于 CI / Issue 粘贴）：

```text
VALIDATION_GATES: status=PASS|FAIL minimal=validate_pipeline_event.py checked=N failures=M target=/path
```

- 各条 `FAIL …` 明细在 **stderr**。
- **首行**即可被 `grep '^VALIDATION_GATES:'` 采集；`status=PASS` 且进程退出码 **0** 表示本批次 minimal 门禁通过。
