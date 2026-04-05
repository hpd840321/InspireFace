#!/usr/bin/env python3
"""Validate platform event JSON files against platform/schemas/event.schema.json.

Uses `jsonschema` when installed (pip install jsonschema); otherwise runs a
minimal structural check for CI smoke without extra deps.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCHEMA_PATH = ROOT / "schemas" / "event.schema.json"


def _minimal_validate(instance: dict) -> list[str]:
    errors: list[str] = []
    required_root = [
        "schemaVersion",
        "eventType",
        "sourceId",
        "timestampMs",
        "payload",
    ]
    for k in required_root:
        if k not in instance:
            errors.append(f"missing required field: {k}")
    if errors:
        return errors
    if instance.get("schemaVersion") != "1.0.0":
        errors.append("schemaVersion must be 1.0.0")
    et = instance.get("eventType")
    allowed = {
        "face.match",
        "face.capture",
        "face.verify",
        "face.no_match",
        "stream.error",
        "system.heartbeat",
    }
    if et not in allowed:
        errors.append(f"invalid eventType: {et}")
    pl = instance.get("payload")
    if not isinstance(pl, dict):
        errors.append("payload must be object")
        return errors
    if et == "face.match":
        for k in ("faceId", "score", "searchThreshold"):
            if k not in pl:
                errors.append(f"face.match payload missing: {k}")
        if "bbox" in pl:
            b = pl["bbox"]
            for k in ("x1", "y1", "x2", "y2"):
                if not isinstance(b, dict) or k not in b:
                    errors.append(f"bbox missing or invalid: {k}")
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


def main(argv: list[str]) -> int:
    paths = [Path(p) for p in argv[1:]]
    if not paths:
        paths = list((ROOT / "examples" / "events").glob("*.json"))
        if not paths:
            print("No JSON files given and examples/events empty.", file=sys.stderr)
            return 2
    try:
        with SCHEMA_PATH.open(encoding="utf-8") as f:
            schema = json.load(f)
    except OSError as e:
        print(f"Cannot read schema: {e}", file=sys.stderr)
        return 2

    use_jsonschema = False
    validator = None
    try:
        import jsonschema  # type: ignore

        validator = jsonschema.Draft202012Validator(schema)
        use_jsonschema = True
    except (ImportError, AttributeError, ModuleNotFoundError):
        use_jsonschema = False
        validator = None

    failed = 0
    for p in paths:
        try:
            with p.open(encoding="utf-8") as f:
                data = json.load(f)
        except (OSError, json.JSONDecodeError) as e:
            print(f"{p}: read error: {e}")
            failed += 1
            continue
        if use_jsonschema:
            errs = sorted(validator.iter_errors(data), key=lambda e: e.path)
            if errs:
                for e in errs:
                    print(f"{p}: {e.message} at {list(e.path)}")
                failed += 1
            else:
                print(f"{p}: OK (jsonschema)")
        else:
            msg = _minimal_validate(data)
            if msg:
                for m in msg:
                    print(f"{p}: {m}")
                failed += 1
            else:
                print(f"{p}: OK (minimal)")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
