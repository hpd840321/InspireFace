# P1 Issue 分组（按 area-m* / 计划阶段 4）

> 全文索引：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。验收仍以 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) 为准。  
> **仓内执行与 AUDIT 对齐**：[P1-ITER2-AUDIT-SQUAD-ALIGNMENT.md](P1-ITER2-AUDIT-SQUAD-ALIGNMENT.md)（含 HTTP sink 超时等 **部分硬化** 登记）。

## M1 硬能力与韧性

| Issue | 内容 |
|-------|------|
| [#11](https://github.com/hpd840321/InspireFace/issues/11) | P1-01 MPP/GStreamer |
| [#12](https://github.com/hpd840321/InspireFace/issues/12) | P1-02 Infer 有界队列 |
| [#13](https://github.com/hpd840321/InspireFace/issues/13) | P1-03 stream.error |
| [#22](https://github.com/hpd840321/InspireFace/issues/22) | P1-12 中心 QoS |
| [#24](https://github.com/hpd840321/InspireFace/issues/24) | P1-14 RTSP 凭据/脱敏 |

## M2 证据链

| Issue | 内容 |
|-------|------|
| [#14](https://github.com/hpd840321/InspireFace/issues/14) | P1-04 Golden CI（依赖 P0-06） |

## M3a + Kit

| Issue | 内容 |
|-------|------|
| [#15](https://github.com/hpd840321/InspireFace/issues/15) | P1-05 ARM64 nightly |
| [#21](https://github.com/hpd840321/InspireFace/issues/21) | P1-11 SDK 容量文档 |

## M4 出站

| Issue | 内容 |
|-------|------|
| [#16](https://github.com/hpd840321/InspireFace/issues/16) | P1-06 MQTT |
| [#17](https://github.com/hpd840321/InspireFace/issues/17) | P1-07 HTTP 幂等 |

## M5 管控与弱网

| Issue | 内容 |
|-------|------|
| [#18](https://github.com/hpd840321/InspireFace/issues/18) | P1-08 策略拉取 |
| [#19](https://github.com/hpd840321/InspireFace/issues/19) | P1-09 spool |
| [#25](https://github.com/hpd840321/InspireFace/issues/25) | P1-15 remote_plan 策略步 |

## M6 与运营安全

| Issue | 内容 |
|-------|------|
| [#20](https://github.com/hpd840321/InspireFace/issues/20) | P1-10 pack 门禁 |
| [#23](https://github.com/hpd840321/InspireFace/issues/23) | P1-13 API 认证 |

**迭代 14 / P1-10（门禁与发布说明真源）**：Pack 负例/正例与 **`remote_plan_smoke.sh`** 可选段见 [`docs/pack-version-guard.md`](pack-version-guard.md)、[`scripts/pack_version_guard_stub.sh`](../scripts/pack_version_guard_stub.sh)；**四仓 SHA** 与 contracts 演练见工作区 [`docs/RELEASE-CHECKLIST-three-repos.md`](../../../docs/RELEASE-CHECKLIST-three-repos.md)、[`CONTRACTS-PIN-OWNERS.md`](CONTRACTS-PIN-OWNERS.md)。Issue **#20** 仍为 P1-10 主跟踪入口。
