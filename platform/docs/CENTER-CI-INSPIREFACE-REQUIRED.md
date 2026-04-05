# face-platform-center：ingest/校验须绑定 InspireFace（P0-03）

> 目标：与 [face-engine-platform/.github/workflows/edge-ci.yml](../../../face-engine-platform/.github/workflows/edge-ci.yml) 一致 — **未配置 InspireFace 真源时 CI 必须失败**，禁止静默跳过 `validate_pipeline_event.py`（或等价校验）。

## 与 edge-ci 变量语义对照（P0-03-B）

| 仓库 | 变量名 | 含义 |
|------|--------|------|
| **face-engine-platform** | `INSPIREFACE_CO_REPO`（Actions **vars**） | 第二段 checkout 的 `owner/InspireFace`；**未设则 job fail**。 |
| **face-engine-platform** | `INSPIREFACE_TAG`（可选） | 第二段 checkout 的 ref，默认 `main`。 |
| **face-engine-platform** | 运行时 env `INSPIREFACE_REPO` | `ci_validate_events.sh` / job 步骤内指向 workspace 内 InspireFace 根（通常为 `${{ github.workspace }}/InspireFace`）。 |
| **face-platform-center** | `INSPIREFACE_CO_REPO`（Actions **vars**） | 与 edge **同一语义**：第二段 checkout 的 `owner/InspireFace`；**未设则 job fail**。 |
| **face-platform-center** | 运行时 env `INSPIREFACE_REPO` | 由 workflow 设为 `${{ github.workspace }}/InspireFace`（第一段 checkout 为 center 本身，第二段为 Kit）。 |

**一致性要求**：两边均不得「变量缺失仍绿」。**工作区已落地实现**见 [`face-platform-center/.github/workflows/ci.yml`](../../../face-platform-center/.github/workflows/ci.yml)（`Require INSPIREFACE_CO_REPO` → checkout Kit → `validate_pipeline_event.py` → `pytest`）。

## 要求

1. 仓库 **Actions → Variables** 配置 **`INSPIREFACE_CO_REPO`**（例如 `hpd840321/InspireFace`）。未配置时第一步 **须 `exit 1`** 并打印指向本文的说明。
2. 校验必须使用 Kit 真源中的：`platform/scripts/validate_pipeline_event.py`。
3. **远端关单**：在 GitHub 为仓库设置变量后，确认默认分支 **Actions run 为绿**，并将 run 链接或 workflow 合并 PR 贴至 [Issue #4](https://github.com/hpd840321/InspireFace/issues/4)。

## 备选实现（仅当不用 checkout、而用预置路径时）

若团队改为「runner 上已有 InspireFace 路径」，可用 **vars** 指向目录并校验脚本存在（**不推荐**与 edge 分叉；优先与上表一致）：

```yaml
- name: Require InspireFace for contract validation
  env:
    INSPIREFACE_REPO: ${{ vars.INSPIREFACE_REPO }}
  run: |
    if [ -z "${INSPIREFACE_REPO:-}" ] || [ ! -f "${INSPIREFACE_REPO}/platform/scripts/validate_pipeline_event.py" ]; then
      echo "::error::INSPIREFACE_REPO must point to InspireFace root containing platform/scripts/validate_pipeline_event.py"
      exit 1
    fi
```

## Center 仓 PR 核对

完整关单项（P0-03/08/09）见 [CENTER-IMPLEMENTATION-CHECKLIST.md](CENTER-IMPLEMENTATION-CHECKLIST.md)。

## 与工作区 README 对齐

工作区根 [README.md](../../../README.md) 已说明：

```bash
export INSPIREFACE_REPO="$(pwd)/InspireFace"
```

本地与 CI：`INSPIREFACE_REPO` 均须能解析到含 `platform/scripts/validate_pipeline_event.py` 的 Kit 根目录；CI **通过 `INSPIREFACE_CO_REPO` checkout** 得到该路径。
