# Contracts pin 责任人（P2-15）

> 与 [decisions/01-contracts-pin-and-workspace-git.md](../decisions/01-contracts-pin-and-workspace-git.md)、[IMPLEMENTATION-MATRIX-RK3588.md](IMPLEMENTATION-MATRIX-RK3588.md) 配套。

| 仓库 | 内容 | 责任人（填写） | Pin 示例（commit 或 tag） | 更新触发 |
|------|------|------------------|---------------------------|----------|
| InspireFace | Schema tag / commit | Kit 维护者 | `df087ddd`（`main` @ **2026-04-14** 工作区 `git rev-parse HEAD`） | Kit PR 合并 + 发版 |
| face-engine-platform | `INSPIREFACE_REPO` / 子模块 SHA | 边侧维护者 | `dba9a760`（@ **2026-04-14** 工作区） | Kit tag bump |
| face-platform-center | ingest 校验所用 Kit 版本 | 中心维护者 | `8dd54a95`（`main`） | Kit tag bump |
| management-console | 管理台构建与 API 契约消费 | 前端维护者 | `a0e7427a`（@ **2026-04-14** 工作区） | Center/API 里程碑 |
| meta / workspace | 发布说明四 SHA | 发布 Owner | 见 [`docs/RELEASE-CHECKLIST-three-repos.md`](../../docs/RELEASE-CHECKLIST-three-repos.md) 演练表 | 每次里程碑 |

**流程**：Kit 先 tag → 边侧与中心及 **management-console** 在同一会话内对齐 SHA → CI 绿。

**Center v1.0（工作区 As-Built）**：`face-platform-center` **不提供** `POST /v1/devices/register` 及 **`/v1/devices*`**；输入源与设备维度见 ingest **`source_id`**，真源见 [`MANAGEMENT-PLATFORM-AS-BUILT.md`](../../docs/MANAGEMENT-PLATFORM-AS-BUILT.md) §1.3。

**P0-02-B**：每次 bump 后更新上表「Pin 示例」为真实 tag 或短 SHA，并可在 [ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md) 子任务评论中互链。

## Bump 演练记录（迭代 14 · P2-15）

与工作区 [`RELEASE-CHECKLIST-three-repos.md`](../../docs/RELEASE-CHECKLIST-three-repos.md)「例行」一致，可按里程碑重复：

1. 四仓根目录分别执行 `git rev-parse HEAD`。
2. 更新本文件上表「Pin 示例」与 Release Checklist 演练表（若属对外发版）。
3. 边侧 CI / `INSPIREFACE_*` 指针与 Kit **一致** 后再合并。

**2026-04-14 本工作区快照**（本轮已登记上表「Pin 示例」）：

| 仓库 | SHA（全 40 位） |
|------|-----------------|
| InspireFace | `df087ddd6debbdd5d00f121b1756264f85ecb3e9` |
| face-engine-platform | `dba9a760f9d703b253f602c4adfe12382f53c73b` |
| face-platform-center | `8dd54a9501fddba6c4a7ca9e7565aed741892ab9` |
| management-console | `a0e7427ac144114c3078714dd4dc99e93505a4dc` |
