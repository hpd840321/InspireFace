#!/usr/bin/env python3
"""Minimal stub control plane for C.2–C.4 local integration tests (stdlib only)."""
from __future__ import annotations

import argparse
import json
import math
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse

# face_id -> unit vector (for cosine = dot)
_DB: dict[int, list[float]] = {}
_RULES: dict[str, dict] = {}


def _normalize(v: list[float]) -> list[float]:
    s = math.sqrt(sum(x * x for x in v)) or 1.0
    return [x / s for x in v]


def _cosine(a: list[float], b: list[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:
        print(fmt % args)

    def _json(self, code: int, body: dict) -> None:
        data = json.dumps(body).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _read_json(self) -> dict | None:
        n = int(self.headers.get("Content-Length", "0") or 0)
        if n <= 0:
            return {}
        raw = self.rfile.read(n)
        try:
            return json.loads(raw.decode("utf-8"))
        except json.JSONDecodeError:
            return None

    def do_POST(self) -> None:
        u = urlparse(self.path)
        if u.path == "/v1/features":
            data = self._read_json()
            if data is None:
                self._json(400, {"error": "invalid json"})
                return
            try:
                fid = int(data["faceId"])
                emb = [float(x) for x in data["embedding"]]
            except (KeyError, ValueError, TypeError):
                self._json(400, {"error": "need faceId, embedding"})
                return
            _DB[fid] = _normalize(emb)
            self._json(200, {"status": "ok"})
            return
        if u.path == "/v1/search/topk":
            data = self._read_json()
            if data is None:
                self._json(400, {"error": "invalid json"})
                return
            try:
                q = _normalize([float(x) for x in data["embedding"]])
                k = int(data.get("topK", 5))
            except (KeyError, ValueError, TypeError):
                self._json(400, {"error": "need embedding, topK"})
                return
            scored = [(fid, _cosine(q, vec)) for fid, vec in _DB.items()]
            scored.sort(key=lambda t: t[1], reverse=True)
            hits = [{"faceId": fid, "score": score} for fid, score in scored[:k]]
            self._json(200, {"hits": hits})
            return
        self._json(404, {"error": "not found"})

    def do_GET(self) -> None:
        u = urlparse(self.path)
        prefix = "/v1/rules/"
        if u.path.startswith(prefix):
            device_id = u.path[len(prefix) :].split("/")[0] or "default"
            body = _RULES.get(
                device_id,
                {
                    "deviceId": device_id,
                    "searchThreshold": 0.32,
                    "captureMinIntervalMs": 800,
                    "version": 1,
                },
            )
            self._json(200, body)
            return
        self._json(404, {"error": "not found"})


def main() -> None:
    _DB.clear()
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=18080)
    ap.add_argument("--seed-face", type=int, default=9001, help="insert one test face")
    args = ap.parse_args()
    # deterministic tiny vector for integration test
    if args.seed_face:
        v = [0.0] * 8
        v[0] = 1.0
        _DB[args.seed_face] = _normalize(v)
    srv = HTTPServer(("127.0.0.1", args.port), Handler)
    print(f"mock control plane on http://127.0.0.1:{args.port}")
    srv.serve_forever()


if __name__ == "__main__":
    main()
