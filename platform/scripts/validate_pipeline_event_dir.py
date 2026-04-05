#!/usr/bin/env python3
"""Validate every .json file in a directory, or one JSON Lines (.jsonl) file, using validate_pipeline_event rules."""
from __future__ import annotations

import importlib.util
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
VALIDATE = ROOT / "validate_pipeline_event.py"


def _load_minimal_validate():
    spec = importlib.util.spec_from_file_location("validate_pipeline_event_impl", VALIDATE)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"cannot load {VALIDATE}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.minimal_validate


def _emit_gate_line(*, status: str, checked: int, failures: int, target: Path) -> None:
    """P0-05 / RK3588-P0-TRIREPO：stdout 第一行必须含 VALIDATION_GATES（见 docs/VALIDATION-GATES.md）。"""
    print(
        f"VALIDATION_GATES: status={status} minimal=validate_pipeline_event.py "
        f"checked={checked} failures={failures} target={target}",
        flush=True,
    )


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: validate_pipeline_event_dir.py <dir|file.jsonl>", file=sys.stderr)
        return 2
    target = Path(sys.argv[1])
    if not target.exists():
        print("not found:", target, file=sys.stderr)
        return 2
    if not VALIDATE.is_file():
        print("missing:", VALIDATE, file=sys.stderr)
        return 2

    try:
        minimal_validate = _load_minimal_validate()
    except Exception as e:
        print(f"load validate_pipeline_event.py: {e}", file=sys.stderr)
        return 2

    failures = 0
    checked = 0

    if target.is_file() and target.suffix.lower() == ".jsonl":
        with target.open(encoding="utf-8") as f:
            for line_no, line in enumerate(f, 1):
                line = line.strip()
                if not line:
                    continue
                checked += 1
                try:
                    data = json.loads(line)
                except json.JSONDecodeError as e:
                    failures += 1
                    print(f"FAIL {target}:{line_no}: JSON error: {e}", file=sys.stderr)
                    continue
                if not isinstance(data, dict):
                    failures += 1
                    print(f"FAIL {target}:{line_no}: root must be object", file=sys.stderr)
                    continue
                msg = minimal_validate(data)
                if msg:
                    failures += 1
                    print(f"FAIL {target}:{line_no}: {'; '.join(msg)}", file=sys.stderr)
        _emit_gate_line(
            status="PASS" if failures == 0 else "FAIL",
            checked=checked,
            failures=failures,
            target=target,
        )
        return 1 if failures else 0

    if target.is_dir():
        for p in sorted(target.rglob("*.json")):
            checked += 1
            try:
                raw = p.read_text(encoding="utf-8").strip()
                data = json.loads(raw)
            except json.JSONDecodeError as e:
                failures += 1
                print(f"FAIL {p}: JSON error: {e}", file=sys.stderr)
                continue
            if not isinstance(data, dict):
                failures += 1
                print(f"FAIL {p}: root must be object", file=sys.stderr)
                continue
            msg = minimal_validate(data)
            if msg:
                failures += 1
                print(f"FAIL {p}: {'; '.join(msg)}", file=sys.stderr)
        _emit_gate_line(
            status="PASS" if failures == 0 else "FAIL",
            checked=checked,
            failures=failures,
            target=target,
        )
        return 1 if failures else 0

    print("Expected a directory or .jsonl file", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
