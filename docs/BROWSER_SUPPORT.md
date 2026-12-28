# Browser support

All packages are built from the shared source in `extension/`. Separate Chromium archives are provided for convenience; they currently use the same runtime code and equivalent Chromium manifests.

## Browser packages and installers

| Browser | Package | Standalone installer |
|---|---|---|
| Chrome | `room-mute-hide-chrome.zip` | `Install-Room-Mute-Hide-Chrome.html` |
| Edge | `room-mute-hide-edge.zip` | `Install-Room-Mute-Hide-Edge.html` |
| Brave | `room-mute-hide-brave.zip` | `Install-Room-Mute-Hide-Brave.html` |
| Opera | `room-mute-hide-opera.zip` | `Install-Room-Mute-Hide-Opera.html` |
| Vivaldi | `room-mute-hide-vivaldi.zip` | `Install-Room-Mute-Hide-Vivaldi.html` |
| Yandex Browser | `room-mute-hide-yandex.zip` | `Install-Room-Mute-Hide-Yandex.html` |
| Firefox | `room-mute-hide-firefox.xpi` | `Install-Room-Mute-Hide-Firefox.html` |

Each installer is a self-contained HTML file. It downloads only its matching package and shows browser-specific installation steps.

## Known limitations

- Chromium ZIP packages must be extracted and loaded through the browser's extension manager. The HTML installer cannot bypass browser security controls.
- Firefox XPI built by CI is unsigned. It can be loaded temporarily; permanent distribution requires Mozilla signing.
- Chromium packages share the same runtime source. Separate browser-specific live testing is still required.
- Safari is intentionally excluded.
- These are packaging targets, not a claim that every browser/version has passed a separate live-room test.
