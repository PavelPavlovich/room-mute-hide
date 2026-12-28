#!/usr/bin/env python3
"""Prepare unpacked Chromium extension payloads for the Windows setup executable."""
import json
import shutil
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
PAYLOAD = ROOT / "installer-payload"
TARGETS = ("chrome", "edge", "brave", "opera", "vivaldi", "yandex")


def main():
    manifest = json.loads((ROOT / "extension" / "manifest.json").read_text(encoding="utf-8"))
    version = manifest["version"]
    if PAYLOAD.exists():
        shutil.rmtree(PAYLOAD)
    PAYLOAD.mkdir(parents=True)
    for target in TARGETS:
        archive_path = DIST / f"room-mute-hide-{target}.zip"
        if not archive_path.is_file():
            raise SystemExit(f"Missing browser package: {archive_path}")
        target_dir = PAYLOAD / target
        target_dir.mkdir()
        with zipfile.ZipFile(archive_path) as archive:
            archive.extractall(target_dir)
        packaged_manifest = json.loads((target_dir / "manifest.json").read_text(encoding="utf-8"))
        if packaged_manifest.get("version") != version:
            raise SystemExit(f"{target}: package version does not match source manifest")
        print(f"Prepared {target}: {len(list(target_dir.rglob('*')))} entries")
    include = ROOT / "installer" / "windows" / "version.issinc"
    include.write_text(f'#define AppVersion "{version}"\\n', encoding="utf-8")
    print(f"Prepared Windows installer payload for {version}")


if __name__ == "__main__":
    main()
