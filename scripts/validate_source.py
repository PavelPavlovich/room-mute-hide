#!/usr/bin/env python3
"""Fast, dependency-free source checks used before packaging."""
from __future__ import annotations

import json
import subprocess
import xml.etree.ElementTree as ET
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

    popup_html = (ROOT / "extension" / "popup.html").read_text(encoding="utf-8")
    popup_css = (ROOT / "extension" / "popup.css").read_text(encoding="utf-8")
    popup_js = (ROOT / "extension" / "popup.js").read_text(encoding="utf-8")
    i18n_js = (ROOT / "extension" / "i18n.js").read_text(encoding="utf-8")
    for marker in ('id="maskTarget"', 'id="createMask"', 'class="mask-create-row"'):
        if marker not in popup_html:
            print(f"Popup is missing the visible mask creation control: {marker}", file=sys.stderr)
            return 1
    if 'input[type="checkbox"]' not in popup_css or 'appearance: none' not in popup_css or '::before' not in popup_css:
        print("All popup checkboxes must use the shared custom switch component.", file=sys.stderr)
        return 1
    if 'target.replaceChildren' not in popup_js or "maskTarget').onchange" not in popup_js:
        print("The mask participant selector must be populated and wired.", file=sys.stderr)
        return 1
    for marker in ("maskTargetLabel:'Participant'", "maskTargetLabel:'Участник'"):
        if marker not in i18n_js:
            print(f"Missing mask selector localization: {marker}", file=sys.stderr)
            return 1

    if not all((ROOT / "assets" / name).is_file() for name in ("anti-ryzhiy-on.svg", "anti-ryzhiy-off.svg")):
        print("Both colored and monochrome source SVG icons must exist.", file=sys.stderr)
        return 1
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

    background = (ROOT / "extension" / "background.js").read_text(encoding="utf-8")
    if "api.action.setIcon" not in background or "changes.enabled" not in background:
        print("Toolbar icon must follow the enabled setting.", file=sys.stderr)
        return 1
    if "АнтиРыжий" not in (ROOT / "extension" / "popup.html").read_text(encoding="utf-8"):
        print("The Russian product label must be spelled АнтиРыжий.", file=sys.stderr)
        return 1

    if "width:560px" not in popup_css or ".profile-color-control" not in popup_css:
        print("Popup width and custom color swatch layout must be present.", file=sys.stderr)
        return 1
    if "grid-template-columns: 112px minmax(0, 1fr)" not in popup_css or ".mask-card .profile-top" not in popup_css:
        print("Profile and mask card controls must use non-overlapping responsive rows.", file=sys.stderr)
        return 1
    if "colorHex.textContent" not in popup_js or "color.oninput" not in popup_js:
        print("Color picker must show its current HEX value while selecting.", file=sys.stderr)
        return 1
    if "manifest.json" not in (ROOT / "docs" / "INSTALL.ru.md").read_text(encoding="utf-8"):
        print("Russian installation guide must identify the selected unpacked folder by manifest.json.", file=sys.stderr)
        return 1
    installer = (ROOT / "installer" / "windows" / "InstallExtension.ps1").read_text(encoding="utf-8-sig")
    for marker in ("СКОПИРОВАТЬ АДРЕС", "Clipboard]::SetText", "Ctrl+T", "Ctrl+L", "Ctrl+V", "правой кнопкой мыши", "manifest.json", "Выбор папки", "не открывает вкладки автоматически"):
        if marker not in installer:
            print(f"Windows wizard is missing explicit manual-navigation step: {marker}", file=sys.stderr); return 1
    for forbidden in ("$openTab", "Открыть страницу", "Open-ExistingBrowserTab", "Get-Process", "MainWindowHandle", "Start-Process", "--new-tab"):
        if forbidden in installer:
            print(f"Windows wizard retains dead or automatic browser navigation: {forbidden}", file=sys.stderr); return 1
    manifest = json.loads((ROOT / "extension" / "manifest.json").read_text(encoding="utf-8"))
    if manifest["action"].get("default_popup") != "popup.html":
        print("Toolbar click must open the extension popup.", file=sys.stderr); return 1
    background = (ROOT / "extension" / "background.js").read_text(encoding="utf-8")
    if "action.onClicked" in background or "contextMenus" in background or "setIcon" in background:
        print("Toolbar icon must not toggle enabled state or use a context-menu workaround.", file=sys.stderr); return 1
    if "closeGaps" not in popup_html or popup_html.index('class="settings-panel"') > popup_html.index('class="language-panel"'):
        print("Fill-gaps option must remain in Settings, before Language.", file=sys.stderr); return 1
    if "--bg:#f1f3f6" not in popup_css or '--bg:#171a20' not in popup_css or "--bg:#e9e1d4" in popup_css:
        print("Popup must use the classic neutral light/dark theme palettes.", file=sys.stderr); return 1
    if "Ctrl+L" not in (ROOT / "docs" / "INSTALL.ru.md").read_text(encoding="utf-8"):
        print("Russian guide must explain the copy/paste address-bar shortcut.", file=sys.stderr)
        return 1
    # UI-012: presentation-only participant tabs, automatic-only Ukrainian locale, and per-browser guides.
    if 'id="blockedTab"' not in popup_html or 'id="clearTab"' not in popup_html:
        print("Participant status tabs are missing.", file=sys.stderr); return 1
    if "item.mute || item.hide" not in popup_js or "participantView" not in popup_js or "participantViewInitialized" not in popup_js:
        print("Participant tabs must derive from existing mute/hide state.", file=sys.stderr); return 1
    if "participant-blocked" not in popup_css or "participant-clear" not in popup_css:
        print("Blocked and unblocked rows need separate visual accents.", file=sys.stderr); return 1
    if not (ROOT / "extension" / "biomech-pattern.svg").is_file():
        print("The retained original biomechanical wallpaper asset is missing.", file=sys.stderr); return 1
    if "globalThis.WB_TEXT.uk" not in i18n_js or "blockedTab:'Заблоковані'" not in i18n_js:
        print("Automatic Ukrainian localization is missing.", file=sys.stderr); return 1
    if 'value="uk"' in popup_html or "value='uk'" in popup_html:
        print("Ukrainian must not be selectable in the language picker.", file=sys.stderr); return 1
    if "navigator.language" not in i18n_js:
        print("Browser-locale language detection is missing.", file=sys.stderr); return 1
    guide = (ROOT / "installer" / "browser-installer-template.html").read_text(encoding="utf-8")
    for marker in ("action-card", "address-value", "copy-action", "keySequence", "step-label", "step-tip", "Ctrl + L", "Ctrl + V", "Enter"):
        if marker not in guide:
            print(f"Action-first install guide is missing: {marker}", file=sys.stderr); return 1
    if 'id="pageAddress"' not in guide or 'id="copy"' not in guide:
        print("Extensions URL must be prominent and copyable.", file=sys.stderr); return 1
    for doc in ("INSTALL.ru.md", "INSTALL.en.md"):
        content = (ROOT / "docs" / doc).read_text(encoding="utf-8")
        for marker in ("<kbd>Ctrl</kbd>", "<kbd>Enter</kbd>", "АДРЕС ДЛЯ ВСТАВКИ" if doc.endswith("ru.md") else "ADDRESS TO PASTE"):
            if marker not in content:
                print(f"{doc} is missing prominent keyboard/address instructions: {marker}", file=sys.stderr); return 1
    if "color-scheme:dark" not in guide or "#26384b" not in guide or "#65b8c2" not in guide or "guideVisual" not in guide:
        print("Browser guide must use the responsive slate/teal dark theme and visual diagram.", file=sys.stderr); return 1
    if "#f5f5f7" in guide or "#007aff" in guide or "#a855f7" in guide:
        print("Browser guide contains an obsolete or prohibited color palette.", file=sys.stderr); return 1
    guide_script = guide.split("<script>", 1)[1].split("</script>", 1)[0]
    guide_js_check = subprocess.run(["node", "--check", "-"], input=guide_script, text=True, capture_output=True, cwd=ROOT)
    if guide_js_check.returncode:
        print("Browser guide JavaScript syntax error: " + guide_js_check.stderr, file=sys.stderr)
        return guide_js_check.returncode
    locale_check = subprocess.run(
        ["node", "-e", "Object.defineProperty(globalThis,'navigator',{value:{language:'uk-UA'}});require('./extension/i18n.js');const a=Object.keys(WB_TEXT.en).sort().join(',');const b=Object.keys(WB_TEXT.ru).sort().join(',');const c=Object.keys(WB_TEXT.uk).sort().join(',');if(a!==b||b!==c||wbTexts('auto').lang!=='uk'||wbTexts('en').lang!=='en')process.exit(1);"],
        cwd=ROOT, capture_output=True, text=True
    )
    if locale_check.returncode:
        print("Ukrainian automatic locale selection or translation key parity failed.", file=sys.stderr)
        return 1
    for browser in ("chrome","edge","brave","opera","vivaldi","yandex","firefox"):
        if f"{browser}:" not in guide:
            print(f"Browser-specific guide is missing: {browser}", file=sys.stderr); return 1
    for language in ("ru:","en:","uk:"):
        if language not in guide:
            print(f"Browser guide language is missing: {language}", file=sys.stderr); return 1
    if not (ROOT / "docs" / "INSTALL.en.md").is_file():
        print("English offline installation guide is missing.", file=sys.stderr); return 1
    for browser in ("Google Chrome","Microsoft Edge","Brave","Opera","Vivaldi","Яндекс Браузер","Mozilla Firefox"):
        if browser not in (ROOT / "docs" / "INSTALL.ru.md").read_text(encoding="utf-8"):
            print(f"Russian browser-specific guide is missing: {browser}", file=sys.stderr); return 1
    # UI-018: two participant actions, preserved gap filling, responsive type, and localized controls.
    if 'data-setting="closeGaps"' not in popup_html or "closeGaps: true" not in (ROOT / "extension" / "settings.js").read_text(encoding="utf-8"):
        print("The fill-hidden-space preference and its default must remain available.", file=sys.stderr); return 1
    for marker in ("closeGaps:'Заполнять место скрытых окон'", "closeGaps:'Fill the space left by hidden windows'", "closeGaps:'Заповнювати місце прихованих вікон'"):
        if marker not in i18n_js: print("Gap-filling translations are incomplete.", file=sys.stderr); return 1
    if "const make=document.createElement('button')" in popup_js or "li.append(toggle(item,'mute'))" not in popup_js or "li.append(toggle(item,'hide'))" not in popup_js:
        print("Participant rows must expose only sound and video actions; mask creation belongs in its own section.", file=sys.stderr); return 1
    for marker in ("muteAction:'Mute sound'", "unmuteAction:'Turn sound on'", "hideAction:'Hide video'", "showAction:'Show video'",
                   "muteAction:'Заглушить звук'", "unmuteAction:'Включить звук'", "hideAction:'Скрыть видео'", "showAction:'Показать видео'",
                   "muteAction:'Вимкнути звук'", "unmuteAction:'Увімкнути звук'", "hideAction:'Приховати відео'", "showAction:'Показати відео'"):
        if marker not in i18n_js: print(f"Missing participant action translation: {marker}", file=sys.stderr); return 1
    if "grid-template-columns:minmax(0,1fr) repeat(2,minmax(86px,auto))" not in popup_css or "--type-md:clamp(" not in popup_css or "overflow-wrap:anywhere" not in popup_css:
        print("Participant actions must fit without overlap and use responsive typography.", file=sys.stderr); return 1
    for marker in ('data-t-label="participantsLabel"', 'data-t-label="helpLabel"', 'data-t-label="closeLabel"', 'data-t-label="chooseParticipant"'):
        if marker not in popup_html: print(f"Missing localized popup accessibility label: {marker}", file=sys.stderr); return 1
    for asset in ("pcb-light.svg", "pcb-dark.svg"):
        artwork = (ROOT / "extension" / asset).read_text(encoding="utf-8")
        if artwork.count("<rect") < 9 or artwork.count("<circle") < 10 or "micro-grid" not in artwork or "<path" not in artwork:
            print(f"PCB wallpaper must contain chips, traces, and micro-components: {asset}", file=sys.stderr); return 1
    if manifest["version"] != "1.4.9": print("Manifest version must be 1.4.9 for the popup UI update.", file=sys.stderr); return 1
    # UI-019: large readable text, classic themes, separate settings, and toolbar master switch.
    if manifest["version"] != "1.4.9":
        print("Manifest version must be 1.4.9 for UI-019.", file=sys.stderr); return 1
    settings_at = popup_html.find('class="fold-panel settings-panel"')
    language_at = popup_html.find('class="fold-panel language-panel"')
    if settings_at < 0 or language_at < 0 or settings_at > language_at:
        print("General settings and language must be separate sections, with settings first.", file=sys.stderr); return 1
    if 'data-setting="closeGaps"' not in popup_html[settings_at:language_at]:
        print("The closeGaps option must be in general Settings, not inside Language.", file=sys.stderr); return 1
    if 'id="language"' not in popup_html[language_at:]:
        print("The separate Language section is missing its selector.", file=sys.stderr); return 1
    for marker in ("settings:'Settings'", "settings:'Настройки'", "settings:'Налаштування'"):
        if marker not in i18n_js:
            print("The Settings section title must be translated in all locales.", file=sys.stderr); return 1
    if "background-image:var(--pcb-wallpaper)!important" not in popup_css or "--bg:#f1f3f6" not in popup_css or "--bg:#111827" not in popup_css:
        print("Popup must use classic light/dark themes with the matching PCB wallpaper.", file=sys.stderr); return 1
    if '--pcb-wallpaper:url("pcb-light.svg")' not in popup_css or '--pcb-wallpaper:url("pcb-dark.svg")' not in popup_css or "background-repeat:repeat" not in popup_css:
        print("Both theme-specific PCB wallpapers must be active and repeat seamlessly.", file=sys.stderr); return 1
    for artwork in ("pcb-light.svg", "pcb-dark.svg"):
        try:
            ET.parse(ROOT / "extension" / artwork)
        except ET.ParseError as exc:
            print(f"Invalid PCB wallpaper SVG {artwork}: {exc}", file=sys.stderr); return 1
    if "--type-md:clamp(16px" not in popup_css or "width:560px" not in popup_css:
        print("Popup typography and width must be increased for readability.", file=sys.stderr); return 1
    if 'id="stop-sign"' not in (ROOT / "assets" / "anti-ryzhiy-on.svg").read_text(encoding="utf-8"):
        print("Enabled toolbar/app icon must carry the stop sign.", file=sys.stderr); return 1
    if 'id="stop-sign"' not in (ROOT / "assets" / "room-mute-hide.svg").read_text(encoding="utf-8"):
        print("Windows installer icon must match the enabled app icon.", file=sys.stderr); return 1
    if "default_popup" in action or "contextMenus" not in manifest.get("permissions", []):
        print("Toolbar click must toggle the extension; settings must use the context menu.", file=sys.stderr); return 1
    if "api.action.onClicked.addListener" not in background or "api.contextMenus.create" not in background or "room-mute-hide-open-settings" not in background:
        print("Toolbar toggle and context-menu settings entry are not wired.", file=sys.stderr); return 1
    if "globalThis.browser" not in background or ".removeAll()" not in background:
        print("Context-menu initialization must support Firefox promises and Chromium callbacks.", file=sys.stderr); return 1
    # INSTALLER-059: use the actual Inno Setup destination, with Desktop as the new-install default.
    helper = (ROOT / "installer" / "windows" / "InstallExtension.ps1").read_text(encoding="utf-8-sig")
    iss = (ROOT / "installer" / "windows" / "RoomMuteHide.iss").read_text(encoding="utf-8")
    if "$targetPath=[System.IO.Path]::GetFullPath($ExtensionPath)" not in helper:
        print("Installer helper must use the exact destination passed by Inno Setup.", file=sys.stderr); return 1
    if "Файлы находятся в выбранной папке установки:" not in helper:
        print("Installer wizard must display its actual selected extension path.", file=sys.stderr); return 1
    if "Проверьте версию и включение" not in helper or "$PackageVersion" not in helper or "-PackageVersion" not in iss:
        print("Installer wizard must verify the exact version passed by Inno Setup.", file=sys.stderr); return 1
    if "DesktopDirectory" in helper or "Remove-Item -LiteralPath $targetPath" in helper or "Copy-Item -Destination $targetPath" in helper:
        print("Installer helper must not force Desktop, delete, or duplicate the selected destination.", file=sys.stderr); return 1
    if "DefaultDirName={userdesktop}\\Room Mute & Hide" not in iss:
        print("A first-time installation must offer the Desktop as the default destination.", file=sys.stderr); return 1
    print(
        f"Source validation passed: Manifest V{manifest['manifest_version']} "
        f"{manifest['version']}, {len(js_files)} JavaScript files, Python scripts."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
