# Building and publishing

The browser packages and their standalone HTML installers are built from `extension/` by `scripts/build_browser_packages.py`.

## Local build

Requirements: Python 3.10 or later.

From the repository root:

```bash
python3 scripts/build_browser_packages.py
```

Generated files are written to `dist/`; the script clears the previous output first.

## GitHub Actions

Workflow: [Build browser extensions](../.github/workflows/build-extension.yml).

- Runs on pushes to `main`, version tags (`v*`) and manual dispatch.
- The artifact is named `room-mute-hide-browser-packages`.
- Artifacts are retained for 30 days.
- A GitHub Release is created when a version tag is pushed or when the manual workflow is started with **Publish a GitHub Release from the current main branch** enabled.

The workflow uses the version in `extension/manifest.json` and creates the matching `v<version>` tag and release.

## Output files

For each supported browser, the build creates:
- One browser-specific package (`.zip` for Chromium browsers, `.xpi` for Firefox).
- One standalone installer HTML file named `Install-Room-Mute-Hide-<Browser>.html`.

The HTML installers are self-contained. They fetch the latest release metadata, download only the matching package, and show browser-specific installation steps.

## Important limitations

- Chromium ZIP packages must be extracted and loaded through the browser's extension manager. An HTML file cannot bypass browser installation controls.
- Firefox XPI is unsigned in CI. It can be loaded temporarily, but permanent installation requires Mozilla signing.
- Chromium packages currently share the same runtime source; separate browser-specific functional testing is still required.
- Safari is not included.

## Upstream source monitoring

The scheduled workflow `.github/workflows/upstream-monitor.yml` checks the original `vtitushyn/room-mute-hide` repository daily at 08:00 UTC and can also be started manually. It compares upstream-changed files with the current fork, uploads a Markdown report, and creates or updates one review issue. It does not merge or copy upstream changes automatically.
