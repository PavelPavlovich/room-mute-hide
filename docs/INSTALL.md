# Installation

Download only the package for your browser from the [latest GitHub release](https://github.com/PavelPavlovich/room-mute-hide/releases/latest). If no release has been published yet, temporary build artifacts are available in [GitHub Actions](https://github.com/PavelPavlovich/room-mute-hide/actions/workflows/build-extension.yml).

## Choose your package

| Browser | File |
|---|---|
| Chrome | `room-mute-hide-chrome.zip` |
| Edge | `room-mute-hide-edge.zip` |
| Brave | `room-mute-hide-brave.zip` |
| Opera | `room-mute-hide-opera.zip` |
| Vivaldi | `room-mute-hide-vivaldi.zip` |
| Yandex Browser | `room-mute-hide-yandex.zip` |
| Firefox | `room-mute-hide-firefox.xpi` |

You do not need to download every archive. The universal installer is optional.

## Chrome, Edge, Brave, Opera, Vivaldi and Yandex Browser

1. Download your browser's ZIP and extract it to its own folder.
2. Open the extensions page:
   - Chrome: `chrome://extensions`
   - Edge: `edge://extensions`
   - Brave: `brave://extensions`
   - Opera: `opera://extensions`
   - Vivaldi: `vivaldi://extensions`
   - Yandex Browser: `browser://extensions`
3. Enable **Developer mode**.
4. Click **Load unpacked** and select the extracted folder.
5. Reload any open Whereby tabs.

The ZIP is a package, not a one-click installer. Extract it first.

## Firefox

For a temporary test:

1. Download `room-mute-hide-firefox.xpi`.
2. Open `about:debugging#/runtime/this-firefox`.
3. Click **Load Temporary Add-on…** and select the XPI file.

Temporary add-ons are removed when Firefox closes. Permanent installation requires Mozilla signing. The CI-generated XPI is unsigned; submit it through the [Mozilla Add-ons Developer Hub](https://addons.mozilla.org/developers/).

## Universal installer

`room-mute-hide-universal-installer.zip` contains a static browser picker. Extract it and open `index.html`. It reads the assets from the latest GitHub Release and offers the matching package.

It does not silently install extensions or bypass browser security prompts. If no release is available yet, use [Releases](https://github.com/PavelPavlovich/room-mute-hide/releases) or [GitHub Actions](https://github.com/PavelPavlovich/room-mute-hide/actions).

## Updating

The extension checks GitHub Releases daily and notifies you when a newer version is available. The update page detects the installed browser and provides a direct download link to that browser's package. Browser security rules do not allow an extension to replace its own files: extract the downloaded package and update it through the browser's extensions page. After the browser installs the new version, the extension offers to reload open Whereby tabs.


1. Download the new package.
2. Extract it to a folder (Chromium browsers).
3. Replace the old unpacked extension using the extensions page.
4. Reload Whereby tabs.

## Notes

- The extension changes only what you see and hear in your browser. It does not control other people in the room.
- Do not run the extension and the userscript at the same time in one browser.
- Safari is not included in the current browser packages.
