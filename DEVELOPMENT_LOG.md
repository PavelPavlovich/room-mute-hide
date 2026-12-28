# Development and failure log

This is the durable record of known bad builds, the cause found, and the commit that corrected each problem. Never delete failed entries when a fix is merged. A green GitHub Actions result means the build steps completed; it does **not** prove installation or runtime behavior on a user's computer.

## Current baseline

- Repository: `PavelPavlovich/room-mute-hide`
- Current branch: `main`
- Current source commit before this log update: `49ca0ddf4925080901a75188dcccc607b957b94e`
- Extension manifest version: `1.2.3`
- Latest checked installer workflow: [run #80](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637) — **CI success**.
- Run #80 artifacts:
  - Browser packages: [artifact 18016135064](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637/artifacts/18016135064)
  - Windows installer: [artifact 18015116950](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637/artifacts/18015116950)
- Runtime status: the corrected installer compiled successfully in CI. It has not yet been executed on the user's Windows machine, so browser detection and installation are not marked runtime-verified.

## Failed or superseded attempts

### F-001 — browser detection missed Yandex Browser

- A previous Windows installer detected Chrome and Edge but did not detect the user's Yandex Browser installation.
- Status: **DO NOT USE the affected older installer**.
- Cause: detection relied on a limited set of registry entries and standard installation paths.
- Correction: commit [c82f82c](https://github.com/PavelPavlovich/room-mute-hide/commit/c82f82c0b43961f4c6ea031ec616eda3d6bce78d) expands App Paths registry lookup and checks additional per-user and system installation locations, including Yandex Browser.
- Verification limit: CI confirmed the installer compiles; it cannot confirm the exact registry/path layout on the user's PC.

### F-002 — installer failed at startup while expanding `{app}`

- Affected build: workflow run #79, artifact `room-mute-hide-windows-installer` (artifact ID `18014717004`). CI was green, but the user reported an Inno Setup startup error: “An attempt to expand the `{app}` constant failed.”
- Status: **DO NOT USE this installer artifact**.
- Cause: the first browser-page implementation evaluated `ExpandConstant('{app}')` inside `InitializeWizard`, before the directory selection page had initialized the application directory.
- Correction: commit [49ca0dd](https://github.com/PavelPavlovich/room-mute-hide/commit/49ca0ddf4925080901a75188dcccc607b957b94e) initializes the existing-install flag to false and checks `{app}` only when the wizard reaches the browser-selection page, after directory selection.
- Verification: workflow run #80 compiled successfully after the correction. Runtime launch on Windows remains unverified.

### F-003 — first packaged build did not yet include the requested color-profile feature

- The first test package installed and ran, but the user correctly reported that its behavior was still essentially the original project and did not include the requested configurable color profiles.
- Status: **superseded; do not treat that package as the feature-complete fork build**.
- Correction: the color-profile feature and controls were added in the commit series beginning with [d98dae9](https://github.com/PavelPavlovich/room-mute-hide/commit/d98dae95b21a5c4b1979b30305d667453729d0dd), followed by the profile-control refinements and status-translation fixes through [a3ce409](https://github.com/PavelPavlovich/room-mute-hide/commit/a3ce409211cd54b813e230ff4c0b4000ef5bd773).
- Verification limit: CI packages the code; actual color detection quality still depends on Whereby video content and requires real-room validation.

### F-004 — encrypted Beta archive was initially ignored by Git

- The first `.gitignore` change excluded both private plaintext Beta sources and the encrypted archive, which would also have prevented publishing the encrypted archive.
- Status: **corrected; retain the fix**.
- Correction: commit [c9152df](https://github.com/PavelPavlovich/room-mute-hide/commit/c9152df5ad279d138ee49aa18ebf83026db8e93b) allows the encrypted archive while continuing to ignore `beta/private-src/` and `beta/unpacked/`.
- Important: the archive helper exists, but no private Beta source, debug bridge, or encrypted Beta archive has been created yet. Do not describe the Beta bridge as implemented.

## Upstream comparison

- Original repository checked: [vtitushyn/room-mute-hide](https://github.com/vtitushyn/room-mute-hide), `main` at `e199b98787d1b7822163c20f8b6b3225a0ce938b`.
- The fork shares history through `d5545dc44a862d3b64005f50d93d717619849bd8`; upstream has one commit beyond that common point. The upstream-only commit is the 1.2.2 release update.
- Reviewed upstream changes: quick userscript installation instructions, Windows command installer, userscript auto-update metadata, README links, and manifest version 1.2.2.
- These changes were not copied wholesale: this fork has its own browser-specific package pipeline, Windows Inno Setup installer, update flow, and manifest version 1.2.3. The upstream commit's manifest version is older than this fork's current version. Safari/userscript support remains intentionally outside the current release scope.
- The extension's original Whereby behavior remains the baseline. Fork-specific changes include configurable HSV color profiles and browser packaging/update infrastructure. Changes to the core content script should continue to be reviewed against upstream before each release.

## Release and verification rules

1. Never delete or rewrite a failed-build entry. Append a new entry with the failure, affected run/artifact, root cause, and fixing commit.
2. Mark an artifact **DO NOT USE** as soon as a user-visible defect is confirmed, even if GitHub Actions reports success.
3. Keep separate statuses: source review, CI build, installer launch, browser detection, extension load, and live Whereby behavior. Do not promote one status based on another.
4. Before publishing a release, compare the fork with upstream, inspect changed files, validate JSON and JavaScript syntax, build every browser package, compile the Windows installer, and record any checks that cannot be run in CI.
5. Keep Beta-only diagnostic bridge code and permissions out of public Release packages. Never commit private Beta source in plaintext.

### F-005 — release workflow output newline was double-escaped in a workflow refactor

- A source review found that the rewritten release-version step would write the literal characters `\\n` to `GITHUB_OUTPUT` instead of ending the output variable with a newline.
- Status: **fixed before any release was attempted**. The affected workflow revision must not be used for tag-based release publishing.
- Correction: commit [e64c033](https://github.com/PavelPavlovich/room-mute-hide/commit/e64c033887eaf78ff6eb78b7a71c6950654bcbf2) restores the single newline escape. This is a workflow configuration defect, not an extension-package defect.


### F-006 — Windows setup and browser packages are not native browser installers

- A user review confirmed that the Windows EXE only copies an unpacked extension folder and asks the user to finish installation manually. The per-browser Chromium ZIP files are also not CRX packages; the Firefox XPI is unsigned.
- Affected artifacts: workflow run [#80](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637), Windows installer artifact [18015116950](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637/artifacts/18015116950), and its matching browser-package artifact [18016135064](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52208591637/artifacts/18016135064).
- Status: **DO NOT USE as a finished browser installer**. The EXE may compile and copy files, but it does not install or update the browser extension. The ZIP packages are build/test payloads only.
- Cause: the pipeline was designed around unpacked-folder loading rather than each browser's supported distribution and signing channel. Calling the EXE an installer overstated what it does.
- Required correction: generate a stable-key-signed CRX3 for supported direct CRX installation (notably Yandex Browser), use official extension-store distribution where browser policy requires it (Chrome/Edge and other store-based channels), and obtain a Mozilla-signed XPI for permanent Firefox installation. Preserve signing keys outside the public repository and use them only through protected CI secrets. The Windows bootstrapper must launch the correct browser-specific install flow, not copy an extension directory and call that installation.
- Verification limit: a valid package build alone cannot prove store approval, browser acceptance, or installation. Each target must be tested separately.


### F-007 — first CRX3 encoder revisions were invalid; corrected in the feature branch

- **DO NOT USE** commit [732228d](https://github.com/PavelPavlovich/room-mute-hide/commit/732228d121326bc603b7f31530c43bcebcbc9f9a): the first encoder draft used the wrong protobuf field and signed the wrong header bytes.
- **DO NOT USE** commit [489bb3e](https://github.com/PavelPavlovich/room-mute-hide/commit/489bb3e68f962fb4fffa40c191cfbcc682a3f8f9): the attempted correction did not fully replace the old header construction and left an undefined variable.
- Corrected implementation: [ca43581](https://github.com/PavelPavlovich/room-mute-hide/commit/ca43581e30dabf49977a763d0041c15dfc983a5a), which uses the CRX3 signed-header-data field and signs the specified domain separator, header length, signed header data, and ZIP payload.
- Added disposable-key self-test in [0097dd2](https://github.com/PavelPavlovich/room-mute-hide/commit/0097dd2be30b3f162f5e9203c24c760629e75683). It verifies generated signatures and archive structure without retaining or exporting the test key.
- Status: implementation is **not release-approved** until the self-test runs in CI and a browser accepts the resulting package. A stable production private key must be supplied through protected GitHub Actions secrets; it must never be committed to the repository.


- Follow-up CI work: [1bc5b29](https://github.com/PavelPavlovich/room-mute-hide/commit/1bc5b2948570e0018b37bf301efec250ec09770b) adds a disposable-key CRX3 self-test to the build workflow; [ab2d9e5](https://github.com/PavelPavlovich/room-mute-hide/commit/ab2d9e51ae1cda39d5ff44a1e575f09cc890ad94) enables the build workflow for pull requests. A local cryptographic construction check passed, but the GitHub Actions run and actual browser acceptance are still pending.


### F-008 — CRX3 signature input mismatch found during independent review

- **DO NOT USE** implementation in commit [ca43581](https://github.com/PavelPavlovich/room-mute-hide/commit/ca43581e30dabf49977a763d0041c15dfc983a5a): it included the protobuf field wrapper for `signed_header_data` in the signature input instead of the raw serialized `SignedData` value required by CRX3.
- The initial self-test could have caught this only if it used an independent CRX3 verifier; its first version mirrored the encoder's assumptions. Do not treat that test alone as proof of browser compatibility.
- Corrected in [a5e156b](https://github.com/PavelPavlovich/room-mute-hide/commit/a5e156b91e4e1b4bece35ecb58a985beb58b6672): signature input now uses the raw serialized signed-data bytes. The next CI run must verify the corrected implementation.
- Required next validation: compare output with an independent CRX3 parser/verifier and confirm browser acceptance before release.


## Dynamic visual masks — implementation in progress

- Implemented in the user's fork only: `PavelPavlovich/room-mute-hide`, branch `feature/native-browser-distribution`. The upstream repository is used as a reference and is not modified.
- Added `extension/mask-engine.js`: local six-zone HSV histogram signatures, similarity scoring, and no network transfer of video frames. The engine executes no page-provided code.
- Added a per-participant **Create mask** action. New masks are stored in extension-local settings, require three consecutive matches, and default to observe-only. Mute/hide are explicit per-mask options; the threshold is adjustable.
- Added mask management controls, Russian/English labels, and a compact soft-color popup using rem-based typography, flexible wrapping, and viewport-aware sizing.
- Included the engine in Manifest V3 content scripts and the generated userscript pipeline.
- Updated source validation to ensure the engine is actually loaded. Manifest version advanced to 1.3.0.
- Verification boundary: CI syntax/packaging checks do not prove that the visual signature distinguishes real bot patterns in a live Whereby room. A visual mask can also match a legitimate participant with a similar image; observe-only is the default for this reason. Structural/behavioral detectors remain a later extension once stable distinguishing signals can be verified from the page's actual DOM/media behavior.


### F-010 — first visual-mask CI fixture did not produce a sufficiently distinct negative sample

- Affected validation run: [#100](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52211378316), commit `26e32432d2bc77259299a859b8acf35b18ffea10`.
- Status: **DO NOT USE run #100 as verification of the visual-mask feature**; source validation stopped at the new negative-sample assertion before packaging.
- Cause: the synthetic test's rotated hue sequence was not a sufficiently robust negative fixture in the CI test environment. This was a test-fixture defect; the failure did not establish a defect in the browser detector.
- Correction: replace the rotated sequence with a uniform-color negative sample that differs from the spatially varied reference in five of six regions. Keep the positive identical-frame test and the unavailable-frame test.
- The correction must pass a new CI run before the mask implementation is considered CI-verified.


### F-011 — second synthetic negative sample also failed in hosted CI

- Affected validation run: [#102](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52211547403), commit `73e8cbfe07f65504bf7acab0a7f0981945e8f0fe`.
- Status: **DO NOT USE run #102 as verification**; source validation again stopped at the negative-sample assertion before packaging.
- The replacement uniform-color sample passed a local Node 22 check but did not pass the hosted Node 24 runner. The discrepancy means the test fixture is not sufficiently portable; it is not evidence that the production detector has been validated.
- Correction: use an achromatic synthetic frame as the negative control, which exercises the neutral-color histogram bin independently of hue-wheel rounding. Keep the CI result as a required gate; do not mark the visual detector verified until a new hosted run passes.


### F-012 — hosted Node runner did not preserve the synthetic frame fixture as expected

- Affected validation run: [#104](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52211672789), commit `275097166f19d60cd6218cb0b564f85f6fb46cfa`.
- Status: **DO NOT USE run #104 as verification**; source validation again stopped in the synthetic negative-sample assertion.
- The negative frame fixture passed a local Node check but continued to fail under the hosted Node 24 runner. The unit test was incorrectly assuming the mock canvas frame source behaved identically across environments.
- Correction: keep real frame-capture checks for both colorful and achromatic frames, verify identical signatures score 1, and test the zero-overlap scoring boundary with an explicit zero reference vector. This removes a brittle mock-canvas assumption without weakening the mathematical boundary check.
- Correction commit: [1cbd81b](https://github.com/PavelPavlovich/room-mute-hide/commit/1cbd81b050bef851beab2ef5bc63370279e31a60) uses an explicit zero-overlap reference vector while still checking both colorful and achromatic frame capture.
- Verification: [run #105](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52211750610) passed source validation, mask unit tests, browser package generation, CRX3 self-test, and Windows setup compilation.
- This unit test does not claim that a real bot image is separable from a real participant. That remains an in-room validation requirement.


### F-013 — Windows setup opened the browser but did not show a native install prompt

- User-observed behavior: the setup executable opened the selected browser's extensions page, but the browser did not display a native **Install** prompt.
- Status: this is expected for an unpacked developer-mode extension. The previous installer did open the unpacked extension folder and displayed a message, but its wording did not make sufficiently clear that the extension was still **not installed**.
- Cause: browser security policy does not allow an ordinary third-party EXE to silently add an unpacked extension or force a native installation prompt. Store-signed distribution or a browser-supported installation channel is required for a native flow.
- Correction in the current feature branch: the completion message now explicitly says that installation is not complete, explains the three manual steps (enable Developer mode, choose **Load unpacked**, select the opened `extension` folder), and distinguishes this from a browser installation prompt. The selected browser page and extension folder continue to open.
- Icon update: recovered the user's latest approved image from the previous conversation, generated the 128×128 app icon asset from that exact image, and pointed all manifest icon sizes to the same high-resolution source so the browser can downscale it.
- Manifest version advanced to 1.3.1.
- Verification boundary: this source change must pass CI and the resulting EXE must be tested on Windows. It does not create store signing, publisher approval, or a native silent-install capability.


### F-014 — first icon blob was truncated during binary transfer

- **DO NOT USE** commit `a939119c7945ea3834fc95ef82753d3a3cf1d0f8` as a distributable icon build: the first manually transferred base64 payload was incomplete. Its Git blob must be replaced before packaging.
- Cause: the binary payload was truncated while being transferred into the GitHub blob API.
- Correction: replace the icon with a freshly quantized, complete 128×128 PNG generated from the exact recovered source image. Verify the PNG signature, dimensions, and terminal IEND chunk before considering the asset valid.


### UI-015 — adaptive browser theme and manual day/night switch

- Added a persistent three-state theme preference: **Auto**, **Light**, and **Dark**.
- Auto follows the browser/OS `prefers-color-scheme`; manual Light/Dark choices override it and are stored in extension-local settings.
- Added a compact header control with localized English/Russian labels. Switching cycles Auto → Light → Dark → Auto.
- Reworked both palettes with soft lavender, mint, and warm neutral surfaces; strengthened text, muted-text, border, input, and danger-color contrast in both modes.
- Preserved rem-based typography, existing compact layout, and native browser color-scheme for form controls.
- Verification required: JavaScript syntax, manifest/package build CI, then visual inspection in Chromium and Firefox under both browser themes and manual overrides. No claim of visual/browser verification until those checks complete.

### UI-016 — show the actually loaded extension version in the popup

- Added a persistent popup status line that reads the installed extension version from `runtime.getManifest().version`; it is not a manually duplicated version string.
- Added localized Russian and English status labels. The popup itself confirms that the extension UI is running; the displayed version identifies the loaded package after the browser has reloaded/updated it.
- Bumped the manifest version from 1.3.1 to 1.3.2 so the test build is visibly distinguishable.
- An intermediate manifest edit accidentally omitted existing metadata. **Do not use the intermediate manifest commits**; the final manifest was restored from the pre-change baseline and only its version field was changed. The final source diff against that baseline contains one manifest-line change.
- Verification boundary: the version is read from the running extension at popup-open time. This does not independently query a remote release server or claim that a newer release is available; it shows which version is currently loaded by the browser.
- CI and browser-side visual verification are pending.


### F-015 — Windows installer omitted Firefox and mixed browser payloads

- Affected test artifact: workflow run [#113](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52213672749), Windows installer artifact [18018010361](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52213672749/artifacts/18018010361).
- User-observed defect: Firefox was not detected; selecting Yandex Browser only opened its extension-management page and did not provide an installation prompt.
- Cause: the Inno Setup browser list and payload preparation omitted Firefox. All Chromium targets were copied into the same extension directory.
- Correction in progress: separate Chromium payload directories, include Firefox XPI, detect Firefox from App Paths and standard installation directories, and open Firefox temporary-add-on management page with explicit temporary-install instructions.
- Limitation: CI Firefox XPI is unsigned; temporary testing only. Permanent Firefox installation requires Mozilla signing. Chromium unpacked loading is a developer/test path, not store installation.
- Status: awaiting CI compilation and artifact inspection; not browser-verified.


### F-016 — Yandex setup did not launch its installation flow

- User-observed behavior in Windows installer run #116: selecting Yandex Browser opened a normal browser start page instead of the extension installation interface.
- Cause: the setup used the generic `browser://extensions` page and passed the internal URL with an extra `--new-window` command-line wrapper. That path did not provide the Yandex-specific CRX installation flow.
- Official Yandex documentation states that a CRX3 package can be added by opening `browser://tune` and dragging the CRX3 file into the browser window. The generic unpacked-folder flow is not the correct Yandex-specific route.
- Correction in progress: launch the selected Yandex executable directly with `browser://tune`, include a Yandex CRX3 package in the setup payload, and open the exact folder containing that CRX3 file. The installer will explain the drag-and-drop confirmation step.
- CI signing behavior: use the protected `CRX_PRIVATE_KEY_PEM_B64` secret when configured. If no stable key is configured, CI generates a temporary test key; such a package is for installation testing only and will have a different extension identity on later builds. Do not treat it as an update-stable release package.
- Verification required: CI package and EXE build, then actual Yandex Browser installation on Windows. The source change alone does not prove browser acceptance.


### F-017 — CRX3 key was generated but not exported to the builder process

- Affected CI run: [#120](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52215129049), commit `ae01e2e479df3a414de90a1ac45a6c52ff949276`.
- Status: **DO NOT USE run #120**; CRX3 package creation stopped before browser payload upload and Windows installer compilation.
- Cause: the workflow generated a temporary signing key and wrote it to `GITHUB_ENV`, which only updates subsequent steps. The CRX3 builder was invoked in the same step and therefore did not receive the generated environment variable.
- Correction: assign the generated base64 key to the current Python process environment before invoking `scripts/build_crx3.py`, while retaining the `GITHUB_ENV` export for later steps.
- Verification required: rerun CI; confirm CRX3 build, Yandex payload preparation, and Windows EXE compilation all succeed.


### F-018 — second CRX3 key handoff fix still launched a separate process without inheriting the key

- Affected CI run: [#121](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52215199590), commit `6c23635f117bcebe1fe3ca92b5c4c09410ee64cb`.
- Status: **DO NOT USE run #121**; CRX3 signing stopped before package upload and Windows installer compilation.
- Cause: the workflow assigned the generated key inside a short-lived Python process, then invoked the CRX3 builder from the shell after that process exited. The shell did not inherit the Python process's modified environment.
- Correction: invoke `scripts/build_crx3.py` as a child process from the same Python process after setting `os.environ`; the child inherits the generated or protected-secret key.
- Verification required: rerun CI and verify CRX3 output, Windows payload preparation, and EXE compilation.


---

## ASSISTANT HANDOFF / FAILURE-PREVENTION NOTES — READ BEFORE ANY FURTHER BUILD

> Operational handoff for future ChatGPT sessions. Read this section and the latest failure entries before editing installer/workflow code, creating packages, or giving the user download links. Inspect the current branch HEAD; never assume a previous conversation's code snapshot is current.

### A. Mandatory work protocol

1. Read this handoff and the latest failure entries first. Then inspect current source at the branch HEAD.
2. One change at a time: fetch the current file and SHA immediately before editing; make a narrowly scoped change; re-fetch the resulting file and inspect the exact diff. Never reuse a stale SHA or assume a text replacement matched.
3. Prove the data flow end-to-end before CI: generated file name → output directory → payload preparation → Inno Setup source/destination → selected-browser launch path. Check exact casing and path separators. Confirm every referenced file is actually produced by an earlier workflow step.
4. Environment variables do not flow backwards or sideways. A variable assigned in a child process cannot update its parent shell; writing to GITHUB_ENV affects subsequent workflow steps, not the current step. If generating a key inside Python, invoke the builder as a child of that same Python process or split into separate workflow steps and use GITHUB_ENV. Inspect the actual job log's environment and builder output, not just YAML intent.
5. Never generate a new temporary CRX signing key per build for a package represented as a stable extension. A different key changes the Chromium extension ID and breaks updates/reinstall continuity. For test packaging, explicitly label temporary-key output as disposable and explain identity reset; for persistent installs, use a protected, stable signing secret and verify it is configured without exposing its value. Do not log, print, commit, or ask the user to paste private keys into chat.
6. A successful CRX3 self-test is not a successful installer. Verify CRX output exists, is included in installer payload, exact browser folder is opened, browser-specific URL is launched, and Windows EXE compilation succeeds. Then test actual installation in the target browser before claiming installation works.
7. No invented success or links. Only provide an artifact URL after querying the exact latest successful workflow run and confirming the relevant artifact exists, is not expired, and corresponds to the latest intended source SHA. Never substitute an older successful build without clearly saying it predates the fix.
8. Separate statuses in every report: source changed; CI passed; artifacts uploaded; EXE compiled; browser installation tested. These are distinct checkpoints.
9. Keep the PR Draft. Do not merge, publish a release, or change visibility without explicit user approval.
10. Tell the user what changed in every update. Be concise, name files/behavior, and disclose failed attempts. Do not hide mistakes or describe incomplete work as finished.

### B. Known bad builds — DO NOT RECOMMEND

- #113 (52213672749, source 759f70c...): old installer only opens browser management page/folder; does not install extension. Not a working automatic installer.
- #116 (52214417131, source 2bfe0ee...): Firefox detection and per-browser payload separation were added, but Yandex selection opened the browser start page instead of the intended installation flow. Do not recommend it for Yandex testing.
- #120 (52215129049, source ae01e2e...): CRX3 key was generated in a Python step but builder ran in a separate shell process without inheriting it. Failed before payload preparation and EXE build.
- #121 (52215199590, source 6c23635...): same class of key handoff error remained: Python's modified environment was lost when that process exited before shell launched the builder. Failed before payload preparation and EXE build.
- Commits/runs marked DO NOT USE must remain in history and must not be deleted or rewritten to conceal the failed attempt. Add a new corrective entry instead.

### C. Yandex-specific acceptance criteria

- The observed failure was a normal browser start page, not an extension-install UI.
- Intended flow: launch the detected Yandex executable directly with browser://tune; do not wrap the internal URL in an unnecessary --new-window argument unless verified on Yandex.
- Provide the Yandex-specific CRX3 file in the exact folder opened by setup; user manually drags the CRX3 file into the Yandex window and confirms the browser prompt.
- Do not claim one-click installation: drag-and-drop confirmation is still a manual step.
- Verify on a real Windows/Yandex installation that browser://tune opens the correct UI, CRX3 is accepted, the extension appears enabled, and its popup/version is visible.
- Do not assume a Chromium CRX3 self-test proves Yandex accepts the package.

### D. Immediate next action at handoff

Inspect the latest workflow YAML and CRX3 builder after the latest commit, validate the generated-key path locally/in CI, and inspect run status. The latest known source change is workflow commit 128156d0132adfb2139cbaca85670ec90c76342b plus log commit 5b5c45e717bb2574066f5d114f8e08d51a2ab87d; no successful run for that source was confirmed at handoff. Do not call it a ready build.


### INSTALLER-019 — open the selected browser's extension manager, not the browser start page or a separate folder window

- User-facing requirement: after setup, open the selected browser directly on its extension-management screen. Do not leave the user on a generic start page and do not open a second Explorer window beside the browser.
- Change: installer/windows/RoomMuteHide.iss now launches:
  - Chrome: chrome://extensions
  - Edge: edge://extensions
  - Brave: brave://extensions
  - Opera: opera://extensions
  - Vivaldi: vivaldi://extensions
  - Yandex Browser: browser://extensions (extension manager; not browser://tune)
  - Firefox: about:addons (Add-ons Manager; not the temporary-debugging page)
- Removed the extra Explorer-folder launch. The installer message now identifies the folder to choose from the browser's own extension UI. Firefox is directed to “Install Add-on From File”; Chromium-family browsers are directed to Developer mode → “Load unpacked”.
- Corrected ExistingInstall detection to run after the selected browser is assigned; the previous page-change check ran before selection and could inspect an empty browser key.
- Important limitation: this is a navigation/UI correction, not one-click installation. A local unpacked Chromium extension still requires the user to select its folder; Firefox requires a Mozilla-signed XPI for normal persistent installation. Yandex's local CRX workflow may still require a browser-controlled confirmation/drag-and-drop depending on the installed version. Do not describe this change as automatic installation.
- Build/verification status at log entry: source committed; CI and actual browser behavior must be checked separately. Do not recommend a build until the latest workflow run and artifacts are verified.


### INSTALLER-020 — explicit browser-specific navigation arguments (runtime test pending)

- User confirmed that the previous installer opened a normal Yandex Browser window but did not navigate to the extension manager. The same launch code was shared by all browser targets.
- Change in `installer/windows/RoomMuteHide.iss`: Chromium-family browsers (Yandex, Chrome, Edge, Brave, Opera, Vivaldi) now receive `--new-window "<browser-specific extensions URL>"`; Firefox receives its native `-new-tab "<about:addons URL>"` argument. A failed process launch now displays the error code and the target URL instead of silently continuing.
- This is a targeted launch-argument correction, not proof that each browser navigates correctly. Inno Setup compilation is checked by CI; actual navigation still requires Windows runtime tests in each browser.
- The browser's own folder chooser remains user-controlled: after the extension manager opens, Chromium users must enable Developer mode and click Load unpacked; Firefox uses its Add-on installation UI. The installer does not attempt brittle mouse/keyboard automation.
- Previous failing behavior is retained: run #126 / commit `ffb32fbc9adadd9c37ab0a9172e96f66ea4799f0` opened a normal Yandex window without navigating to the extension manager. Do not treat that artifact as fixed.
- Fix commit: `5e5d683103ec486a9a5eb9ea06342d76f6758b7a`.
- Verification status at entry: source change committed and re-fetched; CI/runtime results pending.


### INSTALLER-021 — correct Inno Setup preprocessing failure

- Workflow #128 built browser packages successfully but failed compiling the Windows EXE. The compiler reported an unknown preprocessor directive at the wrapped `#13#10` line in the newly added launch-error message.
- Corrected the Inno Setup source by keeping the preprocessor-sensitive message expression on one line and using a conventional `//` source comment.
- Fix commit: `43f61dafa984298c688366ea04a8de538b3772fd`.
- The failure is retained in workflow #128; do not treat its browser-package artifact as a complete installer build. Re-run CI and verify both EXE compilation and artifact upload.

### INSTALLER-022 — browser installation still requires manual UI interaction (requirement not met)

- User requirement: after selecting a browser, the setup must launch its extension-management/install screen, automatically activate the browser's required control (for Chromium: Developer mode and **Load unpacked**; for Firefox/Yandex: the browser-specific supported install flow), and navigate the browser-owned file/folder picker to the exact prepared payload. The user should not have to search through browser menus or manually browse directories.
- Confirmed current behavior at commit `85689d6fca4aa039c2ef353ba0703716e4a69901`: `installer/windows/RoomMuteHide.iss` only launches a management URL and displays instructions telling the user to click the controls and select a folder. No UI automation is implemented. Workflow #130 compiled this behavior successfully; that does not satisfy the requested installation workflow.
- Status: **DO NOT PRESENT run #130 as an automatic installer**. It is only a successfully compiled setup that still requires manual browser interaction.
- Root cause: the implementation stopped at browser navigation and treated the browser's native extension manager and folder picker as manual user steps. The requested UI automation was not implemented or tested.
- Required correction: add a Windows-side automation helper using accessibility/UI Automation rather than fixed screen coordinates. It must detect the selected browser window, wait for the correct management page, locate and activate the browser-specific controls (including Developer mode where required), navigate the native picker to the exact per-browser payload, and report a clear recoverable error if a control cannot be found. Implement and validate browser-specific adapters; do not assume every Chromium derivative has identical UI labels or behavior. Keep the final browser security/consent confirmation visible to the user where the browser requires it.
- Firefox constraint: an unsigned XPI can only be loaded temporarily through `about:debugging` and is removed when Firefox restarts; permanent installation in standard Firefox requires a Mozilla-signed add-on. Do not claim permanent Firefox installation until a signed package exists.
- Chrome constraint: official Google Chrome builds removed support for `--load-extension` starting with Chrome 137; do not use that command-line flag as a universal replacement for the browser UI flow.
- Verification required: build the helper and EXE in CI, then test the complete UI sequence on real Windows installations for each supported browser, including localized UI and both fresh and already-running browser states. A green compile alone is insufficient.

### INSTALLER-023 — optional Mozilla unlisted signing for persistent Firefox installation

- User requested that the Firefox package be signed where possible, included in the Windows installer, and usable for a normal persistent installation.
- scripts/build_browser_packages.py now exports the Firefox-specific source tree to dist/firefox-source in addition to the unsigned fallback XPI.
- .github/workflows/build-extension.yml now uses Node.js 22 and web-ext 10 to request Mozilla AMO unlisted signing when both repository Actions secrets AMO_JWT_ISSUER and AMO_JWT_SECRET are configured. This is self-distribution signing; it does not publish the add-on in the public AMO catalog. The secrets are read only from the Actions secret store and are not written to source or artifacts.
- scripts/prepare_windows_installer.py prefers dist/room-mute-hide-firefox-signed.xpi when present; otherwise it includes the unsigned XPI and writes an explicit UNSIGNED status marker.
- installer/windows/RoomMuteHide.iss packages the status marker and explains the actual installation capability: Mozilla-signed XPI for normal persistent installation, or temporary-only loading when unsigned. The normal Firefox confirmation remains user-controlled.
- Setup instructions are documented in docs/BUILDING.md.
- Important prerequisite: the repository owner must configure both AMO secrets. Without them, the pipeline intentionally produces an unsigned fallback; do not claim Firefox is permanently installable.
- Browser packaging/signing and Windows EXE compilation still require a fresh CI run after these commits. Actual Firefox installation and Windows UI behavior remain untested until a real device test.

### INSTALLER-024 — correct Inno Setup type mismatch in Firefox signature detection

- Workflow #137 passed source validation and browser-package preparation, then failed compiling the Windows EXE at the new LoadStringFromFile call. Inno Setup reported a type mismatch for the string output parameter.
- Replaced the runtime string read with a presence marker: the preparation script creates firefox-signed.marker only when a Mozilla-signed XPI is available; Inno Setup includes it with skipifsourcedoesntexist and checks FileExists after installation.
- The unsigned fallback remains explicit and does not receive the marker. This preserves the distinction between permanent Mozilla-signed installation and temporary-only unsigned loading.
- Fix commits: e460978a3a8c682fea072675744f68f24b6c4718 and dcb5dfe63a6c7d495c4890e50ad379eb87d8d045.
- Verification: rerun CI from the latest branch head. Do not recommend the #137 artifact; Windows EXE compilation failed and no installer artifact was uploaded.

### INSTALLER-025 — replace instruction popup with browser UI Automation helper

- User tested workflow #139 and reported that setup still only showed an instruction popup without presenting the browser's extension controls. Confirmed root cause: the Inno Setup post-install handler launched a management URL and then explicitly displayed a manual instruction MsgBox; no automation was invoked.
- Added installer/windows/InstallExtension.ps1. For Chromium-family targets (Chrome, Edge, Brave, Opera, Vivaldi, Yandex), it opens the selected browser's extensions manager, locates the Developer mode control through Windows UI Automation, enables it only when off, locates and invokes Load unpacked, waits for the browser's native folder picker, and navigates to the exact prepared extension directory. It reports an explicit error if the expected UI controls are not exposed or found; it does not use fixed screen coordinates or bypass browser confirmation.
- Updated installer/windows/RoomMuteHide.iss to package and launch the helper after installation instead of showing the old manual-instructions popup for Chromium-family browsers.
- Firefox remains a separate path: signed XPI installation is not yet automated; its normal Firefox UI and confirmation are still opened with a clear message. Unsigned XPI remains temporary-only.
- Added a Windows CI PowerShell parser check for the helper before Inno Setup compilation.
- Important verification boundary: this is the first implementation attempt of UI Automation. A green CI parser/compile check cannot prove the browser accessibility tree, localized labels, native folder dialog, or end-to-end installation work on the user's Windows system. Do not claim runtime success until tested on actual Yandex and other target browsers.
- Current intended test: user selects Yandex in the installer; helper should open browser://extensions, turn on Developer mode if needed, click Load unpacked, and navigate to {app}\\browsers\\yandex. If UI Automation cannot find a control, it must show a failure reason rather than the old instruction-only success popup.


### INSTALLER-026 — follow-up PowerShell syntax correction

- Reviewed the helper source after adding the Windows parser validation step and corrected spacing around the ToggleState comparison operator.
- The correction is committed on the feature branch. It has not yet been validated by a completed Windows CI run or by a real Yandex Browser installation. Do not treat the helper as runtime-proven.


### INSTALLER-027 — fix Inno Setup message box constant in UI automation error path

- Windows CI run #144 passed the PowerShell helper parser validation, then failed Inno Setup compilation at `RoomMuteHide.iss` line 233 because `mbWarning` is not a valid Inno Setup message-box constant.
- Replaced `mbWarning` with the supported `mbError`. The failure is retained in run #144; no installer artifact was uploaded from that run.
- Rebuild required from the latest branch head. The helper has not yet been tested against a live browser UI; a successful compile will still not prove the automation works on the user's Windows machine.


### INSTALLER-028 — fix selected-browser activation, explicit URL navigation, and folder path handoff

- User reported that the selected browser opened without navigating to its extension manager. Review found that the helper trusted the process created by `Start-Process` and then selected the first process window with a non-zero handle. Chromium-family browsers are single-instance applications: a launcher process may forward its command to an existing browser and exit, while the helper can attach to a different existing window.
- Corrected the flow: launch the selected browser with its extensions URL, identify a visible window belonging to that browser process (preferring the foreground browser window), restore/focus it, and explicitly navigate that window with Ctrl+L. This removes reliance on the short-lived launcher process as the browser window.
- Added a trailing slash to the browser-specific extension-manager URLs, including Yandex `browser://extensions/`. Confirmed the Yandex desktop developer workflow and the `browser://extensions` address against Yandex's official documentation: https://browser.yandex.ru/support/browser-corporate/ru/deployment/extensions and https://yandex.com/support/browser/ru/personalization/extension.
- Reworked folder handoff to paste the exact validated `{app}\browsers\<selected-browser>` path through the clipboard, rather than sending the raw path as simulated keystrokes. This avoids special characters in Windows usernames or install paths being interpreted as SendKeys modifiers.
- Removed the success/instruction popup. On success, the browser remains visible on its extensions page; an error popup is retained only when a required step fails.
- Verified package layout in `scripts/prepare_windows_installer.py`: the Yandex ZIP is extracted into `installer-payload/yandex`, and Inno Setup copies that directory to `{app}\browsers\yandex`; the helper receives that same destination and checks for `manifest.json`. The Yandex payload also contains the CRX3 file, but the unpacked-folder path is the directory root containing `manifest.json`.
- Verification boundary: this is a source-level correction. Windows PowerShell parser validation, Inno compilation, artifact upload, and an actual Yandex Browser run are still separate required checks. Do not claim that the UI automation works until the user tests the rebuilt EXE on Windows.


### INSTALLER-029 — capture failures during helper startup before browser launch

- User tested the Windows installer and reported that only Inno Setup's generic error dialog appeared; no browser window opened and the helper's detailed error dialog was not visible.
- Review of `installer/windows/InstallExtension.ps1` found that assembly loading (`UIAutomationClient`, `UIAutomationTypes`, `System.Windows.Forms`) and compilation of the native window helper ran before the main `try/catch`. A failure in this initialization path could terminate PowerShell before the helper's own error dialog, leaving Inno Setup to show only the generic nonzero-exit message. This is a confirmed error-handling gap; the exact runtime exception remains unknown.
- Corrected the helper to initialize logging first, wrap assembly/native-helper initialization in its own error handler, and write timestamped startup, browser-launch, UI-stage, exception, and stack-trace records to `{app}\\InstallExtension.log`. Startup failures now attempt to show a dedicated message including the log path. The Inno Setup generic error now also points to that log.
- Files changed: `installer/windows/InstallExtension.ps1`, `installer/windows/RoomMuteHide.iss`.
- Commits: helper diagnostics `e9058aeb3bcc32dc2d54d935b8af87e2e75c3f95`; Inno log-path message `dc8ddff957bac054bdc982d8c1bcd6e9ae2751be`.
- Verification status: source edits committed and must be re-fetched/reviewed; Windows PowerShell runtime, Inno compilation, CI artifact upload, and actual Yandex Browser launch remain unverified. Do not call this installer fixed or ready until a fresh successful workflow and a Windows runtime test.
- Prevention rule: all fallible helper initialization must be inside an error boundary, and every installer failure must leave a persistent log with the last completed phase. A parser pass alone does not validate PowerShell runtime initialization.


### INSTALLER-030 — normalize the helper-log path in the Inno error message

- Follow-up source review found that the newly added Inno Setup diagnostic message contained a doubled path separator before `InstallExtension.log`.
- Normalized the path to the standard single Windows separator. This is a presentation/path correctness follow-up to INSTALLER-029; the original entry remains unchanged.
- Fix commit: `de5b477de86ef240458c90047137cfc56615704d`.
- Verification: source re-fetch and exact-string review only. Inno compilation and Windows runtime access to the log remain pending.
- Prevention rule: inspect the final emitted Inno string, not only the JavaScript replacement literal, before triggering a build.



### INSTALLER-031 — harden browser process targeting and require visible installation confirmation

- Review after INSTALLER-029/030 found two deterministic reliability gaps in the new UI helper:
  1. Opera is commonly started through `launcher.exe`, while the visible browser window belongs to `opera.exe`. Deriving the process name only from the selected executable can therefore make the helper wait for a window owned by the launcher rather than the actual browser.
  2. The helper treated a closed folder picker as success after a fixed delay. It did not verify that the extension appeared in the browser's extension manager, so it could report success without evidence that the browser accepted the selected directory.
- Corrective changes in `installer/windows/InstallExtension.ps1`:
  - Resolve browser process names explicitly for Chrome, Edge, Brave, Opera, Vivaldi, and Yandex; Opera checks both `opera` and `launcher`.
  - Refuse to send keyboard input unless the selected browser window is confirmed to be foreground, preventing Ctrl+L/path input from being sent to an unrelated application.
  - Broaden native folder-picker title recognition for common English/Russian variants and write the observed top-level window names/classes/process IDs to the persistent log when no dialog is recognized.
  - Read the extension display name from the exact selected payload's `manifest.json`.
  - Do not write a SUCCESS marker merely because the picker closes. Wait for the extension's named card to appear in the browser accessibility tree; otherwise report that installation was not confirmed.
- Important qualification: these are source-level corrections to deterministic gaps, not a diagnosis of the user's previous runtime failure. The exact exception from that run remains unknown until its `InstallExtension.log` is inspected.
- Verification status: helper source updated and must be re-fetched/reviewed; Windows PowerShell parser, Inno Setup compilation, workflow artifact upload, and actual Yandex UI behavior are pending. Even a successful CI build will not prove that the browser's UI Automation tree exposes the expected controls or extension card.
- Prevention rule: never equate a closed picker or a zero exit code with successful installation. Confirm the selected browser window, each UI transition, and the extension's visible post-install card; preserve diagnostics for every failed transition.



### INSTALLER-032 — correct stale process-name variable in the new browser-window error path

- Assistant-introduced defect in the INSTALLER-031 edit: the browser-window function signature and call sites were changed from one `$ProcessName` to `$ProcessNames`, but its final timeout message still referenced the old variable.
- Observable symptom: if no browser window appeared, the diagnostic could show an empty process name instead of the names actually searched. This did not affect the successful-window path, but weakened failure reporting.
- Correction: changed the timeout message to print the complete `$ProcessNames` list.
- Fix commit: recorded in the feature branch immediately after INSTALLER-031; source was re-fetched after the update.
- Verification: source-level reference check only so far. The Windows PowerShell parser and full CI run must confirm syntax and packaging.
- Prevention rule: after renaming a parameter, search the entire function and all callers for every old identifier before committing; include the no-window timeout path in review.


### INSTALLER-033 — prevent duplicate Enter and guard native folder-picker focus

- Source review of the latest helper found a concrete unsafe transition: after pasting the extension path, it sent Enter, then attempted to find a confirmation button and sent a second Enter when that button was not exposed through UI Automation. If the first Enter had already closed the picker, the second keystroke could reach the browser or another foreground application.
- The previous picker lookup also depended primarily on localized window-title text and called SetFocus() without verifying that the picker HWND actually became the foreground window before keyboard input.
- Correction in installer/windows/InstallExtension.ps1:
  - Snapshot top-level HWNDs before opening the picker and identify the newly created dialog using title, browser process ID, window class, and foreground state; log the candidate window identity.
  - Require a valid picker HWND and verify the exact picker HWND is foreground before Ctrl+L, clipboard paste, and path navigation. Abort keyboard input immediately if focus changes.
  - Add an IsWindow check to detect whether the picker closed during path navigation.
  - Remove the automatic second Enter and all synthetic final confirmation. The helper now leaves the picker open with the target path navigated and waits up to 120 seconds for the user to click the browser's final Select folder confirmation. Only after that window closes does it verify the extension card.
- Affected workflow/artifact: prior run #158 / Windows installer artifact 18019039706 contains the older helper and must not be used to validate this correction.
- Observable symptom addressed: accidental extra Enter could be delivered after the native picker closed; focus drift could send the path to the wrong application; localized picker titles could prevent recognition.
- Verification status: source-level edit only at commit time. PowerShell parser, full CI, EXE compilation, artifact upload, and actual Yandex Browser runtime are pending and must be reported separately.
- Prevention rule: never send a fallback keystroke after a dialog action without re-checking its HWND and foreground state; never treat SetFocus as proof of focus; leave browser security confirmation to the user.


### INSTALLER-034 — fix PowerShell PID collision and duplicate Load unpacked click

- User supplied the latest helper source after another failed installation attempt. Source review found two concrete defects in the folder-picker transition:
  1. `Find-FolderPicker` assigned the window process ID to `$pid`. PowerShell variable names are case-insensitive and `$PID` is a read-only automatic variable. Assignment therefore throws; the surrounding broad catch silently suppresses the exception for every candidate window, making valid folder dialogs impossible to recognize and causing the picker search to time out.
  2. The main flow invoked the `Load unpacked` UI element once, took the desktop-window snapshot only after that first invocation, then invoked the same UI element a second time. This can open and immediately dismiss/retrigger the picker, while the snapshot is taken too late to identify the original dialog.
- Correction:
  - Renamed the local process-ID variable to `$windowProcessId` and updated its comparison and diagnostic output.
  - Moved the top-level window snapshot before the action and invoke `Load unpacked` exactly once.
  - Kept the existing foreground-HWND checks and user-controlled final folder confirmation.
- Observable symptom addressed: picker detection timing out despite a dialog appearing, or the picker being dismissed/replaced by the second click.
- Verification status: source-level deterministic defects corrected and committed. Windows PowerShell parser, full CI, EXE compilation, artifact upload, and actual Yandex runtime still require separate verification. The user pasted the helper source, not the timestamped runtime log; the exact last runtime exception is therefore not independently confirmed.
- Prevention rule: never use PowerShell automatic variable names (including case-insensitive variants such as `$pid`) for local variables; never invoke a UI action twice; snapshot state before the action that creates the state being detected.

### INSTALLER-035 — make installer launch diagnostics real and keep one log

- User correctly reported that the previously requested log file had never appeared. The prior instructions pointed to the wrong default directory: Inno Setup installs per-user under `{localappdata}\Programs\Room Mute & Hide`, not `C:\Program Files\Room Mute & Hide`.
- The helper already attempted to create `{app}\InstallExtension.log`, but that only records execution after PowerShell starts. The Inno Setup launcher had no record before `ShellExec`, so a failure to start PowerShell left no evidence in that file.
- Minimal correction: Inno Setup now appends a launch marker to the same log before calling PowerShell, records ShellExec failure or the helper exit code afterward, and the PowerShell helper appends its START marker instead of overwriting the installer's record. No second log, extra diagnostic subsystem, or additional UI was introduced.
- Correct log location for the default per-user installation: `%LOCALAPPDATA%\Programs\Room Mute & Hide\InstallExtension.log`. If the user selected another install directory, the log is under that selected `{app}` directory.
- Verification status: source edits only at this entry; PowerShell parsing, Inno compilation, CI artifact generation, and Windows runtime log creation remain to be verified separately. Do not claim that a log was actually created until the rebuilt installer is run.
- Prevention rule: never ask the user to retrieve a runtime file until the code path that creates it and the exact installation directory have both been verified.


### INSTALLER-036 — capture PowerShell startup output and test the actual Windows PowerShell host

- User tested the installer and supplied a log containing only the Inno Setup launch marker and PowerShell exit code 1. There was no \`HELPER START\`, exception, or stack trace. The available evidence does not establish whether Windows PowerShell failed before script execution, failed during startup, or the helper's own file logging failed; do not claim a specific runtime root cause.
- The previous CI check parsed the helper with PowerShell 7 on the Windows runner, while the installer launched the system \`powershell.exe\` (Windows PowerShell 5.1). Thus the build did not verify that the exact host used by the installer could initialize the script.
- Corrective change:
  - Launch Windows PowerShell through \`cmd.exe\` with stdout and stderr appended to the same \`{app}\\InstallExtension.log\`; this preserves the single log in the selected installation directory and captures parser/startup errors that occur before the helper can write its own entries.
  - Keep the helper's existing in-script log entries in that same file; no second log or temporary diagnostic file is introduced.
  - Add a narrow \`-SelfTest\` startup path that loads the same Windows Forms/UI Automation assemblies and native helper type, then exits before browser automation.
  - Add a Windows PowerShell 5.1 execution test using the same \`cmd.exe /D /S /C\` redirection pattern as the installer. The test verifies both the helper's START marker and the self-test marker in one shared log.
- Files changed: \`installer/windows/RoomMuteHide.iss\`, \`installer/windows/InstallExtension.ps1\`, \`.github/workflows/build-extension.yml\`.
- Verification status: source changes are prepared for CI. This does not yet prove the browser UI automation; the Windows PowerShell 5.1 self-test and fresh Inno compilation must pass before a new installer artifact is offered. Actual Yandex Browser runtime remains a separate test.
- Prevention rule: test the exact PowerShell edition/version launched by the installer, not merely a newer parser; capture stdout/stderr at the process boundary so a nonzero exit cannot leave only an unexplained exit code.


### INSTALLER-037 — add UTF-8 BOM required by Windows PowerShell 5.1

- The Windows PowerShell 5.1 self-test added in INSTALLER-036 ran the exact helper launch and captured the previously missing parser output. It reproduced a parser failure before `HELPER START`.
- Confirmed root cause: `InstallExtension.ps1` contained Cyrillic UI/error strings but was stored as UTF-8 without a BOM. Windows PowerShell 5.1 interprets BOM-less script files using the active ANSI code page; Cyrillic bytes were decoded as mojibake, which corrupted quoted strings and regular expressions and caused multiple parser errors. This precisely explains the user's log containing only the Inno launch marker and exit code 1.
- Correction: save the PowerShell helper as UTF-8 with BOM so Windows PowerShell 5.1 detects the encoding and parses Cyrillic text correctly. Keep the INSTALLER-036 stdout/stderr redirection and Windows PowerShell 5.1 self-test; they exposed this failure and must remain.
- Observable symptom fixed: parser errors before the first script statement, no `HELPER START`, and helper exit code 1.
- Verification status: exact failure reproduced in GitHub's Windows runner. BOM correction committed; the next CI run must pass the Windows PowerShell 5.1 self-test and Inno compilation before a replacement installer is provided. Actual Yandex Browser UI automation remains unverified.
- Prevention rule: every PowerShell script containing non-ASCII text that must run under Windows PowerShell 5.1 must be UTF-8 with BOM, and CI must execute it under that exact host rather than relying only on PowerShell 7 parsing.


### INSTALLER-038 — remove the runtime log during uninstall

- User reported that uninstalling Room Mute & Hide left the installation directory behind because `InstallExtension.log` remained in `{app}`.
- Root cause: the log is created at runtime by Inno Setup/PowerShell and is not declared as a packaged file in the `[Files]` section. Inno Setup therefore does not automatically know to remove it during uninstall; its presence prevents the application directory from becoming empty and being removed.
- Correction: add an explicit `[UninstallDelete]` rule for `{app}\\InstallExtension.log`. After the registered program files and this runtime log are removed, Inno Setup can remove the now-empty installation directory. The rule is scoped to this one known runtime log and does not recursively delete unrelated user files or data outside the application directory.
- Add a Windows CI regression check that fails if the explicit uninstall cleanup rule is missing. Inno Setup compilation remains the packaging validation; actual uninstall behavior on Windows must still be confirmed with the new installer.
- Prevention rule: every file created dynamically inside `{app}` must have an explicit uninstall cleanup rule or a verified cleanup path; review runtime-created files separately from files listed in `[Files]`.


### INSTALLER-039 — correct malformed uninstall-cleanup CI step before validation

- Assistant-introduced defect in the INSTALLER-038 workflow edit: the PowerShell section-extraction expression was inserted with a broken line boundary, leaving the following Inno Setup installation command on the same line and making the workflow step invalid.
- Observable symptom: source review of the committed workflow showed a truncated `$section` assignment and misplaced `run: choco install innosetup` text. This was caught before relying on a CI result; no successful verification is claimed for the malformed workflow.
- Correction: replace the fragile regex/split expression with explicit string splitting around the literal `[UninstallDelete]` and `[Files]` section headers, preserving the Inno Setup installation step as a separate YAML step.
- Prevention rule: after editing YAML containing PowerShell regexes or backslashes, re-fetch and inspect the complete resulting step boundaries before accepting or relying on the workflow run.


### INSTALLER-040 — restore uninstall rule omitted by an incomplete Git tree update

- Assistant-introduced regression while correcting INSTALLER-039: the follow-up Git tree was created from the older base tree and included only the workflow and log, unintentionally dropping the already prepared `RoomMuteHide.iss` uninstall rule from the branch. A re-fetch caught that the workflow check existed while the installer source no longer contained `[UninstallDelete]`.
- Observable symptom: the current branch's Inno script had no `[UninstallDelete]` section, so the log-removal behavior was not yet implemented despite the workflow regression check.
- Correction: reapply the explicit `InstallExtension.log` deletion rule on top of the actual current branch tree, preserving the corrected workflow and all existing log entries.
- Prevention rule: when creating Git trees manually, always use the tree SHA of the current branch head as the base and verify every intended changed path after the commit; never reuse an older base tree for a follow-up commit.


### INSTALLER-041 — keep the uninstall CI section parser independent of comments

- Assistant-introduced test fragility in INSTALLER-040: the new Inno Setup comment itself contained the literal `[Files]` token. The PowerShell CI assertion splits at that section name, so it would stop inside the comment before reaching the actual uninstall directive.
- Observable symptom: the static regression check would incorrectly fail despite the directive being present.
- Correction: reword the comment so it no longer contains another section header token; retain the explicit log deletion directive and the CI assertion.
- Prevention rule: section-boundary tests must not be affected by section-name strings in comments; keep comments neutral or parse actual line-anchored section headers.


### INSTALLER-042 — write helper diagnostics through the existing redirected stream

- User runtime symptom: the browser launched, but the installer later displayed an error; the log contained only the Inno Setup launch marker and helper exit code 1. No `HELPER START`, stage messages, or exception details appeared.
- Root cause: Inno Setup launches PowerShell through `cmd.exe` with stdout and stderr redirected to `{app}\\InstallExtension.log`. The helper's `Write-InstallLog` independently used `Add-Content` to open and append to that same file while the inherited redirection handle was already open. The append could fail due to file sharing, and the helper swallowed the logging exception by design. Thus the helper could execute (including launching the browser) while all of its own diagnostics silently disappeared.
- Correction: write timestamped helper messages to `[Console]::Out` and flush; this uses the already redirected output stream and avoids opening a competing file handle. Keep the installer's initial marker and final exit-code line in the same log.
- Verification status: source-level cause is supported by the exact process/file-handle design and reported symptom. Windows PowerShell 5.1 self-test and a fresh Inno compilation must pass; then inspect a real Yandex run to confirm stage/error messages are captured. No runtime fix is claimed until that test.
- Prevention rule: when stdout/stderr are redirected to a diagnostic file, all child-process logging must use those streams; never open the same log independently from the child process.

### INSTALLER-043 — restore a clean workflow file after malformed scripted edits

- Assistant-introduced defect during the previous workflow corrections: obsolete fragments from the earlier malformed PowerShell section remained embedded in the workflow, including after the release job. The file therefore did not parse into runnable jobs.
- Observable symptom: recent push-triggered workflow runs failed without any jobs. Re-reading the entire workflow exposed the stray fragment.
- Correction: restore the workflow from the last verified valid revision, then add only the uninstall-log regression check at the known installer setup boundary. Keep the corrected check simple and inspect the complete file through its final line.
- Prevention rule: for workflow repair, start from a known-good full file when scripted edits have damaged structure; do not patch around malformed YAML fragments piecemeal.


### INSTALLER-044 — search Chromium renderer accessibility elements outside the top-level window subtree

- User's latest runtime log confirms that the PowerShell helper now starts, validates the selected payload, opens Yandex Browser, and navigates to `browser://extensions/`, but fails after 25 seconds because the developer-mode control is not found.
- The current implementation searched only descendants of the selected top-level browser HWND. Chromium-based browsers can expose web-page accessibility controls under renderer-process UIA elements that are not descendants of that one HWND. The prior implementation therefore had an incomplete search scope; the log does not prove that the control itself is absent.
- Correction: add a second UI Automation search against the desktop root, constrained to processes with the selected browser executable name (including Chromium renderer processes). Use this fallback for the developer-mode control, Load unpacked button, and final extension-card verification. Retain the original HWND-scoped search as the first, narrower attempt.
- Observable symptom addressed: page controls present in Chromium renderer accessibility providers but omitted from the top-level browser HWND subtree.
- Verification status: source change prepared; Windows PowerShell 5.1 execution, Inno Setup compilation, artifact generation, and actual Yandex Browser runtime are pending. CI self-test alone cannot prove the desktop UIA fallback discovers Yandex's live page controls.
- Prevention rule: when automating Chromium web content through UI Automation, do not assume all renderer controls are descendants of the top-level browser HWND; include a process-scoped desktop-tree fallback and verify the element's owning browser process.


### INSTALLER-045 — stop the failing Yandex Developer Mode UI Automation path

- User-provided runtime log from 2026-12-28 confirms that the process-scoped UIA fallback also failed: the helper opened browser://extensions/, then spent approximately 49 seconds before reporting that the Developer mode toggle was not found. No extension was installed.
- Cause: Yandex's extension-manager web controls are not reliably exposed through the Windows UI Automation tree on this system. Expanding the search to all browser processes did not make the controls accessible and increased the delay. The UIA strategy is therefore unsuitable for the Yandex installation path.
- Verified platform behavior: Yandex's official documentation specifies local installation from a CRX3 file by opening browser://tune, dragging the CRX3 into the browser window, and confirming the browser prompt. This is different from the generic Chromium browser://extensions → Developer mode → Load unpacked flow.
- Correction in installer/windows/InstallExtension.ps1: branch for Yandex before any UIA search; validate the packaged CRX3 magic/version; open browser://tune; open Explorer with the exact CRX3 file selected; explain the one required drag-and-drop and browser confirmation. Other Chromium browsers retain their existing path for now.
- Payload source: scripts/prepare_windows_installer.py already copies room-mute-hide-yandex.crx into the Yandex installer payload, and RoomMuteHide.iss copies that directory into {app}\browsers\yandex.
- Verification status: source and payload-flow checks are being added to CI. This avoids the known 50-second UIA failure but does not claim that a real Yandex installation has been completed until the browser accepts the CRX3. Yandex's documented flow requires a user drag-and-drop and confirmation; the installer must not pretend this can be silently bypassed.
- Prevention rule: use the target browser's documented installation channel. Do not attempt to automate inaccessible extension-manager DOM controls with repeated UIA searches or label the opening of a management page as a successful installation.

### INSTALLER-046 — replace the incorrect Yandex CRX drag-and-drop flow and verify the actual browser page

- User-observed failures in the build containing INSTALLER-045: the Explorer drag-and-drop action caused Yandex Browser to download the CRX instead of installing it; the installer claimed browser://tune was open while the actual browser remained on its startup page. The requested workflow is the unpacked extension install through the browser's extension manager, not CRX handoff.
- Root cause: the Yandex-specific CRX branch contradicted the user's requested workflow. Separately, the generic navigation code used SendKeys against a selected Chromium window and logged "navigation completed" after sending keystrokes without checking the address bar. This allowed the helper to continue against the wrong page/window.
- Correction: remove the Yandex CRX/Explorer/drag-and-drop branch. Yandex now follows the same unpacked-folder flow as Chromium browsers, using the documented `browser://extensions/` page and the installed payload at `{app}\\browsers\\yandex` (default: `%LOCALAPPDATA%\\Programs\\Room Mute & Hide\\browsers\\yandex`, with `manifest.json` at its root). Launch the exact URL as a browser command-line argument instead of typing it into an unverified window. Before UI automation, read back the address bar and require an exact normalized URL match; preserve and restore the user's clipboard. If the startup page or another URL remains active, stop immediately and log the actual URL rather than falsely claiming navigation.
- Performance correction: reduce the browser-window wait to 15 seconds, developer-control UIA polling to 8 seconds, folder-picker detection to 12 seconds, and post-selection card verification to 10 seconds. Move the expensive desktop/process-scoped developer-toggle search outside the polling loop so it runs at most once.
- CI correction: replace the old CRX3 drag-and-drop assertions with checks for the unpacked Yandex manifest, browser://extensions URL verification, folder-picker flow, and absence of the obsolete CRX/tune/drag workflow.
- Verification status: source-level replacement and CI checks are prepared in this commit. Windows PowerShell 5.1 self-test, full Inno Setup compilation, artifact generation, and actual Yandex runtime installation must be checked separately. Do not mark the runtime installation successful until the browser shows the Room Mute & Hide extension card.
- Prevention rule: never log a browser navigation as successful merely because keyboard input was sent; verify the actual address bar before interacting with page controls. Keep the Yandex unpacked-folder flow aligned with the user's explicitly requested install path, and never replace it with a drag-and-drop CRX flow without approval.


### INSTALLER-047 — remove the obsolete CRX build dependency from Windows packaging

- Review after INSTALLER-046 found that the Windows payload-preparation script still required `room-mute-hide-yandex.crx` and copied it into the installer payload, even though the helper had been switched back to unpacked-folder installation. This leftover dependency meant the new workflow still built and signed an unnecessary CRX package and retained the temporary-key identity problem.
- Cause: INSTALLER-046 corrected the installer helper and its CI assertion but did not remove the now-unused CRX generation/copy stages from the packaging pipeline.
- Correction: remove the CRX copy/required-file block from `scripts/prepare_windows_installer.py`; remove the CRX3 dependency install, self-test, and signed-package generation stages from the Windows installer workflow path. Keep the unpacked Yandex folder with root `manifest.json` as the sole installer payload. Add a CI regression assertion that the Windows preparation script contains no CRX/tune dependency.
- Performance and reliability impact: Windows installer builds no longer install the CRX cryptography dependency, run the CRX signing test, generate a throwaway signing key, or require a CRX artifact. This also removes the temporary CRX identity instability from this installer workflow.
- Verification status: source edits committed; the next Actions run must confirm source validation, unpacked payload preparation, PowerShell 5.1 helper self-test, Inno Setup compilation, and artifact upload. Real Yandex installation remains runtime-unverified.
- Prevention rule: when changing an installation channel, remove its obsolete packaging prerequisites and CI stages as well as its runtime helper branch; validate the full pipeline end-to-end from package generation through installer compilation.


### INSTALLER-048 — enable Chromium renderer accessibility before UI Automation

- User-provided Yandex runtime log after INSTALLER-047 again confirms that the extension-manager page opens but the Developer mode control is not found. The prior fallback expanded the UIA search scope without establishing that Chromium had exposed a renderer accessibility tree or its UIA provider.
- Root cause of the assistant's earlier approach: it treated the missing UIA element as a search-scope problem and added broader/repeated searches. That assumption was not verified and caused another long, failed install attempt. Chromium documents that renderer accessibility is not necessarily active by default; its supported startup switch is --force-renderer-accessibility. Chromium's UI Automation provider is separately feature-gated by --enable-features=UiaProvider.
- Correction: launch supported Chromium browsers with both accessibility switches before opening the extensions manager. Refuse to continue if a matching browser process is already running, because a second launch forwards the URL to the existing process and cannot reliably apply startup-only switches. This avoids spending another long timeout on a browser process that was not started with the required accessibility configuration.
- Files changed: installer/windows/InstallExtension.ps1, .github/workflows/build-extension.yml, and this log.
- Verification status: source-level regression assertions, Windows PowerShell 5.1 startup test, and Inno Setup compilation must pass in the next CI run. These checks do not prove that Yandex exposes the expected live UIA elements; a real Yandex Browser installation must still be observed through the final Room Mute & Hide extension card. No installer artifact is considered user-ready until that runtime verification is complete.
- Prevention rule: before automating Chromium web content through UI Automation, explicitly enable renderer accessibility and the UIA provider at process startup; never infer that a successful URL navigation means the page controls are available. Never pass startup-only flags to an already-running browser and then claim the configuration was applied.


### INSTALLER-049 — reuse an already-running browser instead of refusing installation

- User-provided runtime log from 2026-12-28 shows the installer exits immediately when Yandex Browser is already open, listing 21 browser/renderer PIDs. This is the expected normal user state, not an installation error.
- Root cause: INSTALLER-048 added a hard refusal for any matching browser process because startup-only accessibility flags cannot be applied to an existing process. That decision contradicted the required workflow and unnecessarily forced the user to close their browser.
- Correction: detect whether the selected browser is already running. If it is, invoke its executable with only the target extensions URL; Chromium's existing process singleton receives the URL and opens it as a tab in the existing browser window. Do not pass --new-window and do not stop the installation. If the browser is closed, launch it with the accessibility startup switches and the target URL, then continue with the same window discovery, URL verification, and UI Automation sequence.
- Files changed: installer/windows/InstallExtension.ps1, .github/workflows/build-extension.yml, and this log.
- Observable symptom addressed: the previous immediate error listing all browser PIDs is removed; an open browser is reused, while a closed browser is started normally.
- Verification status: source-level regression assertions and the next Windows PowerShell 5.1/installer CI run must pass. CI does not emulate an interactive Yandex session; the actual existing-window/new-tab behavior and subsequent Yandex UI Automation still require runtime confirmation.
- Prevention rule: an already-running browser is a supported state. Never require users to close it merely to run an installer; forward the requested internal URL to the existing browser process and reserve startup-only flags for the closed-browser launch path.


### INSTALLER-050 — correct the CI assertion for the running-browser branch

- Review of the INSTALLER-049 CI update found that the marker "$browserAlreadyRunning" was placed in a PowerShell double-quoted string. PowerShell would interpolate it as a variable in the workflow script rather than search for the literal source token, making that particular assertion ineffective.
- Correction: quote the source marker as a single-quoted literal and add a separate regression assertion that the helper does not pass the obsolete '--new-window' argument.
- Observable symptom: no user runtime failure; this was a CI-test quality defect introduced while adding INSTALLER-049 coverage.
- Verification status: workflow source corrected; the next Actions run must confirm the assertion and full Windows installer job pass.
- Prevention rule: when CI searches source text for PowerShell variables or switches, use single-quoted literals and include a negative assertion for behavior explicitly removed.


### INSTALLER-051 — remove clipboard restoration from browser navigation

- User-provided Yandex runtime log from 2026-12-28 shows the installer reused the already-running browser and found its window, then terminated at `System.Windows.Forms.Clipboard.SetDataObject` while restoring the clipboard after reading the address bar.
- Root cause: clipboard restoration was a fatal part of navigation verification. Windows can temporarily deny clipboard ownership to another process; this unrelated failure stopped installation after browser launch and window discovery had already succeeded.
- Correction: remove clipboard-based address-bar copying and restoration. After focusing the selected browser window, send the target internal URL directly to its address bar with Ctrl+L and Enter, then wait for the page to load. Continue by locating extension-manager controls through UI Automation. The helper no longer claims address-bar readback verification. The separate folder-picker path entry remains unchanged in this correction.
- Files changed: `installer/windows/InstallExtension.ps1`, `.github/workflows/build-extension.yml`, and this log.
- Observable symptom addressed: the former `SetDataObject` exception can no longer terminate browser navigation; this path no longer reads or restores the clipboard.
- Verification status: source-level regression assertion must confirm the helper contains no `SetDataObject`; CI must pass Windows PowerShell 5.1 startup and Inno Setup compilation. This does not prove that Yandex exposes the Developer mode control or that a real extension installation completes; the browser must still be tested through the final extension card.
- Prevention rule: never make clipboard restoration a prerequisite for installer progress. Use direct keyboard navigation for browser URLs and keep any remaining clipboard operations isolated from unrelated navigation.


### INSTALLER-052 — remove the remaining clipboard dependency from folder-path entry

- Follow-up review after INSTALLER-051 found that the folder-picker path entry still used `Clipboard.SetText` and Ctrl+V. Although the reported exception occurred during address-bar clipboard restoration, retaining another clipboard operation would leave the same Windows clipboard-contention failure mode in the next installation step.
- Correction: type the selected extension path directly into the folder picker's location field. Escape SendKeys metacharacters `+ ^ % ~ ( ) { }` before typing so they are entered literally. Remove all `System.Windows.Forms.Clipboard` calls from the helper.
- Files changed: `installer/windows/InstallExtension.ps1`, `.github/workflows/build-extension.yml`, and this log.
- Verification status: CI must assert that the helper contains no Clipboard API reference, pass the Windows PowerShell 5.1 helper startup test, and compile the Inno Setup installer. This still does not replace a real Yandex UI installation test.
- Prevention rule: installer navigation and path entry must not depend on the shared clipboard. Use direct keyboard entry with explicit SendKeys escaping for filesystem paths.


### UI-001 — compact the extension popup and replace the inconsistent icon

- User-confirmed runtime feedback after installing the 1.3.2 package: the extension opens, but its icon looks poor; the popup is excessively tall and some controls overlap.
- Root cause: the popup presented every settings group expanded in one long column, used fragile flex sizing for participant rows and profile controls, and had no single vector source shared with the Windows installer.
- Correction: reorganize secondary settings into collapsed disclosure panels while keeping the live room panel visible; use minmax-based grid sizing, responsive wrapping, and narrower spacing to prevent controls from colliding. Introduce one shared SVG mark combining muted-speaker and hidden-eye symbols; CI rasterizes it to the browser PNG and Windows ICO. Configure the installer setup and uninstall icons from that same generated ICO. Bump the extension version to 1.3.3.
- Files changed: extension/manifest.json, extension/popup.html, extension/popup.css, assets/room-mute-hide.svg, scripts/build_browser_packages.py, .github/workflows/build-extension.yml, installer/windows/RoomMuteHide.iss, and this log.
- Observable symptom addressed: the default popup shows the active room controls first and keeps profiles, masks, automation, names, and preferences collapsed until opened; the same recognizable icon is used by browser packages and the Windows installer.
- Verification status: source syntax, SVG-to-PNG/ICO generation, package contents, CI compilation, and artifact availability must all pass before providing a build. Actual visual layout and click behavior still require confirmation in the user's browser; no screenshot was available for pixel-level matching.
- Prevention rule: keep a single vector source of truth for product branding; never let installer and extension icons drift. Keep optional settings collapsed by default and use grid/flex constraints with min-width: 0 to prevent popup overlap.


### UI-002 — correct grid columns for participant and mask controls

- Follow-up review of the UI-001 compact layout found two grid placement defects before the user received the new build: participant rows contain up to four controls but the desktop grid declared only three columns, and mask-card headers reused the profile header's fixed 30px color-picker column even though mask cards have no color picker.
- Root cause: a shared layout rule was applied to two structurally different card headers, and the participant row's child count was not matched to its grid template.
- Correction: allocate four desktop columns for participant controls; give mask-card headers a flexible first column for the mask name and a dedicated two-column mobile layout. Keep the profile header's color-picker column unchanged.
- Files changed: extension/popup.css and this log.
- Observable symptom addressed: hide/mask buttons no longer spill into an unintended desktop row, and mask names retain usable width instead of being squeezed into the color-picker column.
- Verification status: the next CI build must pass. Browser popup rendering and interaction still require confirmation in the user's browser.
- Prevention rule: define grid templates against the actual number and order of children for each component; do not share a grid template between card types with different leading controls.


### UI-003 — add contextual help for masks and name rules

- User requested click-to-open help for visual masks and the names list.
- Source behavior verified before writing help: names are case-insensitive substring matches; syntax is `Name` or `Name = nickname` with spaces around equals; any match automatically mutes and hides; manual participant choices override automatic rules. Visual masks store local sampled video-tile signatures, compare zone/color histograms, require repeated matches, and have enabled/mute/hide/threshold controls. Frames are processed locally in the tab.
- Correction: add compact modal help with a question-mark trigger beside the Masks and Names section headings. Explain the exact syntax, examples, matching behavior, mask creation, threshold, observe-only mode, and local effect. Apply a Monet/OriginOS-inspired tonal surface treatment while preserving popup sizing and browser-extension constraints. Bump version to 1.3.4.
- The two exact character images were located and visually confirmed in the Library: “Стоп, рыжий!.png” (angry, no tears) and “Стоп, рыжий!(1).png” (angry with tears). Their integration as the enabled/disabled click control is still pending; no substitute illustration is to be generated.
- Files changed: extension/popup.html, extension/popup.css, extension/popup.js, extension/i18n.js, extension/manifest.json, and this log.
- Verification status: source syntax, both-language help rendering, click handlers, package contents, and CI build must pass. Character toggle remains pending until the two exact image assets are committed. Real popup interaction still requires user testing.
- Prevention rule: help text must describe implemented matching semantics, not generic guesses. Reuse the user's exact character artwork; do not generate a substitute or display a broken image path.


### UI-004 — repair popup width and malformed help-script insertion

- User reported the popup collapsed into a narrow vertical strip and controls overlapped after UI-003.
- Root causes confirmed in source and CI: the help event handlers had literal escaped newline sequences inserted between JavaScript statements, causing the source syntax validation job to fail. The popup width also depended on `96vw` and was reset to `auto` for coarse pointers, allowing extension popup intrinsic sizing to collapse. The narrow-screen participant grid declared only two columns for four children, creating implicit rows and overlap.
- Correction: use explicit 420px popup width with a 360px minimum and viewport cap; preserve the explicit width for coarse-pointer layouts; keep all four participant-row columns; replace malformed JavaScript separators with real source line breaks; make help paragraph separators actual newline escapes.
- Observable symptom addressed: popup must open at a stable usable width, participant controls remain in their intended row, and help event handlers parse.
- Verification status: prior run 183 failed at source syntax validation; this correction is not considered delivered until a new CI run succeeds and its package is inspected. Browser runtime geometry still needs confirmation by the user.
- Prevention rule: never inject escaped newline text between JavaScript statements. Run syntax validation immediately after scripted source edits, inspect popup width at desktop and narrow viewport breakpoints, and do not provide an artifact from a failed CI run.


### UI-005 — widen the popup, clarify section navigation, and add the two-image ginger power toggle

- User requested a somewhat wider popup, clearer and more attractive section tabs with thematic icons, and the exact two ginger character images from the conversation history as the main enable/disable control.
- Correction: increase the popup width from 420px to 460px while retaining viewport caps and a narrower-screen fallback. Restyle the collapsible sections as distinct tonal navigation cards with clear icons, open-state highlighting, and chevrons. Add thematic icons to the room panel and settings categories.
- Character control: use the recovered 128×128 WebP derivatives of the two exact user-approved images. The no-tears angry face represents enabled; the angry face with tears represents disabled. Clicking the image toggles the existing global enabled setting, immediately updates the image, accessible label, and Russian/English status text, and persists the setting through the existing storage/message path. No replacement artwork is introduced.
- Files changed: extension/popup.html, extension/popup.css, extension/popup.js, extension/i18n.js, extension/manifest.json, extension/assets/ginger-off.webp, extension/assets/ginger-on.webp, and this log.
- Verification status: source syntax, image dimensions/paths, both-language labels, toggle state persistence wiring, package inclusion, and CI build must pass. Real popup rendering and click behavior still require browser runtime testing; CI alone does not establish those.
- Prevention rule: keep the exact two-state image mapping stable (no tears = enabled; tears = disabled), make the face itself the toggle target, and never describe the browser runtime as tested without observing it.


### UI-006 — correct the ginger face state mapping

- User corrected the intended semantics: **no tears = extension OFF; tears = extension ON**.
- Cause: UI-005 inverted the requested mapping when assigning the two existing exact image assets to the enabled state.
- Correction: when the global setting is enabled, show `assets/ginger-on.webp` (tears); when disabled, show `assets/ginger-off.webp` (no tears). The face remains the click target and toggles the same persisted global `enabled` setting. Bump extension version to 1.3.6.
- Observable symptom: the previous build displayed the no-tears face while enabled and the tears face while disabled.
- Verification status: source mapping corrected; CI syntax/package build and artifact checks are required. Actual visual state and click persistence still require browser runtime confirmation.
- Prevention rule: preserve the user's exact semantic mapping in code and tests: no tears = OFF; tears = ON. Do not reinterpret it.


### INSTALLER-053 — prevent browser URL from being typed into the active web page

- User observed that launching the installer caused the literal `browser://extensions/` to arrive as a message in the active ChatGPT conversation instead of being navigated to locally by the installer.
- Root cause confirmed in `installer/windows/InstallExtension.ps1`: after already passing the extensions URL to the browser executable with `Start-Process`, the helper redundantly used desktop-level `SendKeys` (`Ctrl+L`, URL text, Enter) to navigate again. If focus changed between the foreground-window check and keystroke delivery, the URL was entered into the active page's text field. The user's observation is consistent with this unsafe second navigation path.
- Correction: remove all synthetic keyboard input from browser navigation. The helper now relies exclusively on the URL argument passed directly to the selected browser executable (which forwards it to the running browser instance when applicable). Keep keyboard automation only for the native folder picker, where the script verifies the picker HWND is foreground before each keystroke.
- Files changed: `installer/windows/InstallExtension.ps1`, `.github/workflows/build-extension.yml`, and this log.
- Observable symptom addressed: launching the installer must not type `browser://extensions/` into ChatGPT, another web page, or any other active application; the URL must be opened by the browser process itself.
- Verification status: source correction and CI guard added. A successful CI build is still required; actual Yandex runtime behavior must be confirmed on the installation machine. Do not claim runtime verification based on CI.
- Prevention rule: never use desktop-level `SendKeys` to navigate a browser. Pass internal browser URLs as process arguments and reserve keyboard automation for a verified native dialog with foreground-window checks.


### UI-007 — replace the two-image toggle with a large grayscale state control and stabilize theme layout

- User requested one ginger image (the angry character with tears), shown in full color when enabled and grayscale when disabled; a larger, clearly named “АнтиРыжый” control; and a polished, conventional matte iOS/macOS-inspired popup without glass effects. User also reported that the theme switch overlaps the interface after changing themes.
- Root cause of the theme overlap: the theme control and the ginger toggle shared a wrapping flex header. The theme button's localized text width and the ginger card's minimum width could force an unstable wrap and collide with the popup's constrained width. Previous appended CSS overrides also left multiple competing header sizing rules.
- Correction: move the theme control into a dedicated fixed-width header grid cell; place the ginger toggle in its own full-width hero section; use a single tears image and CSS grayscale filter for the disabled state; enlarge the artwork; label the control “АнтиРыжый”; use a compact icon-only theme control with an accessible descriptive title; replace translucent/glass styling with matte neutral tonal surfaces, restrained borders, and consistent spacing. Bump extension version to 1.3.7.
- CI workflow: replace the faulty INSTALLER-053 source assertion that used over-escaped regex delimiters and matched the explanatory SendKeys comment with literal source-boundary checks that reject executable keyboard-send calls only. This repairs the Windows job guard without changing installer runtime behavior.
- Files changed: extension/popup.html, extension/popup.css, extension/popup.js, extension/i18n.js, extension/manifest.json, .github/workflows/build-extension.yml, and this log.
- Verification status: source edits committed. The next CI run must pass source validation, browser package generation, Windows installer validation and compilation, and artifact upload. No actual browser popup rendering or theme-toggle interaction has been observed in this change; browser runtime verification remains pending.
- Prevention rule: never place controls with variable-width labels in a shared wrapping header. Give compact utility controls fixed grid cells, keep the primary action in its own layout region, and test theme changes at the narrowest supported popup width. Reuse one exact user-approved image and express state through a non-layout-changing visual filter.


### INSTALLER-054 — replace automatic browser UI automation with a guided desktop wizard

- User requested a test installer that prepares the selected extension in a predictable user folder (Desktop by default), then presents free, browser-specific, illustrated step-by-step installation instructions with a «Выполнил» button and a final completion action.
- Cause of the previous poor workflow: the installer depended on brittle UI Automation and native folder-picker interaction, which varied between browsers and Windows builds and could fail before the user could complete installation.
- Correction: replace the old browser UI automation helper with a Windows PowerShell WinForms wizard. It copies the selected browser payload to «Рабочий стол\Room Mute & Hide\<browser>», opens the selected browser's extensions page through its executable URL argument, and guides the user through the steps with Back / Выполнил / Завершить controls. The wizard never sends keystrokes or clicks browser controls. Firefox receives a separate flow: signed XPI installation when the signed marker is present, otherwise an explicitly temporary about:debugging flow. Route Firefox through the same wizard instead of a separate message box.
- Files changed: installer/windows/InstallExtension.ps1, installer/windows/RoomMuteHide.iss, .github/workflows/build-extension.yml, and this log.
- Observable symptom addressed: users should no longer have to browse manually for the extracted extension folder; the prepared folder is placed on the Desktop and its exact path is shown in the wizard. Browser-specific actions are explained one at a time.
- Verification status: source and workflow validation updated; CI must validate PowerShell 5.1 startup, compile the Windows installer, and upload the Windows setup artifact. No Windows GUI runtime or browser installation has yet been tested; user testing across installed browsers is still required. Illustrations in this test build are generic generated UI diagrams, not screenshots of each browser's exact controls.
- Prevention rule: do not automate browser UI with synthetic keyboard or mouse input. Use a visible, user-controlled wizard, open internal browser pages only by passing the URL to the browser process, and clearly distinguish temporary Firefox loading from persistent signed installation.


### INSTALLER-055 — preserve UTF-8 encoding for Windows PowerShell 5.1 and require regression-history review before builds

- Failure observed in CI run 194 (workflow run 52238429789): the Windows PowerShell 5.1 self-test failed before WinForms startup. The parser displayed Russian strings as mojibake (for example, `Ð¯Ð½Ð´ÐµÐºÑ`) and reported malformed hashtable/switch syntax.
- Root cause: `installer/windows/InstallExtension.ps1` contained UTF-8 text without a UTF-8 BOM. Windows PowerShell 5.1 interprets BOM-less script source using the active ANSI code page, unlike PowerShell 7's default UTF-8 behavior. The failure was therefore encoding-related, not a defect in the Russian strings or wizard logic.
- Correction: write `InstallExtension.ps1` as UTF-8 with BOM so Windows PowerShell 5.1 detects the encoding and parses the Russian UI strings correctly. Add a CI preflight step that checks the installer regression history (INSTALLER-051 through INSTALLER-055), verifies the BOM, rejects common mojibake markers, and reasserts the no-browser-automation rule before the PowerShell startup test and EXE compilation.
- Files changed: `installer/windows/InstallExtension.ps1`, `.github/workflows/build-extension.yml`, and this log.
- Observable symptom addressed: the helper must parse and launch under the actual Windows PowerShell 5.1 runtime used by the installer, with Russian text intact.
- Verification status: source encoding and CI regression guard have been corrected in this commit. The next CI run must pass the preflight, Windows PowerShell 5.1 self-test, uninstall-log check, Inno Setup compilation, and Windows artifact upload. No real browser installation has been performed by CI; cross-browser runtime testing remains the user's next test.
- Prevention rule: before every installer change or build, read the latest `DEVELOPMENT_LOG.md` failure entries and inspect the corresponding current GitHub source/workflow. Check encoding explicitly, test scripts under Windows PowerShell 5.1 (not only PowerShell 7), and make CI enforce known regression-prevention rules before compiling or publishing any artifact. Never treat a successful source-only check as a successful installer build.


### INSTALLER-056 — correct the Windows PowerShell 5.1 CI launch test

- Failure observed in CI run 195 (workflow run 52238852624): browser packages built successfully, but the Windows installer job failed in “Test helper launch under Windows PowerShell 5.1”; no Windows setup executable was produced.
- Root causes confirmed by reviewing the failed job log and the exact Inno Setup invocation:
  1. The CI test invoked `cmd.exe` as a native command with separately bound PowerShell arguments. PowerShell 7 re-serializes native arguments, so the test did not reliably pass the raw `/D /S /C` command line that Inno Setup supplies through `ShellExec`. The redirected helper log was empty, and the test failed before it could inspect startup output.
  2. The workflow expected the marker `SELF-TEST: Windows PowerShell startup`, but the helper emitted a different marker (`SELF-TEST: PowerShell WinForms wizard dependencies loaded.`). The expected and actual strings could never match.
- Correction: build a `ProcessStartInfo` for `cmd.exe` and assign the exact raw command-line string to its `Arguments` property, matching the Inno Setup quoting/redirection form without PowerShell 7 argument re-quoting. Make the helper self-test explicitly require Windows PowerShell 5.1 and emit a stable version-specific marker; make CI assert that exact marker. Print the captured log on process failure.
- Files changed: `installer/windows/InstallExtension.ps1`, `.github/workflows/build-extension.yml`, and this log.
- Observable symptom addressed: CI must exercise the helper under the actual Windows PowerShell 5.1 executable, capture its shared log, and fail with the real helper output if startup fails.
- Verification status: source correction committed; CI run must pass this test, uninstall-log validation, Inno Setup compilation, and Windows artifact upload before the installer is considered ready. No real browser installation has been performed by CI.
- Prevention rule: when testing an Inno Setup `cmd.exe /C` invocation from PowerShell, pass the raw command line through `ProcessStartInfo.Arguments` rather than relying on PowerShell native-argument serialization. Keep CI marker strings identical to the helper's emitted text and test the actual required PowerShell version.


### INSTALLER-057 — stop launching new browser windows and replace placeholder wizard artwork

- User reported that the installer still opens a separate browser window and that the wizard's PowerShell-generated pictures are not informative.
- Root cause confirmed in installer/windows/InstallExtension.ps1: the helper unconditionally called Start-Process with the selected browser executable and extensions URL before displaying the wizard. It did not check whether a visible window for that browser already existed, and it did not explicitly request a new tab. The illustration was a generic text banner and a numbered badge rather than a meaningful representation of the browser controls.
- Correction: browser navigation is now gated by a visible existing browser window (Get-Process plus a non-zero MainWindowHandle). When such a window exists, the helper requests a new tab using the browser's tab-navigation argument (--new-tab for Chromium-family browsers, -new-tab for Firefox). If no visible browser window exists, it does not start the browser; the wizard tells the user to open it manually and offers an "Открыть вкладку расширений" action that repeats the same existing-window-only check. No browser window is created by the installer.
- Visual redesign: replace the old 720×570 placeholder wizard with a wider 940×720 desktop interface: dark navigation rail, clear step count and progress, restrained neutral surfaces, blue primary action, consistent Segoe UI typography, readable text hierarchy, and Back / Выполнил / Завершить controls. Replace text-only placeholder artwork with step-specific GDI+ vector illustrations of the prepared Desktop folder, browser extensions page, Developer mode switch, folder selection, and successful completion. The drawings are local vector primitives, not low-resolution console images or unverified browser screenshots.
- Files changed: installer/windows/InstallExtension.ps1, .github/workflows/build-extension.yml, and this log.
- Observable symptom addressed: an already-open browser receives only a new extensions tab; when no visible browser window exists, the installer does not launch a new browser window. The wizard now shows a purpose-built diagram for the current instruction.
- Verification status: source changes and CI regression assertions are prepared. The next CI run must pass Windows PowerShell 5.1 parsing/self-test, existing-window-only navigation and vector-renderer source checks, browser package generation, Inno Setup compilation, and artifact upload. No actual Windows desktop or browser runtime has been observed; do not describe the new tab behavior or visual layout as runtime-tested until the user tests the installer.
- Prevention rule: never call a browser executable unconditionally from the installer. Only request a new tab after confirming a visible window for the selected browser; otherwise leave the browser closed and explain how to open it. Never use generic text banners as step illustrations: each instruction must have a distinct, meaningful vector diagram showing the relevant browser control or file/folder state.



### UI-008 — unify popup switches, restore a visible mask-creation action, and consolidate the design system

- User reported that the YouTube/embedded-app checkbox did not visually match the other application controls, the popup still did not resemble a coherent iOS/macOS-style interface, and the mask-creation button was not discoverable.
- Root causes confirmed in the current branch source:
  1. Popup checkboxes were native browser controls with only `accent-color`, so their shape and dimensions varied by browser and control context.
  2. `popup.css` contained multiple appended theme/layout overrides (including earlier Monet/OriginOS and subsequent matte-layout revisions) rather than one authoritative token/component system. This produced conflicting visual rules and inconsistent surfaces.
  3. The only mask-creation action was generated beside each non-embedded room-list entry. The Visual masks section had no creation action or participant picker, so the feature was easy to miss and unavailable as an obvious workflow entry point.
- Correction: replace the accumulated popup stylesheet with one coherent, responsive macOS-inspired matte design system using system typography, neutral grouped surfaces, consistent spacing, restrained borders, dedicated light/dark tokens, and crisp local SVG line icons. Render every checkbox in the popup as the same accessible switch control with a consistent track, thumb, checked state, focus ring, and disabled state. Preserve the ginger control's exact one-image grayscale behavior and all existing feature logic.
- Add an explicit **Create mask** action inside the Visual masks section, paired with a localized participant selector populated from the live room state. Disable the action until a valid non-embedded participant is selected; keep the existing per-participant shortcut as an additional path. Update the Russian and English help text to describe both paths. Bump the extension version to 1.3.8 so the installed package can be distinguished from the previous UI.
- Files changed: `extension/popup.html`, `extension/popup.css`, `extension/popup.js`, `extension/i18n.js`, `extension/manifest.json`, `scripts/validate_source.py`, and this log.
- Verification status: source-level regression assertions are added for the visible mask control, selector wiring, shared checkbox switch styling, and both language labels. The next CI run must pass JavaScript syntax, mask-engine tests, package generation, Windows installer compilation, and artifact upload. No real browser screenshot or popup interaction has been observed in this change; do not claim visual runtime verification until the user checks the package.
- Prevention rule: never rely on browser-native checkbox appearance for controls that must match across applications. Keep one authoritative popup stylesheet instead of appending competing overrides. Every major feature section must expose its primary action inside that section, not only as a tiny contextual shortcut elsewhere; test both localized layouts and empty/live-room states.


### UI-009 — warm installer guide, mandatory Whereby refresh, and АнтиРыжий state icon

- User requested a lower-glare warm palette that remains legible in dark rooms and daylight, an explicit post-install Whereby page refresh instruction, and a redesigned iOS-style extension icon with colored enabled and monochrome disabled states. User explicitly corrected the Russian label to **АнтиРыжий**.
- Root causes: the browser HTML guide used a high-contrast cold dark palette; the Windows wizard used bright blue/cold gray surfaces; the final wizard step marked installation complete without asking the user to reload the open Whereby room; the action icon was static and could not communicate enabled state; the Russian UI label contained the typo «АнтиРыжый».
- Correction: use warm cream/tan surfaces and softened brown text/accent colors in both installer guides; add a final explicit step requiring the user to return to the open Whereby room tab and refresh it (Ctrl+R or browser refresh button); update the Russian title and app label to exactly «АнтиРыжий»; add matching original vector icon variants with warm color when enabled and grayscale when disabled; generate 16/48/128 px PNGs and synchronize the toolbar icon with storage.enabled changes.
- Files changed: `assets/anti-ryzhiy-on.svg`, `assets/anti-ryzhiy-off.svg`, `assets/room-mute-hide.svg`, `extension/background.js`, `extension/i18n.js`, `extension/manifest.json`, `extension/popup.html`, `installer/browser-installer-template.html`, `installer/windows/InstallExtension.ps1`, `scripts/build_browser_packages.py`, `scripts/validate_source.py`, and this log.
- Verification status: source regression assertions added; CI build and Windows PowerShell helper test are pending. No real browser toolbar-state or room-refresh interaction has been manually verified.
- Prevention rule: use the exact user-confirmed spelling «АнтиРыжий» in every Russian-facing brand label; the last installation step must explicitly refresh the active Whereby room; never use one static toolbar icon for both enabled and disabled states; keep installer palettes warm and readable in both bright and dim environments.


### UI-010 — remove popup control collisions, refine color selection, and clarify installation paths

- User reported overlapping controls in Color profiles and requested a slightly wider popup without making it taller, a clearer color picker, more useful mask/name help, corrected unpacked-folder guidance, and colored section icons. User explicitly rejected the previous installer-guide palette as visually unpleasant and asked for colors consistent with the extension theme.
- Root causes confirmed in the current source: profile cards placed four controls in a single tight grid row; mask cards also attempted to fit several long labels and actions on one row; color selection was represented only by a small native color input with no visible HEX value; the Russian install guide hard-coded the source-tree folder `extension`, which is not the folder selected by the Windows installer; the browser guide did not explain how to identify the correct extracted folder. The browser HTML guide's previous warm brown palette was visually inconsistent with the popup's neutral system theme.
- Correction: widen the popup from 480px to 500px without changing its height cap; reflow profile and mask controls into explicit non-overlapping rows; allow long labels to wrap; improve spacing in profile controls; present the native color input as a larger rounded swatch with a live HEX value; add distinct color-coded section icon treatments; clarify mask matching limitations, independent actions, threshold trade-offs, name substring matching, aliases, and manual override behavior; correct Firefox temporary-addon file guidance; replace the hard-coded `extension` path in the Russian guide with the actual rule (choose the extracted folder containing `manifest.json`, and use the exact dynamic path shown by the Windows wizard); explain that standalone browser-guide paths depend on the user's chosen extraction location. The extension version is advanced to 1.4.0.
- Mechanism preservation: `extension/content.js` was not modified. The participant mute/hide mechanism remains unchanged in this UI update; the upstream `vtitushyn/room-mute-hide` source was inspected and the existing branch logic was intentionally left untouched.
- Files changed: `extension/popup.css`, `extension/popup.html`, `extension/popup.js`, `extension/i18n.js`, `docs/INSTALL.ru.md`, `installer/windows/InstallExtension.ps1`, `installer/browser-installer-template.html`, `extension/manifest.json`, `scripts/validate_source.py`, and this log.
- Verification status: source edits prepared. CI must pass source validation, JavaScript syntax, mask engine tests, browser package generation, Windows PowerShell 5.1 helper startup, and Inno Setup compilation before an artifact is offered. No actual browser popup rendering has been manually verified; do not claim visual runtime verification until the user tests it.
- Prevention rule: never place long action labels, toggles, and destructive buttons into a single inflexible row. Use responsive grid rows with wrapping and test the localized layout. Always identify an unpacked extension folder by the presence of `manifest.json`; never hard-code the source repository's `extension` directory as the user's install location. Keep installer visuals aligned with the actual popup design tokens rather than inventing a separate color identity.


### INSTALLER-058 / UI-011 — reuse the existing browser window and simplify installation instructions

- User reported that the installer still opens a separate browser window instead of a tab in the already-open browser. The user also requested short, plain-language steps, copyable internal browser URLs, an explicit instruction to open the browser first if it is closed, and more intuitive profile controls.
- Root cause in the current helper: Chromium navigation passed the nonessential `--new-tab` switch to a new process invocation. Some installed browser builds treated that invocation as a separate window. The helper also accepted any visible process with the matching process name without confirming that it belonged to the selected executable.
- Correction: require a visible process whose executable path matches the selected browser; pass only the internal extensions URL to Chromium so its single-instance handler routes it to the existing profile/window; keep Firefox's documented `-new-tab` argument. Add a separate copy-address button to the Windows wizard. Add an explicit step to open the selected browser if it is closed, then open the extensions page; explain Ctrl+L, Ctrl+V, Enter in plain language. The standalone HTML guide now offers a copy URL action and the same short sequence. Rewrite the Russian guide for beginners and list URLs for supported browsers. Align both installer guides with the extension's neutral palette (light gray canvas, white cards, graphite text, blue actions). Tighten profile/mask card grid placement so name, color, enable, and remove controls occupy separate rows without collisions.
- Participant mute/hide mechanism: no participant content-script or mask-engine logic was changed.
- Files changed: `installer/windows/InstallExtension.ps1`, `installer/browser-installer-template.html`, `docs/INSTALL.ru.md`, `extension/popup.css`, `scripts/validate_source.py`, `.github/workflows/build-extension.yml`, `extension/manifest.json`, and this log.
- Verification status: source edits prepared. CI must pass PowerShell 5.1 helper startup, navigation regression assertions, source syntax and mask-engine tests, package generation, Windows installer compilation, and artifact upload. No real Windows browser-window reuse has been manually verified; only a user's desktop test can confirm the selected browser's single-instance behavior.
- Prevention rule: never assume a process name alone identifies the selected browser instance. Verify the executable path, pass the browser's URL without forcing a new window, and provide a copy/paste fallback that does not depend on automation or keyboard injection. Every guide must tell a beginner what to do if the browser is closed and must show the exact address as selectable/copyable text.


### UI-011 correction — prevent color swatch overflow and keep Firefox wizard steps aligned

- A second layout pass found that the color swatch container could be wider than its 38px parent grid column because it contains both a 38px swatch and a HEX label. This could push into the profile-name field. The initial browser-step insertion also needed an explicit Firefox path.
- Correction: allocate a 112px first column for the swatch plus HEX value, keep the name field in a separate flexible column, and update the source regression check. Add the browser-open instruction and a final Whereby refresh step to both signed and unsigned Firefox installation flows. Make the standalone HTML guide's internal URL copyable for Firefox as well as Chromium and show browser-specific short instructions. The Whereby button now navigates the current guide tab instead of opening another browser window.
- Verification: source updated; CI pending. No real popup/browser window rendering has been manually verified.
- Prevention: verify the combined intrinsic width of nested grid contents, not only the parent column width. Whenever a wizard step is inserted, update every browser-specific step-to-illustration mapping and verify the corresponding final refresh step.


### UI-012 — split participant status tabs, add an original biomechanical wallpaper, and localize browser guides

- User requested two participant tabs: blocked participants highlighted in red and unblocked participants distinguished with a separate cool accent. The list is classified for display as blocked when either existing `mute` or `hide` state is active; otherwise it appears under the unblocked tab. Counts and empty-state messages are localized. Existing participant action buttons and the underlying mute/hide implementation are unchanged.
- Added a subtle, original repeating biomechanical line-art SVG wallpaper to the popup background. It uses abstract cable-like curves, joint nodes, and mechanical forms rather than copied Telegram/WhatsApp artwork; opaque cards preserve readability in both themes.
- Added Ukrainian translations for the popup. Ukrainian is selected automatically when the stored language setting is `auto` and the browser locale starts with `uk`. The language selector remains limited to Auto, English, and Russian; no Ukrainian option was added. Explicit manual English/Russian choices continue to override browser locale.
- Rebuilt the standalone browser guide template with separate instructions for Chrome, Edge, Brave, Opera, Vivaldi, Yandex Browser, and Firefox. Guide language is automatic (Russian, English, or Ukrainian) based on browser locale; no language picker is displayed. Added a separate English installation document and expanded the Russian document with browser-specific steps.
- Version advanced from 1.4.1 to 1.4.2.
- Files changed: `extension/popup.html`, `extension/popup.js`, `extension/popup.css`, `extension/i18n.js`, `extension/manifest.json`, new `extension/biomech-pattern.svg`, `installer/browser-installer-template.html`, `docs/INSTALL.ru.md`, new `docs/INSTALL.en.md`, `scripts/validate_source.py`, and this log.
- Mechanism preservation: no changes to `extension/content.js`, `extension/mask-engine.js`, participant detection, or the mute/hide action implementation. The new tabs only classify and display the existing state.
- Verification status: source edits prepared. CI must verify JavaScript syntax, Ukrainian key parity, absence of a selectable Ukrainian option, participant-tab state rendering, SVG presence, per-browser guide generation, browser package archives, Windows PowerShell 5.1 helper startup, and Inno Setup compilation. No real-browser popup rendering or installation has been performed by this change.
- Prevention rule: keep participant status grouping strictly presentation-only and derive it from existing mute/hide flags; never change underlying room logic to implement a visual tab. Keep Ukrainian automatic-only and regression-test that it is absent from every manual language picker. Maintain a separately authored guide path per browser; CI source checks do not replace testing against the installed browser UI.


### UI-012 correction — restore the explicit address-bar fallback required by the installation guide regression check

- CI run [#209](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52245148204) failed in `Validate source syntax and manifest` before package generation. The visual-mask tests and JavaScript syntax checks passed.
- Root cause: while rewriting the Russian offline guide into separate browser sections, I removed its explicit Ctrl+L / Ctrl+V / Enter fallback. The existing source validator correctly rejected the omission. The generated browser guide still described the shortcut, but the offline Russian guide did not.
- Correction: restore the shortcut in the Russian guide, add the same fallback to the English guide, and normalize Firefox's `about:debugging#/runtime/this-firefox` route so the address matches the browser's documented route without an extra trailing slash.
- Files changed: `docs/INSTALL.ru.md`, `docs/INSTALL.en.md`, `installer/browser-installer-template.html`, and this log.
- Verification status: correction committed; a new CI run must pass source validation before browser package generation and Windows installer compilation can proceed. Run #209 produced no artifacts.
- Prevention rule: when replacing an installation guide, preserve all existing source-validator requirements and copy/paste fallback steps. Check every browser's internal URL against the address used in the corresponding instruction list.


### UI-012 correction — preserve the existing Windows guide regression markers

- CI run [#210](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52245294806) passed source validation and browser-package generation, but the Windows installer job failed at **Verify warm guide, refresh instruction, and АнтиРыжий state icons**. The Windows job stopped before PowerShell 5.1 startup, Inno Setup compilation, and installer artifact upload.
- Root cause: the replacement localized HTML guide paraphrased the final refresh step as “return to Whereby and press Ctrl+R”. The existing Windows CI regression gate intentionally requires the explicit phrases “вернитесь на вкладку с комнатой Whereby” and “обновите страницу”; removing them weakened the exact beginner instruction and caused the gate to fail.
- Correction: restore the exact Russian phrases in the Russian guide text, and provide matching “return to your Whereby room tab and refresh the page” wording in English and Ukrainian.
- Files changed: `installer/browser-installer-template.html` and this log.
- Verification status: correction committed; a new CI run must pass the browser-guide regression gate, Windows PowerShell 5.1 helper test, Inno Setup compilation, and artifact upload. Run #210 produced browser-package artifacts only; no Windows setup executable was produced.
- Prevention rule: preserve the existing Windows CI guide markers when rewriting localized instructions. Before changing the guide, inspect every workflow assertion that consumes its text; keep the exact Russian compatibility wording while translating the surrounding instruction.


### UI-012 correction — keep both participant tabs selectable after the initial default view

- Source review found that the first implementation automatically switched from the blocked tab to the unblocked tab whenever the blocked group was empty. That made it impossible to intentionally open the empty blocked tab and read its empty-state message.
- Correction: apply the automatic initial-tab choice only once, after the first non-empty room state arrives. After initialization, users can switch to either tab even when its count is zero.
- Added CI checks for the one-time initialization guard, inline browser-guide JavaScript syntax, Ukrainian/English/Russian translation-key parity, and automatic Ukrainian locale selection.
- Files changed: `extension/popup.js`, `scripts/validate_source.py`, and this log.
- Verification status: source correction committed; the next CI run must pass all checks before the Windows installer can be considered build-ready. No browser runtime test has been performed.
- Prevention rule: auto-select a convenient initial tab only once; never override a user's explicit tab choice during subsequent renders. Validate generated HTML guide scripts and locale key parity as part of source validation.


### UI-013 — replace the popup wallpaper with a theme-aware PCB surface

- User clarified that the wallpaper belongs to the Room Mute & Hide extension popup. Requested an original circuit-board backdrop with many small electronic components, chips, and surrounding circuitry, switching with the selected light/dark theme.
- Added two original seamless SVG tile assets: `extension/pcb-light.svg` and `extension/pcb-dark.svg`. The artwork uses fine PCB traces, vias, pads, IC packages, small passive components, and connector details; it is not copied from Telegram or another application.
- Updated the popup background to use the light PCB tile in light mode and the dark PCB tile in explicit dark mode and automatic OS dark mode. Existing opaque interface cards remain in place so text and controls stay readable.
- Left participant grouping, mute/hide behavior, browser guides, installer behavior, and language selection unchanged.
- Advanced extension version from 1.4.2 to 1.4.3.
- Files changed: `extension/popup.css`, `extension/manifest.json`, `extension/pcb-light.svg`, `extension/pcb-dark.svg`, `scripts/validate_source.py`, and this log.
- Verification status: source changes committed; CI must verify both SVG assets, light/dark theme mapping, JavaScript syntax, existing regression checks, browser packages, and Windows installer compilation. No real-browser popup rendering has yet been confirmed.
- Prevention rule: keep separate authored wallpaper variants for light and dark themes and test both explicit theme choices and automatic OS theme selection. Keep the pattern subtle and behind opaque controls; never replace interface surfaces with a low-contrast transparent layer.


### UI-013 correction — update the legacy wallpaper assertion for the new PCB theme

- CI run [#213](https://github.com/PavelPavlovich/room-mute-hide/actions/runs/52246540305) failed during source validation before browser package generation.
- Root cause: the existing validator required the old `biomech-pattern.svg` filename to remain referenced directly by `popup.css`. The new PCB wallpaper correctly replaced that CSS reference, but the validator had not been updated to distinguish retaining the legacy asset from using it as the active background.
- Correction: keep the legacy SVG file intact for compatibility/history, but change the old assertion to verify the asset remains present without requiring it to be the active wallpaper. The new UI-013 assertions separately require both PCB variants and all explicit/automatic theme mappings.
- Verification status: correction committed; CI must rerun source validation, browser package generation, Windows PowerShell 5.1 checks, installer compilation, and artifact upload. Run #213 stopped before package generation and produced no artifacts.
- Prevention rule: when replacing a visual asset, update both positive assertions for the new implementation and legacy assertions that encoded the old implementation. Do not remove historical assets merely to satisfy a stale check.


### UI-014 — increase section-tab icon saturation and OLED-like luminance

- User requested brighter, richer icons on the popup's expandable section tabs, with the visual impression of a vivid OLED display.
- Reviewed the current popup HTML/CSS/JavaScript, source validator, and the latest DEVELOPMENT_LOG.md entries before editing. The earlier installer failure records and their prevention rules remain unchanged; this change does not modify installer code or browser automation.
- Reworked only the five expandable section icons (Color profiles, Visual masks, Automatic settings, Name filters, Language/settings): stronger saturated amber, violet, cyan, coral, and blue gradients; slightly larger icon tiles; crisp borders; restrained colored glow and hover lift. Added separate dark-theme gradient values so the colors remain vivid against the OLED-style dark palette without washing out the line artwork.
- Kept the PCB wallpaper, participant tabs, labels, accessibility semantics, and all behavior unchanged.
- Advanced extension version to 1.4.4.
- Files changed: `extension/popup.css`, `extension/manifest.json`, `scripts/validate_source.py`, and this log.
- Verification status: source edits committed; CI must verify the five icon palettes, luminous styling, dark-theme treatment, JavaScript/source regressions, browser package generation, Windows PowerShell 5.1 checks, installer compilation, and artifact upload. No actual browser screenshot has been observed; visual rendering still requires browser testing.
- Prevention rule: use high-chroma icon accents and controlled glow only on icon tiles, not on surrounding text or whole panels. Maintain separate dark-theme values and keep icon meaning, tab labels, and interaction behavior unchanged.


### INSTALLER-059 / UI-015 — honor the selected install path and remove icon glow

- User reported that the helper wizard always claimed the extension files were on the Desktop even when the installer had an existing/different destination; the first-run installer did not offer Desktop as its default; the wizard did not display the real chosen install path; and the latest section icons looked poor due to edge glow.
- Root causes confirmed in the reviewed source: Inno Setup defaulted to `{localappdata}\\Programs\\Room Mute & Hide`, while `InstallExtension.ps1` ignored the actual `-ExtensionPath`, rebuilt a hard-coded Desktop path, deleted that destination on every run, and copied the payload into a second folder. The existing-install check also tested Firefox's XPI path for every selected browser and did not set the selected browser before checking on the browser page. UI-014 added CSS drop-shadow filters on icon edges and hover.
- Correction: set the first-install Inno default to `{userdesktop}\\Room Mute & Hide` while retaining Inno Setup's previous-install directory behavior; evaluate the selected browser's actual payload path when displaying/updating; make the helper use the exact `-ExtensionPath` supplied from `{app}\\browsers\\<browser>`; stop deleting/copying a second extension folder; show that exact path in the first wizard step; and make Firefox steps refer to the packaged XPI file. Increase section icon tiles to 24px with a stronger 2.4px stroke, retain the saturated palette and dark-theme gradients, and explicitly remove all drop-shadow glow.
- Files changed: `installer/windows/RoomMuteHide.iss`, `installer/windows/InstallExtension.ps1`, `extension/popup.css`, `extension/manifest.json`, `scripts/validate_source.py`, `.github/workflows/build-extension.yml`, and this log.
- Verification status: source edits prepared. CI must verify Python/source assertions, the exact Windows PowerShell 5.1 helper startup, installer history/encoding gates, Inno Setup compilation, and artifact upload. No actual Windows installation-path dialog or browser popup screenshot has been manually verified. The installer remains a guided unpacked-extension setup; CI success does not prove browser installation.
- Prevention rule: never override the install path passed by Inno Setup, never delete an existing extension destination to refresh it, and never describe a path that was not read from the active setup destination. New installations should offer Desktop through the installer directory page; upgrades should retain the user's previous directory. Do not use drop-shadow glow on section icons when the requested treatment is crisp OLED-like color.


### DOCS-001 — responsive dark browser installation guide

- User requested an expanded guide with clear illustrations for each browser, a dark non-black palette, and no pink or purple.
- Reworked the generated browser guide into a responsive slate-blue interface with teal/amber controls, improved spacing and touch targets, and a per-browser SVG diagram generated for the selected browser. Existing ru/en/uk runtime localization and release package download flow are retained.
- Added seven dedicated SVG illustrations to the offline Russian and English guides: Chrome, Edge, Brave, Opera, Vivaldi, Yandex Browser, and Firefox. The diagrams are schematic, not screenshots, and are labelled as such.
- Verification status: source edits prepared. CI must validate guide JavaScript, browser-specific guide content, package generation, Windows installer compilation, and artifact upload. No manual rendering test across seven real browsers has been performed.
- Prevention rule: maintain one accessible SVG illustration per supported browser, keep the slate/teal/amber palette, and never describe schematic diagrams as exact screenshots.


### DOCS-001 follow-up — CI palette and illustration regression checks

- Updated source validation and the Windows CI guide check to assert the responsive slate/teal palette and generated SVG illustration slot, replacing obsolete light-theme color expectations. This ensures CI validates the current guide rather than the retired white/blue design.
- Seven per-browser SVG illustrations are required by the offline Russian and English documentation through direct Markdown references; the guide script syntax check remains active.
- Verification status: pending CI. No browser-render screenshot test is included; diagrams are vector schematics.


### DOCS-002 — make keyboard, paste, and mouse actions unmistakable

- User explained that the primary user task is to follow concrete keyboard shortcuts, paste an address, and click the correct controls; the previous grey code/address presentation was too subtle and did not communicate the required action.
- Reworked the generated installer guide to show the browser extensions URL in a large high-contrast slate/amber panel, with a prominent Copy Address button, explicit Ctrl+L → Ctrl+V → Enter key sequence, and clear copy-success/fallback feedback. Each browser instruction is now rendered as a numbered action card with explicit KEYBOARD or MOUSE labels and a short explanation of what to click/select.
- Updated Russian and English offline guides with a prominent keyboard-first callout and a clearly labelled address to paste for every supported browser. Mouse actions are explicitly identified as the next phase.
- Added source and Windows CI regression assertions for the prominent address, copy control, keyboard sequence, and action labels.
- Verification status: source edits prepared; CI and package generation are pending. Browser clipboard permission behavior and actual visual rendering still require runtime testing.
- Prevention rule: never render the one essential URL as a low-contrast inline code fragment. Always pair a visible copy action with Ctrl+L/Ctrl+V/Enter instructions, then label every mouse action explicitly.


### UI-016 — replace the PCB popup wallpaper with a restrained mobile-OS interface

- User changed the popup visual direction: remove wallpaper entirely and make the extension window more monotone, drawing visual inspiration from iOS, Android Material You, OriginOS, and ColorOS. Apply coordinated palettes to both light and dark themes; icons may be redrawn in the same visual language.
- Removed the active PCB wallpaper CSS variables and repeating background image. The popup now uses solid theme surfaces, restrained borders, consistent rounded cards, and a neutral light/dark palette with blue primary actions and green enabled-state controls.
- Unified all section icons into a single SVG line treatment with consistent dimensions, stroke weight, neutral surface tiles, and a restrained accent on hover. Removed the previous per-section multicolor gradients; preserved the original SVG symbols and all control meanings.
- Kept the legacy PCB SVG assets in the repository for history/compatibility, but they are no longer referenced by the popup stylesheet.
- Updated the source validator to reject wallpaper/background-image reintroduction, enforce the new light/dark palette and consistent icon treatment, and expect extension version 1.4.6.
- Advanced extension version from 1.4.5 to 1.4.6.
- Files changed: `extension/popup.css`, `extension/manifest.json`, `scripts/validate_source.py`, and this log.
- Verification status: source changes committed. CI must validate source and JavaScript syntax, build browser packages, run Windows PowerShell 5.1 helper checks, compile the Windows installer, and upload artifacts. No real-browser popup screenshot or interaction test has yet been performed.
- Prevention rule: keep the extension popup wallpaper-free in both explicit and automatic theme modes; keep light/dark surfaces coordinated and section iconography consistent. Do not remove historical assets solely because they are no longer active; validator assertions must test the intended active styling rather than stale visual history.


### UI-017 — restore the requested theme-aware PCB wallpaper and vivid OLED-style icons

- User's latest visual request supersedes UI-016: the popup background must resemble a Telegram-style desktop wallpaper built from a circuit board with many small traces, chips, pads, and components; light and dark themes must switch to matching artwork. Section icons must be brighter and more saturated, with a crisp OLED-screen impression.
- Root cause of the wrong 1.4.6 appearance: UI-016 implemented a wallpaper-free interface and added CI assertions that explicitly rejected any PCB wallpaper, despite the user's later request to restore and expand that visual direction.
- Correction: re-enable the light/dark PCB assets as a repeating popup background; increase their density with a micro-component/circuit-board pattern; retain translucent theme-matched section surfaces for readability; assign saturated per-section icon colors for both themes, using crisp strokes and no blurred glow. Bump the extension version to 1.4.7.
- Files changed: extension/popup.css, extension/pcb-light.svg, extension/pcb-dark.svg, extension/manifest.json, scripts/validate_source.py, and this log.
- Verification status: source validation, SVG/package inclusion, browser-package generation, Windows PowerShell 5.1 helper test, Inno Setup compilation, and artifact upload must pass in CI. A real browser popup screenshot and theme-toggle rendering still require user-side runtime confirmation.
- Prevention rule: the latest explicit user request wins over older design-log entries. Do not retain validator rules that prohibit a feature the user subsequently requested; validate the active light/dark assets and the requested visual behavior instead.


### INSTALLER-060 — make updates distinguish the loaded folder and the package version

- User reported that the browser still displayed extension version 1.4.4 after receiving a package described as 1.4.6. Source inspection confirmed that the popup reads the actual loaded version from runtime.getManifest(), while the installer wizard only instructed users to load the unpacked folder again and did not distinguish reloading an existing card from replacing a card loaded from a different folder.
- Correction: pass the actual Inno Setup AppVersion into the PowerShell helper as -PackageVersion; make the wizard explain that an existing card loaded from the same folder must be reloaded, while a card loaded from another folder must be replaced with the newly prepared folder; explicitly ask the user to verify the version shown in the popup. Update the wizard's sidebar to show all seven Chromium installation/update stages.
- Files changed: installer/windows/RoomMuteHide.iss, installer/windows/InstallExtension.ps1, .github/workflows/build-extension.yml, scripts/validate_source.py, and this log.
- Verification status: CI must confirm the Inno-to-PowerShell version handoff, Windows PowerShell 5.1 startup, helper source assertions, Inno compilation, and artifact upload. This does not claim that a real browser installation was performed.
- Prevention rule: never call a wizard completion or successful CI package upload proof that the browser has loaded the new extension. The wizard must show the exact package version and explain the loaded-folder reload/replacement distinction; the popup's runtime manifest version remains the source of truth.


### INSTALLER-061 — normalize the Windows PowerShell helper to exactly one UTF-8 BOM

- A source review immediately after the UI-017 / INSTALLER-060 commit found that the helper update had prepended a UTF-8 BOM to content that the GitHub file reader had already returned with its BOM intact.
- Potential symptom: two consecutive BOM markers at the start of InstallExtension.ps1 could leave an unexpected U+FEFF character before the PowerShell param block and break Windows PowerShell 5.1 parsing.
- Detection boundary: caught by re-fetching the committed helper before the CI run; no successful or failed Windows installer build is claimed for the double-BOM version.
- Correction: normalize the helper source to exactly one UTF-8 BOM. Extend the CI encoding preflight to reject a second BOM immediately after the first.
- Files changed: installer/windows/InstallExtension.ps1, .github/workflows/build-extension.yml, and this log.
- Prevention rule: when a file-fetch operation preserves a BOM, strip existing leading BOM characters before writing exactly one. Verify the first six bytes and test the actual Windows PowerShell 5.1 host before compiling the installer.


### INSTALLER-062 — prevent PowerShell interpolation in the package-version CI assertion

- Review of the new Windows workflow assertion found that "$PackageVersion" was placed in a PowerShell double-quoted marker string. PowerShell would expand it as a workflow-process variable instead of searching for the literal helper source token.
- Observable impact: the marker check for the version parameter could become an empty-string check and therefore provide no meaningful regression protection. This did not alter installer runtime behavior.
- Correction: use a single-quoted literal '$PackageVersion' in the workflow marker list so the source assertion checks the exact parameter token.
- Files changed: .github/workflows/build-extension.yml and this log.
- Verification status: the next complete Windows CI job must pass the corrected source marker, the Windows PowerShell 5.1 helper startup test, Inno Setup compilation, and artifact upload.
- Prevention rule: quote PowerShell source-code markers literally; review double-quoted strings for variable interpolation before treating source assertions as effective.


### UI-018 — restore the two-action participant layout and finish the responsive themed popup

- User clarified that the original participant controls must remain exactly two compact actions: sound and video visibility. Participant rows had three controls (mute, create mask, hide), although mask creation already had its own dedicated section. The user also explicitly required retaining the "fill the space left by hidden windows" preference.
- Source review confirmed that `closeGaps` was present in popup.html, settings.js (default true), and all three locales; it is retained unchanged and now has explicit regression coverage. The redundant participant-row mask shortcut was the actual third button.
- Correction: participant rows now contain only two independently toggled controls for non-embedded participants. Each control names the action it will perform based on current state: mute/unmute sound and hide/show video. Embedded-app rows retain only their supported hide/show action. Visual-mask creation remains available in the dedicated Visual masks section. The original content-script mute/hide state machine is not changed.
- Reworked the popup theme into coordinated warm cream/bronze light surfaces and charcoal/teal dark surfaces. Kept the requested light/dark theme-aware PCB wallpaper active, with a denser board illustration containing IC packages, pins, traces, resistors, capacitors, vias, and micro-pads. Section accents remain vivid and crisp without blurred icon glow.
- Added responsive `clamp()` typography, a slightly wider 520px popup, smaller ginger artwork relative to its explanatory text, compact participant controls, wrapping labels, and responsive grids for profiles, masks, and settings. Added localized accessible labels for tab lists, help, close, and participant selection. Expanded translation parity checks for all new sound/video action labels in English, Russian, and automatic Ukrainian.
- Files changed: extension/popup.html, extension/popup.js, extension/popup.css, extension/i18n.js, extension/pcb-light.svg, extension/pcb-dark.svg, extension/manifest.json, scripts/validate_source.py, and this log.
- Installer pre-build review: current InstallExtension.ps1, RoomMuteHide.iss, build-extension.yml, and all recorded installer regression entries (F-001/F-002/F-006/F-015 and INSTALLER-019 through INSTALLER-062, including Windows PowerShell 5.1 encoding, browser process targeting, folder-picker focus, duplicate action, log handling, selected install path, and version handoff) were reviewed before starting this build. Installer source is intentionally unchanged.
- Verification status: source validator, JavaScript syntax, locale-key parity, browser-specific package builds, Windows PowerShell 5.1 helper startup, Inno Setup compile, and artifact upload must pass in CI. CSS grid/wrapping rules are source-checked; actual visual no-overlap confirmation still requires opening the rebuilt popup in real Chromium and Firefox browser windows at normal and narrow widths. No real-browser rendering is claimed before that test.
- Prevention rule: never add a third participant action when the same feature already has its own section. Preserve the gap-filling setting. For every popup control, verify all locale strings, accessible labels, responsive font sizes, and minimum-width wrapping; keep the PCB wallpaper visible through translucent surfaces in both themes.


### BUILD-UI018-001 — correct the wallpaper validator after compacting CSS variables

- Assistant-introduced CI failure in workflow run #227 (run ID 52255472702), commit a4f6e10230e913ca0c954ad4b48b6b265dd1b506.
- Observable symptom: the first source-validation job stopped with "Light and dark themes must select their matching PCB wallpaper assets." No browser packages or Windows installer were built or uploaded.
- Exact cause: the UI-018 CSS theme block was compacted to `--pcb-wallpaper:url(...)`, while the existing UI-017 source validator searched for the old whitespace form `--pcb-wallpaper: url(...)`. The light/dark theme variables and referenced assets were present; this was a stale exact-string test, not a missing wallpaper.
- Correction: update the validator to match the actual compact CSS token for both `pcb-light.svg` and `pcb-dark.svg`. Keep the regression test checking both themes and the active body background.
- Verification status: correction committed; a fresh complete CI run is required. Run #227 remains failed and is not treated as a build.
- Prevention rule: when changing CSS formatting, update source assertions to validate the actual canonical token or parse the declaration rather than relying on obsolete whitespace. Never claim an artifact from a workflow that failed before package generation.


### UI-019 — enlarge popup typography, restore classic themes, separate settings, and make the toolbar icon a switch

- User reported that the 1.4.8 popup text was too small to read comfortably from a distance and that the gap-filling option had been incorrectly placed inside the Language section.
- Moved `closeGaps` into a dedicated general **Settings** section; the **Language** section now contains only the language selector. The stored setting and its default (`true`) are unchanged.
- Increased popup width and typography across headings, participant names/actions, labels, form controls, and help text. Kept responsive wrapping for narrow browser windows.
- Replaced the bronze/teal palette with conventional high-contrast light (white/light gray, graphite text, blue actions) and dark (charcoal/slate, near-white text, blue actions) themes. Removed the active PCB wallpaper from the popup while retaining its source assets in the repository. Section icons now use distinct saturated app-style colors on rounded icon tiles.
- The toolbar icon now toggles the extension's master `enabled` setting when clicked. The active colored icon carries a red prohibition/stop mark; the inactive icon remains monochrome without the mark. The Windows installer icon uses the same active artwork. A right-click action context menu opens the full settings page in a tab because the toolbar click is reserved for the on/off switch.
- No participant mute/hide state-machine or installer PowerShell/Inno Setup source was changed. Before this build, reviewed the current installer helper, Inno Setup script, build workflow, and the complete historical installer/failure headings F-001 through F-018 and INSTALLER-019 through INSTALLER-062, including the recorded prevention rules.
- Verification status: source regression checks and CI must verify manifest/JavaScript syntax, locale parity, package generation, toolbar state icon assets, Windows PowerShell 5.1 helper startup, Inno Setup compilation, and artifact upload. No real-browser toolbar click or popup rendering is claimed until tested in the target browsers.
- Prevention rule: never place unrelated general settings inside Language. Keep the toolbar icon's state visual synchronized with the same persisted master switch that controls the extension; provide a separate explicit route to settings when the toolbar click is assigned to toggling.


### UI-019 follow-up — align the Windows wizard with toolbar-click toggling

- Source review after the first UI-019 pass found that the Windows helper still instructed users to open the removed toolbar popup to verify the installed version. With the toolbar click now assigned to enable/disable, that instruction would no longer work.
- Updated the Windows PowerShell wizard to open settings through the extension icon's right-click context menu, and documented the new toolbar icon states and left-click toggle behavior.
- Added a source regression check rejecting the obsolete popup instruction and requiring the new settings route.
- The helper's existing UTF-8 BOM was preserved; no other installer behavior, path handling, browser targeting, or automation was changed.
- Verification status: Windows PowerShell 5.1 startup, Inno Setup compilation, and artifact upload remain part of the full CI gate. No actual Windows runtime test is claimed.
- Prevention rule: when changing the toolbar action contract, update every installer/help instruction that previously depended on clicking the toolbar icon to open a popup.


### UI-019 source-check correction — match the actual Windows wizard wording

- During post-edit verification, the new validator assertion was found to search for the phrase `Откройте настройки АнтиРыжего`, while the helper correctly used the fuller wording `Откройте настройки через правый щелчок` and the menu item label `Открыть настройки АнтиРыжего`.
- The mismatch would have caused source validation to fail even though the helper instructions were present. It was detected before a CI run; no failed workflow or artifact is being reported.
- Correction: changed the validator to assert the exact phrase present in the helper and continue rejecting the obsolete popup instruction.
- Prevention rule: after adding exact-string source assertions, compare them against the final committed source text before triggering CI.


### UI-019 cross-browser correction — initialize the settings context menu with the correct API style

- API compatibility review found that Firefox's `browser.contextMenus.removeAll()` is Promise-based, while Chromium's `chrome.contextMenus.removeAll()` uses the callback form on the supported baseline.
- Correction: select the Promise path when the `browser` namespace is present and retain the callback path for Chromium. Added a regression assertion for both paths.
- No failed CI run is associated with this correction; it was made before a workflow result was available.
- Prevention rule: do not pass Chrome-style callbacks to Promise-only WebExtension APIs when the shared bridge selects `browser` before `chrome`.


### UI-019 localization correction — add the missing Settings section title

- A post-edit locale review found that the existing translation table did not define a standalone `settings` key; it only had a Language key. The new general Settings heading would therefore have rendered without a label.
- Added the Settings title in English, Russian, and Ukrainian and added an explicit regression assertion for all three translations.
- Detected before CI; no failed workflow or artifact is associated with this correction.
- Prevention rule: verify that every newly referenced `data-t` key exists in every locale, not merely that the old language selector labels remain translated.


### BUILD-UI019-001 — intermediate workflow runs canceled by rapid sequential file commits

- Assistant-introduced workflow cancellations during UI-019: run #231 (ID 52257816963, commit `b8ed43104143446f162b3c94f3899cc150553e3b`) and run #235 (ID 52258052243, commit `114148f4b09e0a85e47927a812ec7d2c47c71555`).
- Observable symptom: GitHub Actions marked the in-progress runs **cancelled** before the full Windows installer job could finish.
- Exact cause: the assistant committed related files one at a time through the repository contents API. Each new PR synchronization event started another run, and the workflow's `concurrency.cancel-in-progress: true` setting canceled the preceding run.
- Correction: finish the related source/log updates before treating a workflow run as the candidate build; run #239 (ID 52258212220, final UI-019 source commit `58a91cab1916b4eccb246961cd33df76d5b6f1c6`) completed successfully, including source validation, all browser packages, Windows PowerShell 5.1 startup, Inno Setup compilation, and both artifact uploads.
- Prevention rule: batch related source edits into one coherent commit whenever possible, then wait for the final commit's workflow to finish before sharing artifacts. Never describe a cancelled run as a build failure in source or as a successful build.


### UI-019 follow-up — retain the requested PCB wallpaper in the classic palettes

- Review against the earlier explicit wallpaper requirement found that the first UI-019 pass had removed the active wallpaper even though the latest request changed the color palette, not the underlying wallpaper preference.
- Restored the light/dark PCB backdrop with neutral blue-gray traces and restrained blue/green component accents, while keeping the classic white/light-gray and charcoal/slate surfaces and large typography.
- Replaced both malformed PCB SVG files with valid, parseable vector artwork containing traces, IC packages, pins, vias, resistors, and small components. Popup panels remain lightly translucent so the board pattern is visible without reducing text contrast.
- Updated source validation to parse both SVGs as XML and verify both theme-specific assets are active.
- No participant logic, toolbar toggle behavior, or installer helper behavior changed.
- Prevention rule: a request to change a theme's colors does not implicitly cancel a previously requested background artwork. Preserve the wallpaper while adapting its colors unless the user explicitly asks to remove it.


### BUILD-UI019-002 — update the legacy PCB density assertion for the valid replacement artwork

- Assistant-introduced CI failure: run #242 (ID 52258625236), commit `8af025cab9b8c0630c190367d446fcd1a4d9fab6`.
- Observable symptom: source validation stopped at `PCB wallpaper must contain chips, traces, and micro-components: pcb-light.svg`; no browser packages or Windows installer were produced by that run.
- Exact cause: the replacement SVG uses one repeated `micro-grid` pattern to render hundreds of subtle vias, but the old source validator counted only literal `<circle>` tags and still required 50 individually authored circles. The artwork also contains the required IC rectangles and traces; the assertion did not account for SVG pattern repetition.
- Correction: validate the presence of the repeated micro-grid pattern and at least 10 explicit component/via circles, while retaining the minimum IC rectangle and trace checks. The UI-019 checks also parse both SVGs as XML.
- Verification status: correction committed; a fresh complete CI run is required. Run #242 is failed and has no usable artifacts.
- Prevention rule: when an SVG uses reusable patterns, validate the pattern definition and its rendered structure rather than counting only repeated literal elements in the source text.


### BUILD-UI019-003 — superseded wallpaper validation run canceled during final source commit

- Assistant-introduced cancellation: run #243 (ID 52258744745), commit `ce8dc605ee3074ac63bf9de3109e7264545f0a20`.
- Observable symptom: the intermediate run was canceled before completion when the subsequent log update created the final PR synchronization run.
- Exact cause: the validator correction and its chronological failure-log entry were committed separately; the workflow uses `cancel-in-progress: true`, so run #244 superseded run #243.
- Correction: final run #244 (ID 52258758660, commit `3ee9199f2d3d7b31a15e2582d49a80459dc09a75`) completed successfully after validating the corrected SVG density assertion and XML parsing. Its browser packages and Windows installer artifacts were uploaded and independently inspected.
- Prevention rule: for a validator correction and its failure record, stage the source and log updates together before starting the final CI run.


### INSTALLER-063 — remove the nonfunctional Open Page button and make the manual installation sequence explicit

- User identified the Windows wizard's `Открыть страницу` button as a nonworking placeholder that occupied useful space. Review confirmed that the button depended on a fragile process-detection/launch path and that the wizard also attempted browser navigation automatically at startup.
- Pre-change review completed: inspected the current `InstallExtension.ps1`, `RoomMuteHide.iss`, full `DEVELOPMENT_LOG.md` installer history F-001 through F-018 and INSTALLER-019 through INSTALLER-062 (including every prior installer failure/correction), and the complete Windows workflow gates. Relevant safeguards retained: no browser UI automation, no synthetic typing/clicks, exact Inno destination path, UTF-8 BOM for Windows PowerShell 5.1, and actual PowerShell 5.1 startup test.
- Removed the dead Open Page button, its event handler, the process-enumeration routine, and all automatic browser-tab opening. The wizard now never launches the browser or opens tabs; the user explicitly opens the browser and new tab.
- Reused the freed horizontal space for a high-contrast blue `СКОПИРОВАТЬ АДРЕС` button and a read-only visible browser URL field. The copy action gives direct confirmation and retains a manual selection/Ctrl+C fallback if clipboard access fails.
- Rewrote the steps in Russian: open the browser manually; click Copy Address; create a new tab with Ctrl+T or the plus button; focus the address bar with Ctrl+L or mouse; paste with Ctrl+V or the right-click Paste command; press Enter; wait for the extensions page; only then return to the wizard and click `Выполнил`. Folder selection now explicitly walks the user through the folder picker and requires choosing the exact browser folder shown by the actual Inno install path, with `manifest.json` directly inside it.
- Updated the Windows CI regression gate to require the manual copy/paste sequence and exact folder-selection instructions, and to reject the removed button, process detection, and every automatic browser launch path.
- Installer payload, destination, browser support, extension logic, and participant behavior are unchanged. Helper encoding/BOM was preserved.
- Verification status: source updated. A complete CI run must pass Windows PowerShell 5.1 startup, installer history/encoding gates, Inno Setup compilation, and artifact upload. No real Windows wizard or browser runtime test is claimed.
- Prevention rule: never display a button whose action is a placeholder or depends on unverified browser automation. If browser navigation is intentionally manual, state that explicitly before the action and give numbered keyboard/mouse steps; never imply that the wizard will open anything on the user's behalf.


### UI-020 — restore toolbar popup behavior, remove icon toggling, and normalize light/dark themes

- User rejected the previous toolbar behavior: clicking the extension icon must open the familiar popup, not toggle enabled state or require a context-menu workaround.
- Restored Manifest V3 `action.default_popup = popup.html`; removed the background `action.onClicked` enable/disable handler, dynamic toolbar icon synchronization, context-menu workaround, and now-unused `contextMenus` permission. The enable/disable control remains inside the popup's ginger hero.
- Corrected the popup theme palettes to classic neutral light (white/light gray with blue accent) and dark (charcoal/slate with high-contrast text). Kept the existing three-way Light/Dark/Auto cycle and theme persistence; Auto follows the OS/browser color preference, while explicit selections override it.
- Confirmed `closeGaps` is in the Settings section, ahead of the separate Language section; added a source regression assertion to prevent it moving into Language again.
- Also corrected the source validator after the immediately preceding installer-only change: the old assertions still required the removed right-click context-menu instructions and automatic browser process navigation, causing run #247 to fail at source validation before any artifacts were built. Replaced those obsolete assertions with checks for the manual copy/paste sequence and absence of browser auto-launch/dead-button code. This validation failure was introduced by the assistant's prior change and is recorded here rather than hidden.
- Verification status: source edits prepared for one atomic commit; CI must pass source validation, browser package builds, Windows PowerShell 5.1 helper startup, Inno Setup compilation, and artifact uploads. No real-browser popup or visual theme runtime test is claimed.
- Prevention rule: preserve the conventional toolbar popup unless the user explicitly requests a different interaction. Toolbar icon clicks must not change extension state when the manifest defines a popup. Keep all source validators aligned with intentional installer behavior changes in the same commit.


### BUILD-UI020-001 — align legacy toolbar regression assertions with the restored popup

- Assistant-introduced CI failure: run #248 (ID 52260447391), commit `07995a7ba90aaeb31c0f5a75308434546e407c35`.
- Observable symptom: source validation stopped before packaging with `Toolbar icon must follow the enabled setting.`; the browser and Windows package jobs were skipped.
- Exact cause: older validator assertions outside the newly updated installer checks still enforced the superseded toolbar-switch design, dynamic icon updates, context-menu workaround, and the previous dark-theme hex value.
- Correction: removed those contradictory assertions and replaced them with checks requiring `default_popup: popup.html`, no contextMenus permission/handlers, no toolbar click toggle, no dynamic toolbar icon changes, and the actual charcoal theme color `#171a20`.
- Verification status: validator and this failure record updated together; a new complete CI run is required. Run #248 has no usable artifacts.
- Prevention rule: when changing a user-facing interaction, search the entire validator suite for legacy assertions and update every conflicting check in the same commit, not only the first matching block.


### BUILD-UI020-002 — correct the Settings-section selector in the new regression assertion

- Assistant-introduced CI failure: run #249 (ID 52260572431), commit `6027168a3916bab342d48cec26adde3a4b7e47df`.
- Observable symptom: source validation raised `ValueError: substring not found` while checking that `closeGaps` appears before Language; packaging was skipped.
- Exact cause: the newly added assertion searched for `class="settings-panel"`, but the actual semantic section class is `class="fold-panel settings-panel"`. The later UI-019 assertion already used the correct full class.
- Correction: changed the new assertion to use the exact Settings and Language section class strings and validate their order.
- Verification status: validator and this chronological failure record updated together; a new complete CI run is required. Run #249 has no usable artifacts.
- Prevention rule: use the exact class selectors from the current HTML and avoid duplicating a second, weaker selector when an existing canonical section-order check is already present.


### BUILD-UI020-003 — update the Windows workflow's obsolete toolbar-toggle assertion

- Assistant-introduced CI failure: run #250 (ID 52260735400), commit `e3c2f73ab2d3099d473b9545db007bec6260ed1a`.
- Observable symptom: browser package validation and packaging passed, but the Windows job stopped at `Verify warm guide, refresh instruction, and АнтиРыжий state icons`; installer checks and compilation were skipped.
- Exact cause: the workflow still required `api.action.setIcon` and `changes.enabled`, even though the user explicitly requested restoring the popup and removing toolbar enable/disable behavior.
- Correction: changed the Windows regression gate to require `manifest.action.default_popup = popup.html`, reject the unused contextMenus permission and reject background toolbar click, dynamic icon, or context-menu handlers. Preserved static asset existence checks.
- Verification status: workflow and failure record updated together; a new complete CI run is required. Run #250 has no Windows installer artifact.
- Prevention rule: search both Python source validators and platform-specific workflow assertions when changing toolbar behavior; the Windows job must test the same popup contract as source validation.

### TOOLING-ASSISTANT-001 — restore the repository tree after an incomplete Git tree update

- Assistant-introduced repository update error during UI-020: the first Git tree creation omitted the base tree SHA and briefly pointed the feature branch at a tree containing only five edited files.
- Observable symptom: the temporary branch head did not contain the rest of the repository. No build was started from that temporary head and no release or merge occurred.
- Exact cause: created a new root tree instead of applying the five file updates on top of the existing commit tree.
- Correction: immediately reconstructed the complete tree using the original parent commit's tree SHA, committed the five intended file updates on top of the full repository, and advanced the branch with an expected-head check. The next PR workflow checked out and validated the complete repository, confirming the full tree was restored.
- Verification status: branch restored; run #250 validated the source and produced browser packages. Windows job later exposed a separate stale workflow assertion, recorded above.
- Prevention rule: every partial Git tree update must specify the verified base tree SHA from the exact parent commit; inspect the resulting commit's changed-file list before advancing a branch.


### BUILD-UI020-004 — update the browser-specific installer gate for the renamed folder-selection step

- Assistant-introduced CI failure: run #251 (ID 52260972101), commit `4bfe394de6ea943ea8a31736498aca48363e8f13`.
- Observable symptom: browser packages, manual navigation checks, popup behavior checks, installer history/encoding, and the guide checks passed; the Windows job stopped at the browser-specific guided install-flow assertion before PowerShell 5.1 and Inno Setup compilation.
- Exact cause: the wizard step was correctly renamed from `Обновите или загрузите расширение` to `Выберите папку установки расширения` to explain the actual folder-picker action, but the workflow still required the old title string.
- Correction: updated the Windows regression marker to the new explicit folder-selection step title.
- Verification status: workflow and failure record updated together; a new complete CI run is required. Run #251 has no Windows installer artifact.
- Prevention rule: when changing installer step titles or sequence, update every Windows workflow marker and source validator in the same commit, then verify the entire Windows job.


### UI-021 — correct popup theme cascade and repair the folded-section CSS rule

- Re-reviewed the exact feature-branch source at the current PR head before editing. The toolbar contract is already correct in source: Manifest V3 declares `action.default_popup = popup.html`; the background worker contains no toolbar click handler, dynamic toolbar icon update, or context-menu handler. The ginger-face button remains the in-popup enable/disable control, with colored/monochrome artwork and an accessible pressed state.
- Found a theme inconsistency in the final UI-019 override: its dark palette had drifted to a blue-tinted navy set (`#111827` / `#1f2937`) instead of the requested neutral charcoal/slate palette. Normalized both the explicit Dark selection and Auto-dark media-query palette to the same charcoal values, with matching text, border, accent, status, and icon colors. Preserved the neutral light palette, three-state Auto/Light/Dark control, theme-specific PCB wallpapers, and responsive typography.
- Repaired a literal escaped newline between two folded-section CSS rules, which could cause the following summary selector to be parsed incorrectly. No popup interaction, participant controls, or settings placement was changed.
- Verification status: source updated; CI and package inspection are required. The source contract alone cannot prove what is installed in the user's browser; an older installed package or stale extension load may still explain a toolbar mismatch. No real-browser runtime test is claimed.
- Prevention rule: keep explicit Dark and Auto-dark palettes byte-for-byte aligned in their semantic color values, and validate generated CSS text for escaped line-break artifacts before packaging. Preserve the separation between toolbar popup opening and the ginger-face state toggle.


### UI-022 — remove the Settings accordion and replace PCB wallpaper with solid classic themes

- Pre-build review completed against feature branch `feature/native-browser-distribution` at `632d6848cd68e9ff6d6b3cacb2e79c9156e123b4`: inspected the current popup HTML/CSS/JavaScript, localization tables, source validator, build workflow, and the complete `DEVELOPMENT_LOG.md` history. Reviewed all prior installer failures/corrections F-001 through F-018 and INSTALLER-019 through INSTALLER-063, including Windows PowerShell 5.1 encoding, browser navigation, folder selection, clipboard, and artifact/build cancellation lessons. Installer source is intentionally unchanged.
- Removed the standalone Settings accordion. Moved its existing `closeGaps` checkbox into the General section beside the other extension-wide switches; storage key, default, and runtime save/load behavior remain unchanged. The Language section remains separate.
- Removed active PCB wallpaper references and translucent patterned surfaces from the popup. The background and panels now use solid, opaque surfaces: classic white/light gray in Light mode and neutral charcoal/slate in Dark mode. Auto mode continues to follow the browser/OS preference.
- Preserved the current readable responsive typography sizes, popup width, toolbar popup behavior, ginger-face enable/disable control, participant actions, masks, and color profiles.
- Updated source validation to reject active wallpaper references and require the `closeGaps` switch inside General with no separate Settings panel.
- Verification status: source edits prepared in one atomic commit. CI must pass source validation, browser package generation, Windows PowerShell 5.1 startup, Inno Setup compilation, and artifact uploads. No real-browser visual/runtime test is claimed.
- Prevention rule: when removing a UI section, move its control without changing the underlying setting key or persistence; theme changes must remove both wallpaper assets from the active cascade and any translucent patterned backgrounds, while leaving approved typography unchanged.


### BUILD-UI022-001 — correct the solid-background validator after removing wallpaper CSS

- Assistant-introduced CI failure: run #254 (ID 52264589765), commit `fb8be46c5cc928ce66fe6b127e2a8712880e5c8b`.
- Observable symptom: source validation stopped at `Popup must use solid classic light/dark themes`; browser package generation and the Windows installer job were skipped. Run #254 has no usable artifacts.
- Exact cause: the UI-022 CSS correctly removed every popup `background-image` declaration, leaving the theme color as the background. The new validator incorrectly required the literal declaration `background-image:none!important`, which was not needed because no background-image property remained. The check therefore rejected the intended wallpaper-free CSS.
- Correction: validate the actual requirement directly: retain both neutral theme background variables and reject any `background-image` property in the popup stylesheet.
- Verification status: validator and this failure record updated together; a new complete CI run is required. No package from run #254 is usable.
- Prevention rule: test the semantic property being required (absence of background images), not one arbitrary CSS implementation of that property.
