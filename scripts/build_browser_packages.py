#!/usr/bin/env python3
"""Build browser-specific extension packages and standalone browser installers."""
import hashlib
import io
import json
import shutil
import zipfile
from pathlib import Path

import cairosvg
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "extension"
OUT = ROOT / "dist"
INSTALLER_TEMPLATE = ROOT / "installer" / "browser-installer-template.html"
CHROMIUM = ("chrome", "edge", "brave", "opera", "vivaldi", "yandex")
BROWSERS = {
    "chrome": ("Google Chrome", "chrome://extensions", "Включите «Режим разработчика», нажмите «Загрузить распакованное расширение» и выберите распакованную папку."),
    "edge": ("Microsoft Edge", "edge://extensions", "Включите «Режим разработчика», нажмите «Загрузить распакованное» и выберите распакованную папку."),
    "brave": ("Brave", "brave://extensions", "Включите «Режим разработчика», нажмите «Загрузить распакованное» и выберите распакованную папку."),
    "opera": ("Opera", "opera://extensions", "Включите «Режим разработчика» и загрузите распакованную папку расширения."),
    "vivaldi": ("Vivaldi", "vivaldi://extensions", "Включите «Режим разработчика» и загрузите распакованную папку расширения."),
    "yandex": ("Яндекс Браузер", "browser://extensions", "Включите режим разработчика и загрузите распакованную папку расширения."),
    "firefox": ("Mozilla Firefox", "about:debugging#/runtime/this-firefox", "Нажмите «Загрузить временное дополнение…» и выберите скачанный XPI. Временное дополнение отключится после закрытия Firefox; для постоянной установки нужна подпись Mozilla."),
}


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
        background = manifest.get("background") or {}
        if background.get("service_worker"):
            background.pop("service_worker", None)
            background["scripts"] = ["background.js"]
            manifest["background"] = background
        settings = manifest.get("browser_specific_settings") or {}
        gecko = settings.get("gecko") or {}
        gecko.setdefault("id", "room-mute-hide@extension.local")
        gecko.setdefault("strict_min_version", "128.0")
        settings["gecko"] = gecko
        manifest["browser_specific_settings"] = settings
    return manifest


def build_installer(target, version):
    name, extensions_url, instructions = BROWSERS[target]
    filename = f"room-mute-hide-{target}." + ("xpi" if target == "firefox" else "zip")
    html = INSTALLER_TEMPLATE.read_text(encoding="utf-8")
    replacements = {
        "__BROWSER_KEY__": target,
        "__BROWSER_NAME__": name,
        "__EXTENSIONS_URL__": extensions_url,
        "__PACKAGE_NAME__": filename,
        "__INSTRUCTIONS__": instructions,
        "__VERSION__": version,
    }
    for key, value in replacements.items():
        html = html.replace(key, value)
    output = OUT / f"Install-Room-Mute-Hide-{target.capitalize()}.html"
    output.write_text(html, encoding="utf-8")
    return output


def build_brand_assets():
    """Rasterize the single SVG source for browser and Windows icon formats."""
    source = ROOT / "assets" / "room-mute-hide.svg"
    if not source.is_file():
        raise SystemExit("Missing shared vector icon: assets/room-mute-hide.svg")
    svg = source.read_bytes()
    png = cairosvg.svg2png(bytestring=svg, output_width=128, output_height=128)
    (SOURCE / "icon128.png").write_bytes(png)
    icons_dir = SOURCE / "icons"
    icons_dir.mkdir(exist_ok=True)
    for state in ("on", "off"):
        variant = ROOT / "assets" / f"anti-ryzhiy-{state}.svg"
        if not variant.is_file():
            raise SystemExit(f"Missing {state} state icon: {variant}")
        for size in (16, 48, 128):
            rendered = cairosvg.svg2png(url=str(variant), output_width=size, output_height=size)
            (icons_dir / f"{state}{size}.png").write_bytes(rendered)
    image = Image.open(io.BytesIO(png)).convert("RGBA")
    image.save(OUT / "room-mute-hide.ico", format="ICO", sizes=[(16, 16), (32, 32), (48, 48), (128, 128)])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.iterdir():
        shutil.rmtree(old) if old.is_dir() else old.unlink()

    build_brand_assets()
    original, source_files = load_manifest(), files_to_package()
    if not INSTALLER_TEMPLATE.is_file():
        raise SystemExit("Missing installer/browser-installer-template.html")
    packages = []
    installers = []

    for target in (*CHROMIUM, "firefox"):
        filename = f"room-mute-hide-{target}." + ("xpi" if target == "firefox" else "zip")
        output = OUT / filename
        target_manifest = browser_manifest(target, original)
        firefox_source = OUT / "firefox-source"
        if target == "firefox":
            if firefox_source.exists():
                shutil.rmtree(firefox_source)
            firefox_source.mkdir()
            for path in source_files:
                rel = path.relative_to(SOURCE)
                if rel.as_posix() != "manifest.json":
                    destination = firefox_source / rel
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(path, destination)
            (firefox_source / "manifest.json").write_text(
                json.dumps(target_manifest, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
        with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:
            for path in source_files:
                rel = path.relative_to(SOURCE)
                if rel.as_posix() != "manifest.json":
                    archive.write(path, rel.as_posix())
            archive.writestr(
                "manifest.json",
                json.dumps(target_manifest, ensure_ascii=False, indent=2) + "\n",
            )
        packages.append(output)
        installers.append(build_installer(target, original["version"]))
        print(f"Built {filename} and installer for {target}")

    info = {
        "name": original["name"],
        "version": original["version"],
        "manifest_version": 3,
        "packages": [p.name for p in packages],
        "installers": [p.name for p in installers],
        "available_targets": [*CHROMIUM, "firefox"],
        "notes": {
            "chromium": "Browser-specific ZIP packages; unpack and load through the browser extension manager.",
            "firefox": "The CI creates a Mozilla-signable source directory. When AMO_JWT_ISSUER and AMO_JWT_SECRET are configured as repository Actions secrets, the workflow signs an unlisted XPI for permanent installation; otherwise the included XPI remains unsigned.",
            "installers": "Each standalone HTML installer downloads only its matching browser package and guides the user through browser-approved installation.",
        },
    }
    info_path = OUT / "release-info.json"
    info_path.write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    sum_files = [*packages, *installers, info_path]
    (OUT / "SHA256SUMS.txt").write_text(
        "".join(
            f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n"
            for path in sorted(sum_files)
        ),
        encoding="utf-8",
    )
    print(json.dumps(info, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
