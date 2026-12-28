# Room Mute & Hide for Whereby

**Mute and hide individual participants and unwanted video tiles in Whereby rooms.**

The extension changes only what you see and hear in your browser. It does not affect other people in the room and is not affiliated with Whereby.

## Install on Windows

Download and run the [Room Mute & Hide Setup](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Room-Mute-Hide-Setup.exe).

The setup program detects supported Chromium browsers, lets you choose one, prepares the extension files, opens that browser's extensions page, and opens the exact folder to load. One final browser confirmation is required: enable Developer mode, click **Load unpacked**, and select the opened `extension` folder. This confirmation is required by browser security; the setup program cannot bypass it.

The setup currently supports:
- Яндекс Браузер
- Google Chrome
- Microsoft Edge
- Brave
- Opera
- Vivaldi

You can run the setup again to prepare the extension for another detected browser.

### Other installation options

Individual browser packages and guided installers remain available in the [latest release](https://github.com/PavelPavlovich/room-mute-hide/releases/latest). Firefox is distributed separately as an unsigned XPI for temporary testing; permanent Firefox installation requires Mozilla signing.

## What it does

- **Mute or hide a participant** individually.
- **Remove shared screens, embedded apps and live captions** automatically.
- **Detect mostly green video tiles** and mute/hide them.
- **Use configurable color profiles** to detect video tiles by HSV color range.
- **Maintain a name list** of people to hide, with optional nicknames.
- **Reflow the layout** so remaining tiles fill available space.
- **English and Russian interface.**

## Updates

The extension checks GitHub Releases once per day. If a newer version is published, it notifies you and offers the matching browser package. Browser security restrictions mean it cannot silently replace its own files. After the browser installs an update, Room Mute & Hide offers to reload open Whereby tabs so the new version takes effect.

## Documentation

- [Installation guide — English](docs/INSTALL.md)
- [Инструкция по установке — русский](docs/INSTALL.ru.md)
- [Browser support and limitations](docs/BROWSER_SUPPORT.md)
- [Building and publishing](docs/BUILDING.md)
- [Development and failure log](DEVELOPMENT_LOG.md)

## Browser support

Separate packages are generated for Chrome, Edge, Brave, Opera, Vivaldi, Yandex Browser and Firefox. Chromium packages currently share the same runtime code. Firefox's CI-generated XPI is unsigned and needs Mozilla signing for normal permanent installation.

Safari is not included in the current build.

## Upstream monitoring

A daily GitHub Actions workflow checks the original project at [vtitushyn/room-mute-hide](https://github.com/vtitushyn/room-mute-hide). It compares changed files with this fork and creates or updates an upstream review issue. Changes are never merged automatically; implementation decisions remain manual.

## Development

The source of the browser extension is in `extension/`. A userscript generator is retained in the repository, but userscript/Safari packages are not part of the current release pipeline.

For package builds and releases, see [Building and publishing](docs/BUILDING.md).

## Privacy

The extension does not collect or transmit personal data. Settings are stored in the browser.

## License

[MIT](LICENSE)
