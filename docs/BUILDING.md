# Building and publishing

Browser packages are built from `extension/` by `scripts/build_browser_packages.py`. The Windows setup payload is prepared by `scripts/prepare_windows_installer.py` and compiled with Inno Setup.

## Local build

Requirements: Python 3.10 or later and Node.js. From the repository root:

```bash
python3 scripts/validate_source.py
python3 scripts/build_browser_packages.py
python3 scripts/prepare_windows_installer.py
```

The validation command checks the Manifest V3 JSON, verifies that manifest-referenced files exist, runs Node.js syntax checks on extension JavaScript and the userscript generator, and compiles the Python build scripts. The first build command creates browser packages and guided HTML installers in `dist/`. The second extracts Chromium packages into `installer-payload/` and generates the version include used by Inno Setup. To compile the EXE locally, install Inno Setup 6 and run:

```powershell
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" "installer/windows/RoomMuteHide.iss"
```

The executable is written to `dist/Room-Mute-Hide-Setup.exe`.

## GitHub Actions

Workflow: [Build browser extensions](../.github/workflows/build-extension.yml).

- Runs on pushes to `main`, version tags (`v*`) and manual dispatch.
- Validates source syntax and manifest references before packaging; the native-distribution branch also runs a disposable-key CRX3 signature self-test.
- Builds development ZIP/XPI packages on Ubuntu and compiles the legacy unpacked-folder helper on Windows. The legacy helper is not a finished browser installer and is marked DO NOT USE for one-click installation.
- Artifacts: `room-mute-hide-browser-packages` and `room-mute-hide-windows-installer`.
- Artifacts are retained for 30 days.
- A GitHub Release is created when a version tag is pushed or when the manual workflow is started with **Publish a GitHub Release from the current main branch** enabled.
- Only the release job receives `contents: write`; build jobs use read-only repository permissions.
- A release contains browser packages, guided HTML installers and `Room-Mute-Hide-Setup.exe`.

The workflow checks the version in `extension/manifest.json` against the release tag.

### Optional permanent Firefox signing

The workflow can request a Mozilla **unlisted** signature, so the extension is not publicly listed in the Add-ons catalog. To enable it, create AMO API credentials and add these two repository Actions secrets under **Settings → Secrets and variables → Actions**:

- `AMO_JWT_ISSUER` — the AMO API issuer/key.
- `AMO_JWT_SECRET` — the matching AMO API secret.

The workflow uses Node.js 22 and `web-ext` 10 to submit the Firefox package with `--channel=unlisted`. The resulting signed XPI is included in the Windows installer. If either secret is missing, the workflow deliberately falls back to an unsigned XPI and the installer reports that permanent Firefox installation is unavailable. Never put either credential in source files, commits, artifacts, or logs.

Mozilla still controls signing approval. Even with a signed XPI, Firefox displays its normal add-on confirmation; the installer does not bypass that prompt.

## Output files

For each supported browser, the build creates:
- One browser-specific package (`.zip` for Chromium browsers, `.xpi` for Firefox).
- One standalone guided HTML installer named `Install-Room-Mute-Hide-<Browser>.html`.

The previous Windows setup executable only copies unpacked files and opens the extension manager. It is not a native installer and must not be presented as one. The native-distribution replacement is being developed separately; see [Browser support](BROWSER_SUPPORT.md).

## Important limitations

- No browser-native installer is release-approved yet. CRX3 signing requires a stable protected key; Chrome/Edge/Opera store-based distribution requires publisher authorization; permanent Firefox installation requires Mozilla signing.
- Firefox XPI is unsigned in CI. It can be loaded temporarily, but permanent installation requires Mozilla signing.
- Chromium packages currently share the same runtime source; separate browser-specific functional testing is still required.
- CI compilation does not prove that the installer detects every custom browser installation path on an individual PC.
- Safari is not included.

## Upstream source monitoring

The scheduled workflow `.github/workflows/upstream-monitor.yml` checks the original `vtitushyn/room-mute-hide` repository daily at 08:00 UTC and can also be started manually. It compares upstream-changed files with the current fork, uploads a Markdown report, and creates or updates one review issue. It does not merge or copy upstream changes automatically.

## Failure history

Known defective or superseded builds, their root causes, and fixing commits are recorded in [DEVELOPMENT_LOG.md](../DEVELOPMENT_LOG.md). Add a new entry rather than deleting an old one whenever a defect is found.
