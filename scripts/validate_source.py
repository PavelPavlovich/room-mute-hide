#!/usr/bin/env python3
"""Fast, dependency-free source checks used before packaging."""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    manifest_path = ROOT / "extension" / "manifest.json"
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        print(f"Invalid extension manifest: {exc}", file=sys.stderr)
        return 1

    if manifest.get("manifest_version") != 3:
        print("Expected Manifest V3.", file=sys.stderr)
        return 1
    if not isinstance(manifest.get("version"), str) or not manifest["version"].strip():
        print("Manifest version is missing.", file=sys.stderr)
        return 1

    referenced: list[str] = []
    action = manifest.get("action") or {}
    if action.get("default_popup"):
        referenced.append(action["default_popup"])
    background = manifest.get("background") or {}
    if background.get("service_worker"):
        referenced.append(background["service_worker"])
    for item in manifest.get("content_scripts", []):
        referenced.extend(item.get("js", []))

    if "mask-engine.js" not in referenced:
        print("The local visual mask engine must be loaded by a content script.", file=sys.stderr)
        return 1

    missing = [name for name in referenced if not (ROOT / "extension" / name).is_file()]
    if missing:
        print("Manifest references missing files: " + ", ".join(missing), file=sys.stderr)
        return 1

    js_files = sorted((ROOT / "extension").rglob("*.js"))
    js_files.append(ROOT / "build-userscript.js")
    for path in js_files:
        result = subprocess.run(
            ["node", "--check", str(path)],
            cwd=ROOT,
            capture_output=True,
            text=True,
        )
        if result.returncode:
            print(f"JavaScript syntax error in {path.relative_to(ROOT)}", file=sys.stderr)
            print(result.stderr, file=sys.stderr)
            return result.returncode

    compile_result = subprocess.run(
        [sys.executable, "-m", "compileall", "-q", str(ROOT / "scripts")],
        cwd=ROOT,
    )
    if compile_result.returncode:
        return compile_result.returncode

    mask_test = subprocess.run(["node", str(ROOT / "scripts" / "test_mask_engine.js")], cwd=ROOT)
    if mask_test.returncode:
        return mask_test.returncode

    print(
        f"Source validation passed: Manifest V{manifest['manifest_version']} "
        f"{manifest['version']}, {len(js_files)} JavaScript files, Python scripts."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
