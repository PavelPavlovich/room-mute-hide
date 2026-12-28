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
    firefox_archive = DIST / "room-mute-hide-firefox.xpi"
    if not firefox_archive.is_file():
        raise SystemExit(f"Missing Firefox XPI package: {firefox_archive}")
    firefox_dir = PAYLOAD / "firefox"
    firefox_dir.mkdir()
    signed_firefox = DIST / "room-mute-hide-firefox-signed.xpi"
    if signed_firefox.is_file():
        shutil.copy2(signed_firefox, firefox_dir / "room-mute-hide-firefox.xpi")
        (firefox_dir / "firefox-signing-status.txt").write_text(
            "SIGNED_BY_MOZILLA\\n", encoding="utf-8"
        )
        print("Prepared Mozilla-signed Firefox XPI for normal persistent installation")
    else:
        shutil.copy2(firefox_archive, firefox_dir / "room-mute-hide-firefox.xpi")
        (firefox_dir / "firefox-signing-status.txt").write_text(
            "UNSIGNED\\n", encoding="utf-8"
        )
        print("Prepared unsigned Firefox XPI; permanent installation requires AMO signing credentials")

    yandex_crx = DIST / "room-mute-hide-yandex.crx"
    if not yandex_crx.is_file():
        raise SystemExit(f"Missing Yandex CRX3 package: {yandex_crx}")
    shutil.copy2(yandex_crx, PAYLOAD / "yandex" / yandex_crx.name)
    print("Prepared Yandex CRX3 package for browser://tune drag-and-drop installation")

    include = ROOT / "installer" / "windows" / "version.issinc"
    include.write_text(f'#define AppVersion "{version}"\n', encoding="utf-8")
    print(f"Prepared Windows installer payload for {version}")


if __name__ == "__main__":
    main()
