# C.1 — FeatureHub 持久化验收证据（Runbook）

目标：证明 **重启进程后** SQLite 底库与检索行为一致（对应 [`C1-featurehub-persistence-checklist.md`](C1-featurehub-persistence-checklist.md)）。

## 前置

- 固定 `persistence_db_path`（如 `/tmp/featurehub_c1.db`）
- Python：`a2_featurehub_image_smoke.py` 已使用 `enable_persistence=True`；可改为 **不删除** db 文件跑两次

## 步骤

1. **第一次启动**：`HFFeatureHubDataEnable` + 插入至少 **N=3** 条不同 id 的特征（或运行 `a2_featurehub_image_smoke.py` 使用独立 db 后，再写脚本多次插入）。
2. 记录：`HFFeatureHubGetFaceCount` → `count_a`。
3. **进程退出**：`HFFeatureHubDataDisable` → `HFLaunchInspireFace` 释放链路 → 进程结束。
4. **第二次启动**：同一 `persistenceDbPath`，再次 `HFFeatureHubDataEnable`。
5. 断言：`GetFaceCount == count_a`；对已知 `faceId` 执行 `GetFaceIdentity` / `FaceSearch` 与步骤 1 存档一致。

## 证据模板（工单附件）

| 检查项 | 结果 | 日志/截图路径 |
|--------|------|----------------|
| 重启后 count | | |
| 检索 id=___ 置信度 | | |
| DB 文件 sha256（可选） | | |

## 自动化

完整双进程自动化依赖 **子进程** 或 CTest；当前以本 Runbook **手工+截图** 为主。可将 db 与日志存入 `platform/artifacts/c1/`（目录 gitignore）。
