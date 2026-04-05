# C.2–C.4 — 管控面与边侧交互

## 契约

OpenAPI 存根：[`../api/control-plane-stub.yaml`](../api/control-plane-stub.yaml)

- **C.2** `POST /v1/features`：边侧 POST 512 维（或实际维度）特征 + `faceId`。
- **C.3** `POST /v1/search/topk`：给定 query 向量，返回 TopK。
- **C.4** `GET /v1/rules/{deviceId}`：边侧定期拉取；变更后算法侧阈值/抓拍间隔应可观测。

## Mock 服务

```bash
python3 platform/scripts/mock_control_plane.py --port 18080
```

集成测试（stdlib `urllib`，不依赖 curl）：

```bash
python3 platform/scripts/integration_search_topk.py
```

一键（自动起停 mock，与本机或板上 kit 根目录相对关系一致）：

```bash
./platform/scripts/control_plane_local_smoke.sh
```

## Workspace 并列工程（face-engine-platform / face-platform-center）

- **边侧**：[`face-engine-platform`](../../../face-engine-platform) 中 `edge-api` 提供 `GET /v1/control-plane/ping`，环境变量 `CONTROL_PLANE_BASE_URL` 指向本文件所述 Mock（`18080`）或生产网关；配置仍以 `edge-core.yaml` 为准（`docs/IPC.md`）。
- **中心占位**：[`face-platform-center`](../../../face-platform-center) 提供 SQLite 持久化 `POST /v1/events/ingest`、`GET/PUT /v1/policies`（**无** `POST /v1/devices/register` / **`/v1/devices*`**；设备维度以 ingest 载荷 **`source_id`** 为准，见工作区 [`MANAGEMENT-PLATFORM-AS-BUILT.md`](../../../docs/MANAGEMENT-PLATFORM-AS-BUILT.md) §1.3），**未**完整实现本 YAML 全部路径；差异需在迭代中回填本节与 OpenAPI **info.version**。

## 闭环

- C.2：`curl` 返回 200，mock 内存/DB 有记录（mock 为内存）。
- C.3：脚本命中期望 `faceId`。
- C.4：修改 mock 内规则后，边侧下一轮拉取行为变化（需在真实边侧代码中接线）。
