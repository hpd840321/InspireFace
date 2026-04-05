# A.2 — sample_search_face 级全链路验收

## 目的

在 RK3588 目标板上验证：**HFLaunchInspireFace → HFCreateInspireFaceSession → HFExecuteFaceTrack → HFFaceFeatureExtractTo → HFFeatureHubFaceSearch** 与 [`cpp/sample/api/sample_search_face.cpp`](../../cpp/sample/api/sample_search_face.cpp) 等价流程。

## 前置

- 交叉编译并安装 `SampleSearchFace`（或同名可执行文件，以 `cpp/sample/CMakeLists.txt` 为准）
- 模型 pack 路径、持久化 DB 路径、测试图片路径

## 命令模板

```bash
export INSPIRE_PACK=/path/to/pack
export INSPIRE_FEATURE_DB=/tmp/feature_hub_smoke.db
export INSPIRE_TEST_IMAGE=/path/to/face.jpg

# 若已构建 sample_search_face：
./SampleSearchFace "$INSPIRE_PACK" "$INSPIRE_FEATURE_DB" "$INSPIRE_TEST_IMAGE"
```

或使用仓库脚本（构建完成后）：

```bash
./platform/scripts/run_search_face_smoke.sh /path/to/build/SampleSearchFace
```

### Python 全链路（推荐在 RK3588 上快速验收）

[`scripts/a2_featurehub_image_smoke.py`](../scripts/a2_featurehub_image_smoke.py)：Launch → FeatureHub（可持久化）→ 检测 → 提特征 → 入库 → 检索，等价 C 样例 `sample_search_face` 的核心步骤。

```bash
python3 platform/scripts/a2_featurehub_image_smoke.py /path/to/Gundam_RK3588 /path/to/face.jpg
```

板上已配置时可直接：

```bash
./platform/scripts/remote_plan_smoke.sh   # 含 A.2（需 platform/.env 中 PACK 与测试图路径）
```

## 闭环验收

- 同一张固定图连续运行 **≥3 次**，返回码为 0，`HF_LOG` 无错误码
- 若底库预先灌入特征，检索置信度与阈值行为符合预期（记录到 [baseline-rk3588-onepage-template.md](baseline-rk3588-onepage-template.md)）
