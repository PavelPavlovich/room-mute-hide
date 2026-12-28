# Browser support

The runtime source remains shared in `extension/`; the distribution artifact is browser-specific. A successful package build is not proof of installation or store approval.

## Target distribution plan

| Browser | Required final artifact / channel | Current state |
|---|---|---|
| Yandex Browser | Stable-key signed CRX3; browser install confirmation may still be required | CRX3 encoder and disposable-key signature test added on feature branch; production signing key and browser acceptance test pending |
| Google Chrome | Chrome Web Store listing, or managed deployment where applicable | Store listing and publisher authorization not configured |
| Microsoft Edge | Microsoft Edge Add-ons listing, or managed deployment where applicable | Store listing and publisher authorization not configured |
| Brave | Brave-supported Chromium package/distribution channel | Compatibility and distribution route require validation |
| Opera | Opera Add-ons listing or supported Chromium installation route | Store listing and publisher authorization not configured |
| Vivaldi | Signed CRX3 / supported installation route | Production signing key and browser acceptance test pending |
| Firefox | Mozilla-signed XPI, normally distributed through AMO | AMO signing credentials and signed artifact pending |

## Windows setup

The previous `Room-Mute-Hide-Setup.exe` is **DO NOT USE as a one-click browser installer**. It copies an unpacked extension folder and requires manual loading. That behavior is documented in the development failure log and must not be reintroduced under an installer label.

The replacement Windows bootstrapper must:
1. Detect installed supported browsers and their executable paths.
2. Select the browser-specific, correctly signed artifact or official store listing.
3. Launch the browser's supported install flow.
4. Verify that the expected extension ID/version is present where the browser exposes a supported verification mechanism.
5. Never claim success merely because files were copied or a browser page was opened.

A generic EXE cannot bypass browser security restrictions. Chrome/Edge/Opera store-based distribution requires a published listing and publisher authorization. A signed CRX is not automatically accepted by every Chromium browser or installation policy.

## Signing and secrets

- CRX3 signing requires one stable RSA private key. Changing it changes the extension ID.
- The production private key must be stored only as a protected GitHub Actions secret; never commit it, place it in artifacts, or send it in chat.
- The CRX3 self-test uses a disposable key and verifies signatures without persisting that key. It is not a production signing identity.
- Firefox permanent distribution requires Mozilla signing. CI must not label an unsigned XPI as a finished installer.

## Verification levels

Track these separately for every browser:
- source and manifest validation;
- package generation;
- signature verification;
- browser acceptance of the package;
- installation and update behavior;
- live Whereby functionality.

Safari remains outside the current release scope.
