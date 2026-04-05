# B.6 — 事件输出与 Schema 校验

## 流程

抓拍/比对完成后，构造根对象并通过消息总线或文件流水输出；必须符合 `platform/schemas/event.schema.json`。

## 本地校验

```bash
python3 platform/scripts/validate_events.py platform/examples/events/*.json
# 或传入边侧生成的单行 JSON 文件
```

CI 可将该步骤作为门禁。

## 闭环 B.6

- `validate_events.py` 对 **示例 + 实机生成样例** 均 exit 0
- 消费方（管控/大数据）已确认字段含义
