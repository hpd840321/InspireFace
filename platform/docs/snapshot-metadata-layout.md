# B.5 — 抓拍落盘与 sidecar 元数据

## 目录建议

```
/var/lib/face/captures/YYYY/MM/DD/
  {sourceId}_{unixSec}_{trackId}.jpg
  {sourceId}_{unixSec}_{trackId}.json   # sidecar
```

## sidecar JSON（可与平台事件区分：偏存储）

最小字段：

- `sourceId`, `unixSec`, `trackId`
- `bbox`: { x1, y1, x2, y2 }
- `quality`（若有）
- `imagePath`（与 jpg 相对或绝对路径）

## 闭环 B.5

抓拍张数与 B.3 规则预期一致；sidecar 可被 `jq` 解析；与 [event.schema.json](../schemas/event.schema.json) 中 `face.capture` 可互相映射。
