#!/usr/bin/env python3
"""D — 最小 HTTP 入站：POST JSON，校验符合平台事件 minimal 规则后返回 200。

另一终端示例：

  curl -sS -X POST http://127.0.0.1:18090/ \\
    -H 'Content-Type: application/json' \\
    -d @platform/examples/events/face-match-ok.json
"""
from __future__ import annotations

import argparse
import json
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

# 与 validate_pipeline_event 一致的校验
from pathlib import Path

_script_dir = Path(__file__).resolve().parent
if str(_script_dir) not in sys.path:
    sys.path.insert(0, str(_script_dir))
import validate_pipeline_event as vpe  # type: ignore


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:
        print(fmt % args)

    def do_POST(self) -> None:
        try:
            n = int(self.headers.get("Content-Length", "0") or 0)
        except ValueError:
            n = 0
        body = self.rfile.read(n) if n > 0 else b"{}"
        try:
            data = json.loads(body.decode("utf-8"))
        except (json.JSONDecodeError, UnicodeDecodeError):
            self.send_error(400, "invalid json")
            return
        if not isinstance(data, dict):
            self.send_error(400, "json must be object")
            return
        errs = vpe._minimal_validate(data)
        if errs:
            self.send_response(400)
            self.send_header("Content-Type", "application/json")
            msg = json.dumps({"error": errs}).encode()
            self.send_header("Content-Length", str(len(msg)))
            self.end_headers()
            self.wfile.write(msg)
            return
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        out = b'{"status":"accepted"}\n'
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=18090)
    args = ap.parse_args()
    s = HTTPServer((args.host, args.port), Handler)
    print(f"webhook sink (validate only): http://{args.host}:{args.port}/ POST JSON event")
    s.serve_forever()


if __name__ == "__main__":
    main()
