# P0-04 / P0-05：多路稳定与校验证据 Runbook

> 子任务：**P0-04-A/B**、**P0-05-A/B**。配置键说明见 `face-engine-platform/run/config/edge-core.yaml`。

## P0-04：N≥2 路 ≥30min

1. 在 `face-engine-platform` 配置至少两路 `stream_0_*` / `stream_1_*`（或等价 `streams[]`），一路可为 **RTSP**，一路可为 **本地文件循环**（`ffmpeg -re -stream_loop -1 -i file.mp4` 等，以实际 URL 为准）。
2. 启动 `edge_core`，确认 `state.json` 中 **每路** `frameCount` 在 30min 窗口内持续增长（允许短暂断线重连）。
3. **归档**：将日志、`state.json` 快照路径、配置片段写入：
   - [input-sources-sla.md](../input-sources-sla.md)「P0-04 证据」行，或
   - [b1-rtsp-smoke-artifacts.md](../b1-rtsp-smoke-artifacts.md) 约定目录。

### 可复制命令块（P0-04-A）

在仓库根设置工作目录后（示例）：

```bash
# 1）同步 Kit 到板（与 remote_plan_smoke 一致，按你的 DEVICE_* 实际填写）
# export DEVICE_REMOTE_HOST=...
# bash InspireFace/platform/scripts/remote_plan_smoke.sh   # 若整条链路用该脚本

# 2）板端仅跑 edge_core（示例：SSH 登板后）
cd ~/DEVICE_REMOTE_KIT_DIR/../face-engine-platform   # 以实际布局为准
export EDGE_CORE_CONFIG_PATH="$PWD/run/config/edge-core.yaml"
./build/edge_core/edge_core --config "$EDGE_CORE_CONFIG_PATH"
```

**ffmpeg 行为（P0-04）**：`edge_core` 仅对 **`rtsp://…` 输入**在 `-i` 前附加 `-rtsp_transport tcp`；本地文件或其他协议 URL **勿**写 `rtsp://` 前缀，以免板载 ffmpeg 报 `Option rtsp_transport not found`（实现见 `face-engine-platform/edge-core/src/pipeline/ffmpeg_rtsp_source.cpp`）。

**配置片段示例**（`edge-core.yaml` 风格，键名与 [config.cpp](../../../../face-engine-platform/edge-core/src/config/config.cpp) 一致）：

```yaml
stream_0_id: "cam-0"
stream_0_rtspUrl: "rtsp://user:pass@192.168.1.10/stream1"
stream_1_id: "cam-1"
stream_1_rtspUrl: "rtsp://..."   # 或第二路文件路径（绝对路径 .mp4 等，非 RTSP 亦可）
decodeWidth: 320
decodeHeight: 240
emitEventsPath: "/tmp/edge_events.jsonl"
reconnectBaseMs: 1000
reconnectMaxMs: 30000
# httpSinkUrl: "http://center:8080/v1/ingest"   # P0-08 时再开
```

长跑期间可周期性拉取 `state.json`（示例）：

```bash
# 本机或跳板
scp board:/path/to/run/state.json ./evidence/state-$(date -u +%Y%m%dT%H%M%S).json
```

## P0-05：出站事件 100% 校验

对 `emitEventsPath` 产生的 **逐行 JSON**（或多文件目录）：

```bash
# 单行 stdin
echo '{"schemaVersion":"1.0.0",...}' | python3 platform/scripts/validate_pipeline_event.py

# 单文件 .jsonl（每行一个 JSON）— 请用目录脚本（内部逐行 `minimal_validate`，与 CLI 规则一致）
python3 platform/scripts/validate_pipeline_event_dir.py path/to/events.jsonl

# 目录内每个 *.json（或整文件 .jsonl）
python3 platform/scripts/validate_pipeline_event_dir.py path/to/dir_or_file.jsonl
```

**P0-05-A 约定**：长跑证据推荐 `artifacts/p0-multistream/events.jsonl`（每行一条 `face.capture` / `stream.error`）；门禁脚本见上。

**P0-05-B（报告存档）**：将 `validate_pipeline_event_dir.py` 的 **stdout/stderr 与退出码** 重定向到同一次长跑目录，例如 `artifacts/p0-multistream/validate-report-YYYYMMDD.txt`；在 [GITHUB #6](https://github.com/hpd840321/InspireFace/issues/6) 或 PR 描述中贴路径。**是否含 `stream.error` 行**须与 [VALIDATION-GATES.md](../VALIDATION-GATES.md)「P0-05 门禁目录」表一致并写进报告**首段文字**说明。

**大文件**：`validate_pipeline_event_dir.py` 对 `.jsonl` **按行流式读取**，批处理时 **进程内** 调用 `minimal_validate`（不做逐行 `subprocess`），规则与 `validate_pipeline_event.py` 单行 CLI 相同；登记与样例见 [`input-sources-sla.md`](../input-sources-sla.md#p0-05-出站事件-minimal-门禁100)。

**与 `remote_plan_smoke.sh` 联用**：同步 Kit 后可在 `platform/.env` 设 `RUN_REMOTE_P0_05_VALIDATE=1` 与 **`DEVICE_EVENTS_VALIDATE_TARGET`**（板上 `.jsonl` 或含 `*.json` 的目录），脚本末段将 SSH 执行 `validate_pipeline_event_dir.py`；stdout 首行含 `VALIDATION_GATES:`（见 [.env.example](../.env.example) 注释）。

CI 或 nightly 应将失败 **非零退出码** 作为门禁；报告路径存档与同次长跑。**minimal 与全量 Schema**：见 [VALIDATION-GATES.md](../VALIDATION-GATES.md)（P0-05-C）。

### 从板端自动拉回证据（本地分析）

配置好 `platform/.env` 后，在本机 **InspireFace 仓库根**执行：

```bash
bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh
```

产物落在 `platform/artifacts/p0-multistream/board-pull-<UTC时间戳>/`（含 `evidence/`、`run/state.json`、yaml、默认 **`events.jsonl` 前 15000 行** 样本等）。若需完整 `events.jsonl`（体积可能很大）：

```bash
bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh --full-events
```

远端目录可通过环境变量覆盖：`REMOTE_DIR=/path/on/board bash platform/scripts/sync_p0_multistream_artifacts_from_board.sh`
