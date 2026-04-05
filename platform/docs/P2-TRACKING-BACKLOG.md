# P2 项跟踪（评审 → 排期）

> **迭代 5（2026-04-12）**：波次 C 未全面换真源前 **不扩张 P2 代码面**；下一评审建议优先 **P2-12**、**P2-15** — 见 [`MANAGEMENT-PLATFORM-ROADMAP-SCHEDULE.md`](../../../docs/MANAGEMENT-PLATFORM-ROADMAP-SCHEDULE.md) §7.5。

> 完整条目见 [BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md) P2 段。本节用于 **管理视图**：先评审再排开发。

> **GitHub Issue 索引**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)（P2-01～P2-16 对应 #26～#41）。  
> **排期原则与评审闸门**（与 P0/P1 穿插、合规靠后）：[SCHEDULE-RK3588.md](SCHEDULE-RK3588.md)「P2 排期原则」。

## 架构 / 产品（须立项）

| ID | Issue | 主题 | 备注 |
|----|-------|------|------|
| P2-01 | [#26](https://github.com/hpd840321/InspireFace/issues/26) | 媒体子进程 / 路级隔离 | decoder IPC |
| P2-02 | [#27](https://github.com/hpd840321/InspireFace/issues/27) | 配置热更 inotify | SIGUSR1 |
| P2-03 | [#28](https://github.com/hpd840321/InspireFace/issues/28) | Postgres / 迁移 | center；**嵌入式 SKU 仅 SQLite**，本产品不排 P2-03；见 workspace [`REQUIREMENTS-MILESTONE-INDEX.md`](../../../docs/REQUIREMENTS-MILESTONE-INDEX.md) 文首 + [`WORKSPACE-ITERATIONS-06-15.md`](../../../docs/WORKSPACE-ITERATIONS-06-15.md) **迭代 15** |
| P2-04 | [#29](https://github.com/hpd840321/InspireFace/issues/29) | 设备大盘 / 多租户 | §7 |
| P2-05 | [#30](https://github.com/hpd840321/InspireFace/issues/30) | OTA 占位 | §7 |
| P2-08 | [#33](https://github.com/hpd840321/InspireFace/issues/33) | 生产 FeatureHub | 另项目 |
| P2-10 | [#35](https://github.com/hpd840321/InspireFace/issues/35) | 批量事件 / Schema | v1.1 |
| P2-11 | [#36](https://github.com/hpd840321/InspireFace/issues/36) | 选帧 / face.match | 路线图 |

## 运维 / 合规

| ID | Issue | 主题 |
|----|-------|------|
| P2-06 | [#31](https://github.com/hpd840321/InspireFace/issues/31) | 审计日志 |
| P2-07 | [#32](https://github.com/hpd840321/InspireFace/issues/32) | Prometheus |
| P2-13 | [#38](https://github.com/hpd840321/InspireFace/issues/38) | 影像留存 / 合规 |

## 流程 / 文档

| ID | Issue | 主题 |
|----|-------|------|
| P2-09 | [#34](https://github.com/hpd840321/InspireFace/issues/34) | cpp sample 薄示例 |
| P2-12 | [#37](https://github.com/hpd840321/InspireFace/issues/37) | §9.1 与实现逐季对齐 |
| P2-14 | [#39](https://github.com/hpd840321/InspireFace/issues/39) | 策略 version/rev |
| P2-15 | [#40](https://github.com/hpd840321/InspireFace/issues/40) | contracts pin — [CONTRACTS-PIN-OWNERS.md](CONTRACTS-PIN-OWNERS.md) |
| P2-16 | [#41](https://github.com/hpd840321/InspireFace/issues/41) | 部署形态 0.1 封口 |
