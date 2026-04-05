#!/usr/bin/env python3
"""校验单行事件 JSON：minimal 规则（与 validate_events / JSON Schema 全量校验的关系见 platform/docs/VALIDATION-GATES.md，P0-05-C）。"""
from __future__ import annotations

import json
import sys
from pathlib import Path

def _minimal_validate(instance: dict) -> list[str]:
    errors: list[str] = []
    for k in ("schemaVersion", "eventType", "sourceId", "timestampMs", "payload"):
        if k not in instance:
            errors.append(f"missing: {k}")
    if errors:
        return errors
    if instance.get("schemaVersion") != "1.0.0":
        errors.append("schemaVersion must be 1.0.0")
    et = instance.get("eventType")
    if et not in {
        "face.match",
        "face.capture",
        "face.verify",
        "face.no_match",
        "stream.error",
        "system.heartbeat",
    }:
        errors.append(f"invalid eventType: {et}")
    pl = instance.get("payload")
    eid = instance.get("eventId")
    if eid is not None and not isinstance(eid, str):
        errors.append("eventId must be string when present")
    if not isinstance(pl, dict):
        errors.append("payload must be object")
        return errors
    if et == "face.match":
        for k in ("faceId", "score", "searchThreshold"):
            if k not in pl:
                errors.append(f"face.match payload missing: {k}")
    elif et == "face.capture":
        if "snapshotPath" not in pl:
            errors.append("face.capture payload missing: snapshotPath")
    elif et == "face.verify":
        for k in ("templateFaceId", "score", "verifyThreshold", "passed"):
            if k not in pl:
                errors.append(f"face.verify payload missing: {k}")
        if "passed" in pl and not isinstance(pl["passed"], bool):
            errors.append("face.verify passed must be boolean")
    return errors


def minimal_validate(instance: dict) -> list[str]:
    """与 CLI 相同 minimal 规则；供 `validate_pipeline_event_dir.py` 等批处理直接调用（避免逐行 subprocess）。"""
    return _minimal_validate(instance)


def main() -> int:
    arg = sys.argv[1] if len(sys.argv) > 1 else None
    if arg:
        raw = Path(arg).read_text(encoding="utf-8")
    else:
        raw = sys.stdin.read()
    raw = raw.strip()
    if not raw:
        print("Usage: validate_pipeline_event.py <file.json>  OR  echo '{...}' | ...", file=sys.stderr)
        return 2
    try:
        data = json.loads(raw)
    except json.JSONDecodeError as e:
        print("JSON error:", e, file=sys.stderr)
        return 1
    if not isinstance(data, dict):
        print("root must be object", file=sys.stderr)
        return 1
    msg = minimal_validate(data)
    if msg:
        for m in msg:
            print(m, file=sys.stderr)
        return 1
    print("OK:", data.get("eventType"), data.get("sourceId"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
