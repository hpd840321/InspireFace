# 板端 MQTT 关单取证 — 目录占位模板（P1-06 / It-25）

本页给出**归档到工作区聚合根**时的元数据与文件命名占位；**不要**将含密钥的完整配置或大体积日志提交进 Git。完整检查项与 `closeout-evidence/mqtt-board-YYYYMMDD/` 约定见工作区 [`docs/runbooks/IT-25-MQTT-BOARD-EVIDENCE.md`](../../../../docs/runbooks/IT-25-MQTT-BOARD-EVIDENCE.md)；演示步骤见 [`face-engine-platform/docs/P1-06-MQTT-RUNBOOK.md`](../../../../face-engine-platform/docs/P1-06-MQTT-RUNBOOK.md)。

---

## 元数据（填入证据目录内 `README.txt` 或本段副本）

| 占位项 | 填写说明 |
|--------|----------|
| **日期** | 取证时间窗（注明 UTC 或本地时区），如 `2026-04-15 10:00–10:30 CST` |
| **板型** | 如 `RK3588` + 镜像 tag / 构建 ID |
| **Mosquitto 版本** | 板端或订阅侧：`mosquitto -h` / `dpkg -l mosquitto` 输出中的版本号 |
| **Broker 可达性** | 主机名或 IP（可脱敏）；**勿**写密码、客户端私钥路径原文 |

---

## `edge_core` 配置片段（仅非敏感字段）

关单登记时摘录 **YAML 中与 MQTT 相关的键**，与订阅侧 topic **字面一致**。示例（**无密钥**）：

```yaml
mqttBroker: "127.0.0.1:1883"   # 或 tcp://host:port；勿粘贴含密码的 URL
mqttTopic: "face/events/v0"
```

完整样例见 [`face-engine-platform/run/config/edge-core.yaml`](../../../../face-engine-platform/run/config/edge-core.yaml)。

---

## 订阅命令（烟测脚本）

使用仓库脚本完成订阅侧闭环，用法见脚本首部与 Runbook：

- 脚本路径（相对工作区根）：[`InspireFace/platform/scripts/mqtt_subscribe_smoke.sh`](../../scripts/mqtt_subscribe_smoke.sh)
- **参数**：`$1` = topic（默认 `face/events/v0`）；`$2` = broker 主机（默认 `127.0.0.1`）

```bash
/path/to/InspireFace/platform/scripts/mqtt_subscribe_smoke.sh face/events/v0 127.0.0.1
```

板上演示时 topic **必须**与 `mqttTopic` 一致；长跑取证可将 `mosquitto_sub` 会话输出重定向到下文 `subscriber.log`。

---

## 截图与日志 — 文件名约定

证据根目录建议：`closeout-evidence/mqtt-board-YYYYMMDD/`（与工作区 [`IT-25-MQTT-BOARD-EVIDENCE.md`](../../../../docs/runbooks/IT-25-MQTT-BOARD-EVIDENCE.md) 一致）。

| 路径 / 文件 | 说明 |
|-------------|------|
| `screenshots/` | 可选但推荐：订阅端收到消息、或 `edge_core` 相关界面/终端片段（脱敏） |
| `subscriber.log` | **必填**：`mqtt_subscribe_smoke.sh` 或 `mosquitto_sub -v` 会话日志（脱敏 broker 密码等） |
| `edge_core.log` | 推荐：`edge_core` 与 MQTT 发送相关的日志 **摘录**（tail / grep 窗口即可），用于与订阅侧时间对齐 |

> 若仓库内另有 `edge_core_excerpt.log` 命名，可与本模板 **择一** 归档，关单说明中写清文件名即可。

---

## 验收句（对齐 P1-06 / 16-35 § 迭代 25）

**当且仅当**在板端（或可达同一 broker 的环境）用 [`mqtt_subscribe_smoke.sh`](../../scripts/mqtt_subscribe_smoke.sh) 或等价订阅可**稳定收到**与 `emitEventsPath` 同结构的出站 JSON，并按上表归档 `subscriber.log` 与 `edge_core.log`（或等效摘录）及必要的 `screenshots/`，且 `mqttBroker` / `mqttTopic` 与 Runbook、[`WORKSPACE-ITERATIONS-16-35.md`](../../../../docs/WORKSPACE-ITERATIONS-16-35.md) **§ 迭代 25** 证据要求一致时，**迭代 25.2** 证据链成立（**B-3** 门闩勾选仍以 [`WORKSPACE-ITERATIONS-1.0-PRE-RELEASE-EXECUTION.md`](../../../../docs/WORKSPACE-ITERATIONS-1.0-PRE-RELEASE-EXECUTION.md) § 迭代 25 清单为准）。
