#!/usr/bin/env bash
# A.2 — 调用已构建的 SampleSearchFace（需自行设置 pack/db/image 环境变量）
set -euo pipefail

EXE="${1:-SampleSearchFace}"
if [[ ! -x "$EXE" && ! -f "$EXE" ]]; then
  echo "Usage: INSPIRE_PACK=... INSPIRE_FEATURE_DB=... INSPIRE_TEST_IMAGE=... $0 /path/to/SampleSearchFace"
  exit 2
fi

: "${INSPIRE_PACK:?set INSPIRE_PACK}"
: "${INSPIRE_FEATURE_DB:?set INSPIRE_FEATURE_DB}"
: "${INSPIRE_TEST_IMAGE:?set INSPIRE_TEST_IMAGE}"

for i in 1 2 3; do
  echo "=== run $i ==="
  "$EXE" "$INSPIRE_PACK" "$INSPIRE_FEATURE_DB" "$INSPIRE_TEST_IMAGE"
done
echo "A.2 smoke: 3x pass"
