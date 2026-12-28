# Building and publishing

The browser packages are built from `extension/` by `scripts/build_browser_packages.py`.

## Local build

Requirements: Python 3.10 or later.

From the repository root:

```bash
python3 scripts/build_browser_packages.py
```

The generated files are written to `dist/`. The script clears the previous contents of that output directory before building.

## GitHub Actions

Workflow: [Build browser extensions](../.github/workflows/build-extension.yml).

- Runs on pushes to `main`, version tags (`v*`) and manual dispatch.
- The artifact is named `room-mute-hide-browser-packages`.
- Artifacts are retained for 30 days.
- A GitHub Release is created when a version tag is pushed.

To run a build manually: open **Actions → Build browser extensions → Run workflow**. To publish a release without creating a tag locally, select **Publish a GitHub Release from the current main branch** before starting the workflow. It uses the version from `extension/manifest.json` and creates the matching `v<version>` tag and release.

## Publishing a release

The tag must match the `version` field in `extension/manifest.json`.

For example, if the manifest version is `1.2.1`:

```bash
git tag v1.2.1
git push origin v1.2.1
```

The workflow validates the tag, builds all packages, then attaches the files in `dist/` to the GitHub Release.

## Package layout

```text
extension/                  Shared extension source
scripts/                    Build scripts
installer/                  Optional static browser picker
docs/                       User and maintainer documentation
.github/workflows/          GitHub Actions automation
dist/                       Generated packages (not committed)
```

## Important

- Chromium packages are separate archives, not separate browser-specific implementations.
- Firefox XPI is unsigned in CI and needs Mozilla signing for permanent installation.
- Safari is not part of this pipeline.
- The universal installer requires a published GitHub Release to retrieve package assets.
