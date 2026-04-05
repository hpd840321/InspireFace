# 将 RK3588 Backlog 导入 GitHub Issues

Backlog 单一事实源：[BACKLOG-RK3588-P0-P2.md](BACKLOG-RK3588-P0-P2.md)（**40** 条，P0/P1/P2）。  
**Project 视图与关单约定**：[GITHUB-PROJECT-RK3588.md](GITHUB-PROJECT-RK3588.md)。**ID↔Issue**：[GITHUB-ISSUE-INDEX-RK3588.md](GITHUB-ISSUE-INDEX-RK3588.md)。  
**P0 子任务拆解**：[ISSUE-BREAKDOWN-RK3588-P0PLUS.md](ISSUE-BREAKDOWN-RK3588-P0PLUS.md)。

## 前置条件

1. 安装 [GitHub CLI](https://cli.github.com/)：`gh`，并完成 `gh auth login`。
2. 安装 `jq`。
3. 在目标仓库具备 **创建 issue 与 label** 的权限。
4. **仓库须开启 Issues**：GitHub 网页 → 目标仓库 **Settings** → **General** → **Features** → 勾选 **Issues**。若 `gh issue list` 报 *repository has disabled issues*，导入脚本无法创建工单；可改用已开 Issues 的 fork/组织仓，并设置 `GITHUB_BACKLOG_REPO=owner/repo`。

## 人工勾选（不导入 Issues 时）

- 与 Backlog 同源的 Markdown 清单：[TODOS-RK3588-CHECKLIST.md](TODOS-RK3588-CHECKLIST.md)。

## 数据文件

- 机器可读列表：`platform/scripts/data/backlog-github-issues.json`（标题、正文、labels，与 Backlog 条目一一对应）。
- 发布脚本：`platform/scripts/github_publish_backlog.sh`

## 推荐仓库策略

| 策略 | 说明 |
|------|------|
| **A（推荐）** | 在 **InspireFace（Kit）主仓** 建 Epic，所有 40 条 issue 打标签 `rk3588-backlog`，便于 REQ/文档同源追溯。 |
| **B** | **face-engine-platform**、**face-platform-center** 仅建与本仓强相关的子集（手工筛 JSON 或删已创建项后重跑——脚本当前为**整批导入**，若要拆分请复制 JSON 子集另存）。 |

跨仓依赖可在 issue 正文中用「依赖」小节人工 `@` 或链接对应仓库 issue。

## 导入命令

在克隆的 **InspireFace** 仓库内（保证含 `platform/scripts`）：

```bash
cd platform/scripts
chmod +x github_publish_backlog.sh
export GITHUB_BACKLOG_REPO="你的组织或用户名/InspireFace"
# 先预览
DRY_RUN=1 ./github_publish_backlog.sh
# 正式创建（约 40 条，注意速率限制）
./github_publish_backlog.sh
```

不设 `GITHUB_BACKLOG_REPO` 时，使用 **`gh` 当前目录所连默认远程**（`gh repo set-default`）。

## 标签约定

脚本会 **幂等创建**（已存在则忽略错误）：

- `priority-p0` `priority-p1` `priority-p2`
- `rk3588-backlog`
- `area-m1` … `area-m6`、`area-kit`、`area-git`、`area-ci`、`area-schema`、`area-meta`

可在 GitHub 上再以 **Project** 按 `priority-p0` 建视图。

## 重复执行

`github_publish_backlog.sh` **不会**检测已是否存在同名标题，**重复运行会重复建 issue**。仅应在空里程碑上执行一次；或自行改脚本加去重逻辑。

## 修订记录

| 日期 | 摘要 |
|------|------|
| 2026-04-04 | 初版：JSON + gh 批量脚本 + 本说明。 |
| 2026-04-04 | 脚本：`gh auth status` 勿传 `-R`；无 `gh label` 的旧版 CLI 改用 `gh api` 建标签；`issue create` 网络失败自动重试。 |
