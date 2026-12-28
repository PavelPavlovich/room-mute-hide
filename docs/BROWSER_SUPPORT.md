# Browser support

All browser packages are built from the shared source in `extension/`. Chromium packages currently use the same runtime code with browser-specific manifests.

## Windows automatic setup

The release includes `Room-Mute-Hide-Setup.exe`. It detects installed supported Chromium browsers, lets the user choose one, copies the matching unpacked extension into the user's local application folder, and opens both the browser's extension manager and the extension folder.

The browser still requires one manual confirmation: enable Developer mode and use **Load unpacked**. This is a browser security requirement; the installer does not bypass browser policies or silently modify managed browser settings. Run the setup again to install into another detected browser.

Supported by the Windows setup:
- Yandex Browser
- Google Chrome
- Microsoft Edge
- Brave
- Opera
- Vivaldi

## Browser packages and guided installers

| Browser | Package | Guided installer |
|---|---|---|
| Chrome | `room-mute-hide-chrome.zip` | `Install-Room-Mute-Hide-Chrome.html` |
| Edge | `room-mute-hide-edge.zip` | `Install-Room-Mute-Hide-Edge.html` |
| Brave | `room-mute-hide-brave.zip` | `Install-Room-Mute-Hide-Brave.html` |
| Opera | `room-mute-hide-opera.zip` | `Install-Room-Mute-Hide-Opera.html` |
| Vivaldi | `room-mute-hide-vivaldi.zip` | `Install-Room-Mute-Hide-Vivaldi.html` |
| Yandex Browser | `room-mute-hide-yandex.zip` | `Install-Room-Mute-Hide-Yandex.html` |
| Firefox | `room-mute-hide-firefox.xpi` | `Install-Room-Mute-Hide-Firefox.html` |

## Known limitations

- The Windows setup supports Chromium browsers only and installs to one detected browser per run.
- Chromium still requires the user to confirm **Load unpacked**.
- Firefox XPI built by CI is unsigned. It can be loaded temporarily; permanent distribution requires Mozilla signing.
- Chromium packages share the same runtime source. Separate browser-specific live testing is still required.
- Safari is intentionally excluded.
- These are packaging targets, not a claim that every browser/version has passed a separate live-room test.
