# Installation

Download the standalone HTML installer for your browser from the [latest GitHub release](https://github.com/PavelPavlovich/room-mute-hide/releases/latest). Open the downloaded HTML file (double-click). It downloads only the matching browser package and guides you through installation.

| Browser | Installer |
|---|---|
| Chrome | [Install for Chrome](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Chrome.html) |
| Edge | [Install for Edge](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Edge.html) |
| Brave | [Install for Brave](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Brave.html) |
| Opera | [Install for Opera](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Opera.html) |
| Vivaldi | [Install for Vivaldi](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Vivaldi.html) |
| Yandex Browser | [Install for Yandex Browser](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Yandex.html) |
| Firefox | [Install for Firefox](https://github.com/PavelPavlovich/room-mute-hide/releases/latest/download/Install-Room-Mute-Hide-Firefox.html) |

## Chromium browsers

The installer downloads the browser-specific ZIP and opens the correct extensions page. Extract the ZIP, enable Developer mode, then choose **Load unpacked** and select the extracted folder. ZIP files cannot be installed by dragging them into the extensions page.

## Firefox

The installer downloads the XPI and opens `about:debugging#/runtime/this-firefox`. Choose **Load Temporary Add-on…** and select the XPI. The current CI-generated XPI is unsigned, so it can only be loaded temporarily; permanent installation requires Mozilla signing.

## Updating

The extension checks GitHub Releases daily and notifies you when a newer version is available. It cannot replace its own files because browsers prohibit that. Install the downloaded package through the browser's extension manager. After installation, the extension offers to reload open Whereby tabs; you can also reload those tabs manually.

## Notes

- The extension changes only what you see and hear in your browser. It does not control other people in the room.
- Do not run the extension and the userscript at the same time in one browser.
- Safari is not included in the current browser packages.
