# 输入源与 SLA 表（微计划 0.3）

填表说明：**目标值** 为当前评审基线（RK3588 / NanoPC-T6 场景）；**实测** 须在跑通 B.1 / 边侧流水线后更新，并引用 `[b1-rtsp-smoke-artifacts.md](b1-rtsp-smoke-artifacts.md)` 归档路径。  
**POST-P0（2026-04-08）**：已按 [POST-P0-DOC-SYNC-CHECKLIST.md](POST-P0-DOC-SYNC-CHECKLIST.md) 与 §9.1 复核；本表「路数与资源」**P0-04** 行已含实测摘要；**CPU/NPU** 等仍 **TBD**（随 **P1** 硬解/压测补登）。

**与对外产品 UI**：人脸识别**管理平台**线框中的「SLA 与 QoS」采用 **指标 · 目标 · 当前观测 · 说明**，**不在默认界面展示「负责人」**（避免未接入组织/租户时的空列与歧义）。下表 **Owner** 列仅服务 **本仓关单与内勤指派**，可视为内部字段；若将来控制台要展示，应以**可选模块**（组织/IAM）开启，而非通用默认列。

## 视频源


| 源 ID | 协议   | URL/设备                              | 分辨率       | 目标 FPS | 编码    | 解码路径                                                          | 单路端到端延迟目标 (ms) | Owner | 备注     |
| ---- | ---- | ----------------------------------- | --------- | ------ | ----- | ------------------------------------------------------------- | -------------- | ----- | ------ |
| S1   | RTSP | `platform/.env` → `DEVICE_RTSP_URL` | 1920×1080 | 25     | H.264 | **B.1 阶段：`ffmpeg`（`-rtsp_transport tcp`）**；生产可换 MPP/GStreamer | ≤ 200          | 待指派   | 主码流    |
| S2   | RTSP | 可选第二路 URL                           | 640×360   | 25     | H.264 | 同上                                                            | ≤ 150          | 待指派   | 子码流/备选 |


## 路数与资源


| 指标                 | 目标值                                          | 实测 / 日期 |
| ------------------ | -------------------------------------------- | ------- |
| RK3588 并行视频路数（稳定）  | 2（首期）                                        | **2 路 ≥30min**（2026-04-04，见下 **P0-04**） |
| 最大并发人脸数（detect 上限） | 20                                           | TBD     |
| 允许的 CPU 持续占用       | < 70%（单路算法时参考）                               | TBD     |
| NPU 负载策略           | 优先保障检测+识别；多路时降 `detectPixelLevel` 或路数（见基线模板） | TBD     |


## 业务 SLA


| 指标                    | 目标值                                                   |
| --------------------- | ----------------------------------------------------- |
| 抓拍→事件出站 p95 延迟        | ≤ 500 ms（首期目标，按边侧实现调整）                                |
| RTSP 断流恢复时间           | < 90 s（与 [rtsp-resilience.md](rtsp-resilience.md) 一致） |
| 比对阈值（FeatureHub / 中心） | 默认 0.32（与 pack 内 similarity converter 一致）；线上以配置中心为准   |


## 闭环验收（0.3）

- 上表 **源 ID、分辨率、FPS、延迟目标** 行中不再有“待评审”类模糊项；未实测项可标 **TBD** 但需 owner 与计划日期。

## 附录：`face-engine-platform` edge_core 解码路径（2026-04-03）


| 项        | 说明                                                                                                     |
| -------- | ------------------------------------------------------------------------------------------------------ |
| 解码实现     | `ffmpeg` 子进程：`-rtsp_transport tcp -i <URL> -f rawvideo -pix_fmt rgb24 -s WxH` → 固定帧进入 `StreamPipeline` |
| 默认 WxH   | 320×240（配置 `decodeWidth` / `decodeHeight`）                                                             |
| 断线重连     | 读失败退出内层循环后，按 `reconnectBaseMs` 起指数退避至 `reconnectMaxMs`                                                 |
| 与 B.1 关系 | 策略与 [rtsp_decode_smoke.sh](../scripts/rtsp_decode_smoke.sh) 一致优先 TCP；生产 MPP/GStreamer 仍为后续替换项          |


**实测填充位**：单路 `edge_core` 在目标板上连续运行 ≥30min 的 **平均解码 FPS、CPU%**（填入上表「路数与资源」或另开 Sprint 记录）。

### P0-04 多路长跑证据登记

| 项 | 内容 |
|----|------|
| 日期 | 2026-04-04 |
| 起止（UTC） | **2026-04-04T08:06:03Z** → **2026-04-04T08:36:13Z**（约 30min 10s） |
| 板端环境 | **RK3588** `aarch64`，`Linux 6.1.118 #26 SMP`（`uname -a` 见板上 `edge_core.log` 同次采集尾行） |
| 源类型与路数 | **N=2**：两路均为**本地 MP4 文件 URL**（`/home/pi/artifacts/p0-multistream/sample.mp4`，两路独立 ffmpeg 解码；EOF 后重连继续跑，满足「多路 + `frameCount` 持续增长」，与 Runbook 中「1×RTSP + 1×文件」等形态同类验收） |
| `edge_core` 二进制 | 交叉编译 **`WITH_INSPIREFACE=OFF`（stub）**；`face-engine-platform/edge-core/build-aarch64-cross-stub/edge_core` 同步至 `/home/pi/artifacts/p0-multistream/bin/edge_core` |
| 板端配置路径 | `/home/pi/artifacts/p0-multistream/run/edge-core-p0-multistream.yaml` |
| 配置片段（无口令） | 见仓库 [`platform/artifacts/p0-multistream/edge-core-p0-multistream-board.yaml`](../artifacts/p0-multistream/edge-core-p0-multistream-board.yaml)（与板上 yaml 内容一致） |
| `state.json`（运行时可读） | `/home/pi/artifacts/p0-multistream/run/state.json` |
| **快照归档（板）** | `…/evidence/state-snapshot-t0.json`、`…/evidence/state-snapshot-t30m.json`；**时间窗记录** `…/evidence/p0-04-run-window.txt` |
| **快照归档（仓库镜像，便于 §9 引用）** | [`platform/artifacts/p0-multistream/evidence-rk3588-20260404/`](../artifacts/p0-multistream/evidence-rk3588-20260404/)（含 `state-snapshot-t0.json`、`state-snapshot-t30m.json`、`p0-04-run-window.txt`） |
| 日志 / 事件落盘 | `/home/pi/artifacts/p0-multistream/evidence/edge_core.log`；`emitEventsPath` → `/home/pi/artifacts/p0-multistream/run/events.jsonl` |
| 进程与计数 | 长跑结束时 **`pgrep` 可见 `edge_core`（PID 63242）**；`state-snapshot-t0`：**p0-cam-0 `frameCount`=1200、p0-cam-1 `frameCount`=1200**；`state-snapshot-t30m`：**412400 / 372000**（两路均单调大幅增长，允许 EOF 间 `lastError`/`reconnectCount` 非零） |
| 代码说明（P0-04 失败驱动） | 板载 ffmpeg 对**非 RTSP**输入不接受命令行前置 `-rtsp_transport tcp`。已限缩修改：`ffmpeg_rtsp_source.cpp` **仅当 URL 以 `rtsp://` 开头**时附加 `-rtsp_transport tcp`，否则文件/其他 demuxer 可正常打开 |

**关联**：Runbook [`runbooks/P0-MULTISTREAM-EVIDENCE.md`](runbooks/P0-MULTISTREAM-EVIDENCE.md)；B.1 类归档索引 [`b1-rtsp-smoke-artifacts.md`](b1-rtsp-smoke-artifacts.md#p0-04-与-b1-并列的板上归档根)。

### P0-05 出站事件 minimal 门禁（100%）

| 项 | 内容 |
|----|------|
| 日期 | 2026-04-04 |
| **批次口径** | **混合 JSONL**（`face.capture` + `stream.error` 同行）；`stream.error` 仅 minimal，见 [`VALIDATION-GATES.md`](VALIDATION-GATES.md) |
| **板端全量** | 事件：`/home/pi/artifacts/p0-multistream/run/events.jsonl`（**805807** 行，与 `events.jsonl.linecount-on-board.txt` 一致）；报告：[validate-report-board-20260404.txt](../artifacts/p0-multistream/validate-report-board-20260404.txt)；板上副本：`…/evidence/validate-report-board-20260404.txt` |
| **本地拉取分析（推荐）** | `bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh` → 每次生成 `platform/artifacts/p0-multistream/board-pull-<UTC>/`：内含 **板上校验报告副本**、`evidence/` 快照与日志、`run/state.json`、yaml、**`run/board-events-head-15000.jsonl`**（默认前 15000 行，供本机 `validate_pipeline_event_dir.py` / 文本分析）；目录内 **`README.txt`** 含复验命令。**示例**（2026-04-04）：`board-pull-20260404T092450Z`（`VALIDATION_GATES` 与板端一致：`checked=805807 failures=0`） |
| **仓库内小样** | 事件：[events-multistream-sample-local-20260404.jsonl](../artifacts/p0-multistream/events-multistream-sample-local-20260404.jsonl)（801 行）；报告：[validate-report-local-20260404.txt](../artifacts/p0-multistream/validate-report-local-20260404.txt) |
| **校验命令** | `python3 platform/scripts/validate_pipeline_event_dir.py <file.jsonl 或目录>` |
| **`VALIDATION_GATES` 摘录** | `status=PASS … checked=805807 failures=0`（板）；`checked=801 failures=0`（本机样） |
| **Kit 变更** | `validate_pipeline_event_dir.py` 批跑改为**进程内**调用 `minimal_validate`（规则与 CLI 不变，便于大文件） |

## 多路生产目标（RK3588，`face-engine-platform`）


| 项                     | 首期目标                                                    | 实测  |
| --------------------- | ------------------------------------------------------- | --- |
| 并发输入路数（稳定 ≥30min，含 RTSP 或文件 URL） | N≥2，见上表「并行视频路数」；**2026-04-04**：2×文件 MP4 已跑满 30min（见 P0-04 登记） | 见 P0-04 登记 |
| **P0-04 证据归档路径** | 长跑日志、`state.json`、配置见 [runbooks/P0-MULTISTREAM-EVIDENCE.md](runbooks/P0-MULTISTREAM-EVIDENCE.md) | **已归档**：板上 `/home/pi/artifacts/p0-multistream/`；仓库镜像 [`platform/artifacts/p0-multistream/evidence-rk3588-20260404/`](../artifacts/p0-multistream/evidence-rk3588-20260404/)（§9 引用见 [FEATURE-TREE §9.3](FEATURE-TREE-RK3588-platform.md#93-backlog-%E6%89%A7%E8%A1%8C%E4%B8%8E%E5%8B%BE%E9%80%89%E6%B8%85%E5%8D%95)） |
| **P0-05 报告 / 事件样本** | `validate_pipeline_event_dir.py` + `VALIDATION_GATES` 行 | 见上 **「P0-05 出站事件 minimal 门禁」** 与 [`artifacts/p0-multistream/`](../artifacts/p0-multistream/) |
| 每路 `sourceId`         | 使用 `stream_N_id`，事件 JSON 与中心侧区分路                        | —   |
| 解码后端                  | 默认 `ffmpeg`；`mpp/gstreamer` 为占位并可自动回落 ffmpeg；硬解接入后更新本附录 | TBD |
| 全局限流                  | `maxTotalFps` 近似节流（多路共享）；精确 per-stream 配额后续迭代           | TBD |
| 断线重连                  | 指数退避 + 路级 jitter，减轻同步重连                                 | —   |


