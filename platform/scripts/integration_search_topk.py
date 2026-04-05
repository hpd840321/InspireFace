#!/usr/bin/env python3
"""C.2–C.4 integration test against mock_control_plane.py (stdlib urllib)."""
from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request


def post_json(url: str, payload: dict) -> dict:
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url, data=data, headers={"Content-Type": "application/json"}, method="POST"
    )
    with urllib.request.urlopen(req, timeout=5) as resp:
        return json.loads(resp.read().decode("utf-8"))


def get_json(url: str) -> dict:
    with urllib.request.urlopen(url, timeout=5) as resp:
        return json.loads(resp.read().decode("utf-8"))


def main() -> int:
    base = os.environ.get("CONTROL_PLANE", "http://127.0.0.1:18080").rstrip("/")

    # C.3
    r = post_json(
        f"{base}/v1/search/topk",
        {"embedding": [1, 0, 0, 0, 0, 0, 0, 0], "topK": 3},
    )
    hits = r.get("hits") or []
    if not hits or hits[0].get("faceId") != 9001:
        print("C.3 fail: expected faceId 9001 as top hit:", r, file=sys.stderr)
        return 1
    print("C.3 OK: top hit faceId=%s score=%s" % (hits[0]["faceId"], hits[0]["score"]))

    # C.2
    r = post_json(
        f"{base}/v1/features",
        {"deviceId": "edge-01", "faceId": 42, "embedding": [0, 1, 0, 0, 0, 0, 0, 0]},
    )
    if r.get("status") != "ok":
        print("C.2 fail:", r, file=sys.stderr)
        return 1
    print("C.2 POST feature OK")

    # C.4
    r = get_json(f"{base}/v1/rules/edge-01")
    if "searchThreshold" not in r:
        print("C.4 fail:", r, file=sys.stderr)
        return 1
    print("C.4 GET rules OK")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except urllib.error.URLError as e:
        print("Connection error — start mock: python3 platform/scripts/mock_control_plane.py", e, file=sys.stderr)
        sys.exit(2)
