# Browser support

All packages are built from the shared source in `extension/`. Separate Chromium archives are provided for convenience; they currently use the same runtime code and equivalent Chromium manifests.

## Available packages

| Browser | Package | Packaging status |
|---|---|---|
| Chrome | `room-mute-hide-chrome.zip` | Chromium ZIP |
| Edge | `room-mute-hide-edge.zip` | Chromium ZIP |
| Brave | `room-mute-hide-brave.zip` | Chromium ZIP |
| Opera | `room-mute-hide-opera.zip` | Chromium ZIP |
| Vivaldi | `room-mute-hide-vivaldi.zip` | Chromium ZIP |
| Yandex Browser | `room-mute-hide-yandex.zip` | Chromium ZIP |
| Firefox | `room-mute-hide-firefox.xpi` | Gecko metadata; unsigned |

These are packaging targets, not a claim that every browser/version has passed a separate live-room test. Compatibility should be verified in each target browser.

## Additional release files

- `room-mute-hide-universal-installer.zip` — optional static browser picker.
- `release-info.json` — machine-readable release contents and notes.
- `SHA256SUMS.txt` — SHA-256 checksums for release files.

## Known limitations

- Chromium ZIPs have separate filenames but share the same extension runtime.
- The Firefox XPI produced by CI is unsigned. Mozilla signing is required for normal permanent distribution.
- Safari is intentionally excluded from this build pipeline for now.
- The universal installer reads assets from the latest GitHub Release. It cannot show downloadable packages before the first release exists.
