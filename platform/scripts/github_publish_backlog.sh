#!/usr/bin/env bash
# 将 BACKLOG-RK3588-P0-P2 的 40 条导入为 GitHub Issues（需 gh + jq）。
#
# 用法：
#   cd platform/scripts
#   export GITHUB_BACKLOG_REPO="owner/InspireFace"   # 建议开在 Kit 主仓；多仓可重复执行并改仓库
#   ./github_publish_backlog.sh
#
# 仅预览（不创建）：
#   DRY_RUN=1 ./github_publish_backlog.sh
#
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
JSON="${ROOT}/data/backlog-github-issues.json"

REPO_FLAG=()
if [[ -n "${GITHUB_BACKLOG_REPO:-}" ]]; then
  REPO_FLAG=( -R "${GITHUB_BACKLOG_REPO}" )
fi

# 旧版 gh 无 `gh label`；用 REST API 创建标签（已存在则 422，忽略）。
_backlog_repo_slug() {
  if [[ -n "${GITHUB_BACKLOG_REPO:-}" ]]; then
    echo "${GITHUB_BACKLOG_REPO}"
    return
  fi
  gh repo view "${REPO_FLAG[@]}" --json nameWithOwner -q .nameWithOwner 2>/dev/null || true
}

ensure_labels() {
  local slug
  slug=$(_backlog_repo_slug)
  if [[ -z "$slug" ]]; then
    echo "请设置 GITHUB_BACKLOG_REPO=owner/repo，或在已配置 gh 默认仓库的克隆目录内执行" >&2
    exit 1
  fi
  # name:color (GitHub 6-char hex without #)
  local entries=(
    priority-p0:B60205
    priority-p1:FBCA04
    priority-p2:0E8A16
    rk3588-backlog:5319E7
    area-git:D4C5F9
    area-ci:1D76DB
    area-m1:FEF2C0
    area-m2:F9D0C4
    area-m3a:C2E0C6
    area-m3b:C5DEF5
    area-m4:FCD677
    area-m5:E6E6FA
    area-m6:FFD8EB
    area-kit:DAFAE3
    area-schema:E99695
    area-meta:CCCCCC
  )
  local e name color
  for e in "${entries[@]}"; do
    name="${e%%:*}"
    color="${e##*:}"
    gh api --method POST "repos/${slug}/labels" -f "name=${name}" -f "color=${color}" >/dev/null 2>&1 || true
  done
}

main() {
  command -v gh >/dev/null 2>&1 || {
    echo "请安装 GitHub CLI: https://cli.github.com/" >&2
    exit 1
  }
  command -v jq >/dev/null 2>&1 || {
    echo "请安装 jq" >&2
    exit 1
  }
  [[ -f "$JSON" ]] || {
    echo "缺少 $JSON" >&2
    exit 1
  }

  # gh auth status 不支持 -R；仅校验本机已与 github.com 建立会话。
  gh auth status -h github.com 2>/dev/null || gh auth status 2>/dev/null || {
    echo "请先执行: gh auth login" >&2
    exit 1
  }

  ensure_labels

  local n i title body lbl
  n=$(jq '.issues | length' "$JSON")
  i=0
  while [[ "$i" -lt "$n" ]]; do
    title=$(jq -r ".issues[$i].title" "$JSON")
    body=$(jq -r ".issues[$i].body" "$JSON")
    lbl=$(jq -r ".issues[$i].labels | join(\",\")" "$JSON")
    if [[ "${DRY_RUN:-}" == "1" ]]; then
      echo "[dry-run] $title  labels=$lbl"
    else
      local try=0
      while [[ "$try" -lt 5 ]]; do
        if gh issue create "${REPO_FLAG[@]}" --title "$title" --body "$body" --label "$lbl"; then
          break
        fi
        try=$((try + 1))
        echo "issue create 重试 $try/5: $title" >&2
        sleep 3
      done
      if [[ "$try" -ge 5 ]]; then
        echo "失败（已重试）: $title" >&2
        exit 1
      fi
      sleep 0.35
    fi
    i=$((i + 1))
  done
  echo "完成：共 $n 条（DRY_RUN=${DRY_RUN:-0}）"
}

main "$@"
