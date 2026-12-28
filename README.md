# Room Mute & Hide for Whereby

**Mute and hide individual participants and unwanted video tiles in Whereby rooms.**

The extension changes only what you see and hear in your browser. It does not affect other people in the room and is not affiliated with Whereby.

## Download

**[Get the latest browser packages](https://github.com/PavelPavlovich/room-mute-hide/releases/latest)**

Choose only the package for your browser:

| Browser | Package |
|---|---|
| Chrome | `room-mute-hide-chrome.zip` |
| Edge | `room-mute-hide-edge.zip` |
| Brave | `room-mute-hide-brave.zip` |
| Opera | `room-mute-hide-opera.zip` |
| Vivaldi | `room-mute-hide-vivaldi.zip` |
| Yandex Browser | `room-mute-hide-yandex.zip` |
| Firefox | `room-mute-hide-firefox.xpi` |

You can also download the optional **universal installer** from the release. It detects your browser and points you to the matching package; it does not install extensions automatically.

**No release yet?** Preview builds are available under [GitHub Actions](https://github.com/PavelPavlovich/room-mute-hide/actions/workflows/build-extension.yml).

## What it does

- **Mute or hide a participant** individually.
- **Remove shared screens, embedded apps and live captions** automatically.
- **Detect mostly green video tiles** and mute/hide them.
- **Maintain a name list** of people to hide, with optional nicknames.
- **Reflow the layout** so remaining tiles fill available space.
- **English and Russian interface.**

## Updates

The extension checks GitHub Releases once per day. If a newer version is published, it notifies you and offers a direct download for the browser where the extension is installed. Browser security restrictions mean the extension cannot silently replace its own files; install the downloaded package through the browser's extension manager. After the update, it offers to reload open Whereby tabs.

## Installation

- [Installation guide — English](docs/INSTALL.md)
- [Инструкция по установке — русский](docs/INSTALL.ru.md)

## Browser support

Packages are generated for the browsers listed above. Chromium packages currently share the same runtime code; separate archives are provided for convenience. Firefox's CI-generated XPI is unsigned and needs Mozilla signing for normal permanent installation.

Safari is not included in the current build.

See [browser support and limitations](docs/BROWSER_SUPPORT.md).

## Development

The source of the browser extension is in `extension/`. The userscript is generated from that source:

```bash
node build-userscript.js
```

For package builds and releases, see [Building and publishing](docs/BUILDING.md).

## Privacy

The extension does not collect or transmit personal data. Settings are stored in the browser.

## License

[MIT](LICENSE)
