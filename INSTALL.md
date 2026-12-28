# Room Mute & Hide for Whereby: how to install

Download the files from the [latest release](https://github.com/vtitushyn/room-mute-hide/releases/latest):

- **Computer:** `room-mute-hide.zip`. Unpack it into a new folder named `extension`. That is the `extension` folder the steps below mention.
- **Phone:** `room-mute-hide.user.js`.

To upload the extension to a store, use the zip as it is.
After installing, reload any Whereby page that was already open.

The controls are in English or Russian, following the browser's language. You can change it at the bottom of the controls.
Instructions in Russian: [INSTALL.ru.md](INSTALL.ru.md)

## Chrome, Edge, Brave, Opera, Vivaldi (computer)

1. Open `chrome://extensions` (Edge: `edge://extensions`, Opera: `opera://extensions`).
2. Turn on **Developer mode**.
3. Click **Load unpacked** and choose the `extension` folder.
4. Keep the folder where it is: the browser loads the extension from there.

## Firefox (computer), version 128 or later

To try it (removed when Firefox closes):

1. Open `about:debugging#/runtime/this-firefox`.
2. Click **Load Temporary Add-on** and choose `extension/manifest.json`.

To keep it, Firefox needs a copy signed by Mozilla. Upload `room-mute-hide.zip` at
https://addons.mozilla.org/developers/ (free account). Choose "On your own" to get a signed file just for yourself.

## iPhone and iPad, without a Mac

Uses `room-mute-hide.user.js` and the free App Store app **Userscripts** (iOS 15.1 or later):
https://apps.apple.com/us/app/userscripts/id1463298887

1. Install Userscripts and open it once. It shows or sets the folder it reads scripts from.
2. Get `room-mute-hide.user.js` onto the phone (iCloud Drive, or email it to yourself) and save it in that folder with the Files app.
   The name must still end in `.user.js`.
3. Turn it on in Settings > Apps > Safari > Extensions > Userscripts (older iOS: Settings > Safari > Extensions), and allow it on whereby.com.
4. Open the Whereby room in Safari, not in the Whereby app. Tap the red speaker button on the left edge to open the controls.
   Drag the button up or down if it covers something.

If the button doesn't appear, open the Userscripts menu in Safari's address bar, check that the script is listed and on, and reload the page.

## Android

Chrome on Android has no extensions. Use Firefox for Android.

Without publishing anything:

1. In Firefox, install the **Violentmonkey** or **Tampermonkey** add-on.
2. Create a new script in it, replace everything with the contents of `room-mute-hide.user.js`, and save.
3. Open the Whereby room in Firefox, not in the Whereby app. Tap the red speaker button on the left edge.

As a real extension: upload `room-mute-hide.zip` at https://addons.mozilla.org/developers/, choose "On this site",
and tick Firefox for Android. Once it is listed, tap **Add to Firefox** on its page.

Use either the script or the extension in one browser, not both.

## iPhone, iPad and Safari as a real extension (needs a Mac)

Apple only allows Safari extensions inside an app, so this step needs a Mac with Xcode:

1. Copy the `extension` folder to the Mac and run:

   ```
   xcrun safari-web-extension-converter extension --app-name "Room Mute and Hide"
   ```

   Newer Xcode versions may call this tool `safari-web-extension-packager`.
2. In the Xcode project that opens, choose your Apple account under Signing, connect the iPhone and press Run.
   With a free account the app stops working after 7 days and has to be run again. The App Store or TestFlight needs a paid Apple Developer account.
3. On the iPhone, turn it on in Settings > Apps > Safari > Extensions, and allow it on whereby.com.
4. Open the Whereby room in Safari, not in the Whereby app.

## After changing the extension

Run `node build-userscript.js` to rebuild `room-mute-hide.user.js` from the extension files.
