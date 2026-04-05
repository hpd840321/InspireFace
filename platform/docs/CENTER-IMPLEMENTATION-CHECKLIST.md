# face-platform-center：P0-03 / P0-08 / P0-09 落地核对表

> 工作区根目录下应并列 **`face-platform-center/`**（可与本文档同级引用源码）；若仅远程评审则以 **中心仓 PR** 为准。契约脚本真源见 Kit：`platform/scripts/validate_pipeline_event.py`。

## P0-03-A：CI 禁止静默跳过契约校验

1. 在中心仓 GitHub **Variables**（或等价）配置 `INSPIREFACE_REPO`，指向含上述脚本的 InspireFace 根目录（clone/checkout 结果）。
2. 在运行校验的 job 前增加 guard：**变量为空或脚本不存在则 `exit 1`**，文案见 [CENTER-CI-INSPIREFACE-REQUIRED.md](CENTER-CI-INSPIREFACE-REQUIRED.md)  YAML 片段。
3. **关单**：在 [GitHub #4](https://github.com/hpd840321/InspireFace/issues/4) 贴 workflow 文件 PR + 一次「故意不设变量 job 失败」或文档说明。

## P0-08：ingest 稳定路径

1. 边侧 `httpSinkUrl` 指向中心 ingest（staging 亦可）。
2. 证明至少一条 `face.capture`（或约定类型）**持久化可查询**（SQL / API 响应片段，脱敏）。
3. **关单**：关联 [#9](https://github.com/hpd840321/InspireFace/issues/9)；Runbook [P0-HTTP-CENTER-SMOKE.md](runbooks/P0-HTTP-CENTER-SMOKE.md)。

## P0-09：eventId 幂等

1. 对同一 `eventId` **连续 POST** 两次相同 body（见 [P0-EVENTID-IDEMPOTENCY-SMOKE.md](runbooks/P0-EVENTID-IDEMPOTENCY-SMOKE.md)）。
2. 证明 DB **仅一条**业务行（或文档声明的等价语义）；若 HTTP+MQTT 双写，写明去重责任。
3. **关单**：关联 [#10](https://github.com/hpd840321/InspireFace/issues/10)；可附 center 集成测试或脚本日志。

## PR 描述模板（复制到中心仓）

```markdown
## RK3588 P0（center）

- [ ] P0-03 `INSPIREFACE_REPO` guard：未配则 fail
- [ ] P0-08 ingest 证据：DB/API（链 InspireFace #9）
- [ ] P0-09 双发幂等：SQL count / 测试 job（链 InspireFace #10）

Kit 校验：`$INSPIREFACE_REPO/platform/scripts/validate_pipeline_event.py`
```

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-03 | 初版：走查梳理与实现计划 — center 侧 PR 核对表。 |
