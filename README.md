# Room Mute & Hide for Whereby

**Mute and hide individual participants and unwanted video tiles in Whereby rooms.**

The extension changes only what you see and hear in your browser. It does not affect other people in the room and is not affiliated with Whereby.

## Install

Choose the installer for your browser. Download the HTML file, then open it (double-click). It downloads only the matching browser package and guides you through the remaining browser-approved steps.

| Browser | Installer |
|---|---|
| Chrome | [Install for Chrome](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Chrome.html) |
| Edge | [Install for Edge](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Edge.html) |
| Brave | [Install for Brave](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Brave.html) |
| Opera | [Install for Opera](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Opera.html) |
| Vivaldi | [Install for Vivaldi](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Vivaldi.html) |
| Яндекс Браузер | [Установить для Яндекс Браузера](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Yandex.html) |
| Firefox | [Install for Firefox](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Firefox.html) |

**Important:** Chromium browsers require extracting the ZIP and loading the unpacked extension from their extensions page. Firefox currently receives an unsigned XPI; it can be loaded temporarily for testing, but permanent installation requires Mozilla signing. Browser security does not allow an HTML file to silently install an extension.

## What it does

- **Mute or hide a participant** individually.
- **Remove shared screens, embedded apps and live captions** automatically.
- **Detect mostly green video tiles** and mute/hide them.
- **Maintain a name list** of people to hide, with optional nicknames.
- **Reflow the layout** so remaining tiles fill available space.
- **English and Russian interface.**

## Updates

The extension checks GitHub Releases once per day. If a newer version is published, it notifies you and offers the matching browser package. Browser security restrictions mean the extension cannot silently replace its own files. After the browser installs an update, Room Mute & Hide offers to reload open Whereby tabs so the new version takes effect.

## Documentation

- [Installation guide — English](docs/INSTALL.md)
- [Инструкция по установке — русский](docs/INSTALL.ru.md)
- [Browser support and limitations](docs/BROWSER_SUPPORT.md)
- [Building and publishing](docs/BUILDING.md)

## Browser support

Separate packages and standalone guided installers are generated for Chrome, Edge, Brave, Opera, Vivaldi, Yandex Browser and Firefox. Chromium packages currently share the same runtime code; separate archives are provided for convenience. Firefox's CI-generated XPI is unsigned and needs Mozilla signing for normal permanent installation.

Safari is not included in the current build.

## Upstream monitoring

A daily GitHub Actions workflow checks the original project at [vtitushyn/room-mute-hide](https://github.com/vtitushyn/room-mute-hide). It compares changed files with this fork and creates or updates an upstream review issue. Changes are never merged automatically; implementation decisions remain manual.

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
