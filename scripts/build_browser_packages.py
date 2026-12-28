#!/usr/bin/env python3
"""Build browser-specific packages without executing extension source code."""
import hashlib, json, shutil, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "extension"
OUT = ROOT / "dist"
CHROMIUM = ("chrome", "edge", "brave", "opera", "vivaldi", "yandex")

def load_manifest():
    data = json.loads((SOURCE / "manifest.json").read_text(encoding="utf-8"))
    if data.get("manifest_version") != 3:
        raise SystemExit("Only Manifest V3 is supported by this pipeline.")
    for key in ("name", "version"):
        if not isinstance(data.get(key), str) or not data[key].strip():
            raise SystemExit(f"Invalid manifest field: {key}")
    return data

def files_to_package():
    if not SOURCE.is_dir():
        raise SystemExit("Missing extension/ source directory.")
    files = sorted(p for p in SOURCE.rglob("*") if p.is_file() and not p.is_symlink())
    if not files:
        raise SystemExit("Extension source is empty.")
    for path in files:
        if path.suffix.lower() in {".pem", ".key", ".p12", ".pfx"}:
            raise SystemExit(f"Refusing to package private key material: {path}")
    return files

def browser_manifest(target, original):
    manifest = json.loads(json.dumps(original))
    if target in CHROMIUM:
        manifest.pop("browser_specific_settings", None)
    elif target == "firefox":
        manifest.pop("minimum_chrome_version", None)
        settings = manifest.get("browser_specific_settings") or {}
        gecko = settings.get("gecko") or {}
        gecko.setdefault("id", "room-mute-hide@extension.local")
        gecko.setdefault("strict_min_version", "128.0")
        settings["gecko"] = gecko
        manifest["browser_specific_settings"] = settings
    return manifest

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.iterdir():
        shutil.rmtree(old) if old.is_dir() else old.unlink()
    original, source_files = load_manifest(), files_to_package()
    packages = []
    for target in (*CHROMIUM, "firefox"):
        filename = f"room-mute-hide-{target}." + ("xpi" if target == "firefox" else "zip")
        output = OUT / filename
        with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:
            for path in source_files:
                rel = path.relative_to(SOURCE)
                if rel.as_posix() != "manifest.json":
                    archive.write(path, rel.as_posix())
            archive.writestr("manifest.json", json.dumps(browser_manifest(target, original), ensure_ascii=False, indent=2) + "\n")
        packages.append(output)
        print(f"Built {filename}: {output.stat().st_size} bytes")
    # Safari upload source: remove metadata belonging to Chromium and Gecko.
    safari_manifest = json.loads(json.dumps(original))
    safari_manifest.pop("minimum_chrome_version", None)
    safari_manifest.pop("browser_specific_settings", None)
    safari_source = OUT / "room-mute-hide-safari-source.zip"
    with zipfile.ZipFile(safari_source, "w", zipfile.ZIP_DEFLATED) as archive:
        for path in source_files:
            rel = path.relative_to(SOURCE)
            if rel.as_posix() != "manifest.json":
                archive.write(path, rel.as_posix())
        archive.writestr("manifest.json", json.dumps(safari_manifest, ensure_ascii=False, indent=2) + "\\n")
    packages.append(safari_source)

    # Optional universal installer bundle; users can instead download only one browser package.
    installer_dir = ROOT / "installer"
    installer_zip = OUT / "room-mute-hide-universal-installer.zip"
    with zipfile.ZipFile(installer_zip, "w", zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(p for p in installer_dir.rglob("*") if p.is_file() and not p.is_symlink()):
            archive.write(path, path.relative_to(installer_dir).as_posix())
    packages.append(installer_zip)

    info = {
        "name": original["name"], "version": original["version"], "manifest_version": 3,
        "packages": [p.name for p in packages],
        "available_targets": [*CHROMIUM, "firefox"],
        "pending_targets": {"safari": "Safari source ZIP is prepared for Apple's web-extension packager; final app signing and distribution are not performed by CI."},
        "notes": {
            "chromium": "Separate packages and manifest metadata; browser-specific functional testing is still required.",
            "firefox": "XPI is unsigned in CI; Mozilla signing is required for normal permanent distribution.",
            "safari": "Safari source ZIP is for Apple's App Store Connect web packager or macOS Xcode packager; it is not an installable signed Safari app.",
            "universal_installer": "Optional static HTML installer bundle; browser users may instead download only their browser package."
        }
    }
    info_path = OUT / "release-info.json"
    info_path.write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    sum_files = [*packages, info_path]
    (OUT / "SHA256SUMS.txt").write_text("".join(
        f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.name}\n" for p in sorted(sum_files)
    ), encoding="utf-8")
    print(json.dumps(info, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
