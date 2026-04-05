# C.1 — FeatureHub 持久化验收清单

适用于 **嵌入式分支**：使用 `HFFeatureHubDataEnable` 与 `persistenceDbPath`（参见 [`inspireface.h`](../../cpp/inspireface/c_api/inspireface.h)）。

## 步骤

1. 启动程序，插入 **N** 条特征（`HFFeatureHubInsertFeature`）。
2. 调用 `HFFeatureHubGetFaceCount`，记录为 `count_before`。
3. **干净退出** 并释放 SDK。
4. **再次启动**，打开同一 DB 路径。
5. `HFFeatureHubGetFaceCount` 应等于 `count_before`。
6. 随机抽验证 `HFFeatureHubFaceSearch` / `HFFeatureHubGetFaceIdentity` 与退出前一致。

## 闭环 C.1

| 检查项 | 结果 |
|--------|------|
| 重启后 count 一致 | |
| 检索命中一致 | |
| DB 文件权限与路径可备份 | |
