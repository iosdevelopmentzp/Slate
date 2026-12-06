---
name: build-and-run
description: "Build, test, smoke-run and install Slate from the command line: Scripts/build.sh (layer check plus xcodebuild), Scripts/test.sh (swift test on the package), check-layers.sh, run.sh, quit.sh, install.sh, the Debug bundle id, the picture script ui-shots.sh, swift build and swift test on Packages/SlateKit, the headless launch check, and fixes for common xcodebuild, Swift 6 compiler, layer-check and menu bar app problems."
---
> Copied from DevHub at bootstrap. Examples still name DevHub features (worktrees, simulators, git commands). Read them as patterns; the Slate types are in `docs/ARCHITECTURE.md`. Update this file when the thing it describes changes in Slate.


# Build and Run

## Commands

| Command | Result |
|---|---|
| `Scripts/build.sh` | Runs `Scripts/check-layers.sh`, then a Debug build of the app into `DerivedData/`, prints the `.app` path. Use after every code change |
| `Scripts/test.sh` | `swift test -q` on `Packages/SlateKit`, prints one summary line, forwards the exit code. Use after every code change |
| `Scripts/test.sh --skip integration` | Same without the suites named `*IntegrationTests` (the ones that run `git` and `sh`) |
| `Scripts/test.sh --filter WorktreesStoreTests` | One suite, a test target (`SlateDataTests`) or a test name. Any other `swift test` argument passes through |
| `Scripts/check-layers.sh` | The lint only. Prints `layers: ok` or every violation |
| `Scripts/build.sh Release` | Same as `build.sh` with the Release configuration |
| `Scripts/run.sh` | Debug build ("Slate Debug", `local.slate.app.debug`), quits the running Debug build with `Scripts/quit.sh`, starts the binary directly, not with `open` (a copy with a new bundle id started with `open` cannot read `~/Documents`). The installed Slate keeps running |
| `Scripts/quit.sh [app] [bundle id]` | Quits only the Debug build by default: found by the path of its binary, checked by its bundle id. `install.sh` passes `/Applications/Slate.app local.slate.app` to quit the installed Slate before it replaces it |
| `Scripts/install.sh` | Release build copied to `/Applications/Slate.app` and opened, then `install-skills.sh`. Use for daily use and for every manual check |
| `Scripts/install-skills.sh` | Run by `install.sh`. Copies `Skills/` to the store `~/Library/Application Support/Slate/skills/` and links the skills of its list into `~/.claude/skills/` and `~/.copilot/skills/`. Only a missing path or a link into a `Skills/` folder is ever changed; ends with 0. Never run it with the defaults in a session: set `SLATE_SKILLS_SOURCE`, `SLATE_SKILLS_STORE`, `SLATE_CLAUDE_SKILLS` and `SLATE_COPILOT_SKILLS` (and `HOME`) to a temporary folder, as `InstallSkillsIntegrationTests` does |
| `Scripts/ui-vault.sh <folder>` | Writes the sample notes folder of the UI pictures |
| `Scripts/ui-shots.sh <out> [scene…]` | Builds the picture copy (`local.slate.app.shots`) and takes the pictures of `docs/ui-redesign-plan.md` appendix D. Takes the screen for about 10 minutes; ask the owner first. `docs/PLAYBOOK.md` section 15 |

Two bundle ids (ADR 0031 point 13): Release is `local.slate.app`, the installed Slate; Debug is `local.slate.app.debug`.
A build that is not the installed app has its own settings, its own support folder
(`~/Library/Application Support/Slate Debug/`), no update check, no default global shortcuts, the `slate-debug://`
scheme and no Services entry. It asks for a notes folder at its first launch and proposes `~/Slate Debug`. Manual
checks stay on the Release build.

A clean `build.sh` prints `layers: ok` and the app path (plus at most one `IDERunDestination` noise line from
xcodebuild). Any other output is an error or a warning and must be fixed. A clean `test.sh` prints one
`Test run with N tests in M suites passed` line. `SKIP_LAYER_CHECK=1 Scripts/build.sh` skips the lint; use it only
while a move is half done, never before a commit.

## The package from the command line

```sh
swift build --package-path Packages/SlateKit
swift build --package-path Packages/SlateKit --target SlateDomain
swift test  --package-path Packages/SlateKit --filter SlateDomainTests
```

- `swift build` and `swift test` write to `Packages/SlateKit/.build/` (gitignored). `xcodebuild` writes to
  `DerivedData/`. The two do not share products; the first build in each is slow.
- `swift build --target <Module>` builds one module and its dependencies. Use it to find access errors bottom-up:
  Domain, then Data and Mocks, then UI, then Presentation.
- `#Preview` blocks compile under `swift build`. They render only in Xcode.

## Xcode

- Open `Slate.xcodeproj`. The package shows under Package Dependencies as `SlateKit`.
- `xcodebuild -list -project Slate.xcodeproj` shows the schemes `Slate` and `SlateComposition` (Xcode creates the
  second one for the package product). Build and preview with `Slate`.
- Previews in package files render through the `Slate` scheme. A screen preview needs `.previewEnvironment()`.
- An editor (SourceKit) may show "No such module 'SlateDomain'" in a package file before the first build or after
  a clean. That is index noise. When `swift build` and `Scripts/build.sh` are clean, the code is fine.

## Lint

`Scripts/check-layers.sh` checks what the compiler cannot (`docs/ARCHITECTURE.md` section 13): imports per module,
AppKit only in `SlateData/Workspace/`, `.shared`, `Process(` only in `ShellRunner.swift`, `UserDefaults` only in
`UserDefaultsKeyValueStore.swift`, `NSPasteboard` only in `PasteboardWriter.swift`, `import SlateMocks` in
Presentation only in `PresentationAssembly+Preview.swift`, no top-level `nonisolated` in Domain, Data and Mocks,
`public` only in SlateComposition, `@testable` only under `Tests/`, `Slate/` holds only `SlateApp.swift`, and the
file rule (one top-level type per file, the name matches) over `Sources/` and `Tests/`, and the look rules of
`SlatePresentation` (`look_rules`, ADR 0031): no typed radius, opacity fraction, font size, motion or shadow, no
`.help(`, no formatter outside `SlateUI/Formatters/` (and there only in a `static let`), no `summaries.filter`,
`summaries.sorted`, `summaries.first` or `.visibleNotes.contains` in `Views/` and `Shell/`. Each run also tests the
look rules on samples in a temporary folder (`look_self_test`). The whole check takes about 20 s.
`Scripts/layer-exceptions.txt` lists files allowed to break the file rule, and look-rule exceptions as
`rule <key> <path>  # reason`. Fix the code, not the pattern; widen a pattern only for a false match on a word
inside a string.

## Headless smoke check

Confirms the Debug build starts and stays alive. It has its own settings, so it shows the first launch window:

```sh
APP="$(Scripts/build.sh | tail -1)"
"$APP/Contents/MacOS/Slate" & PID=$!
sleep 3
kill -0 $PID && echo alive || echo crashed
kill $PID
```

## Build settings that matter

App target, in `Slate.xcodeproj/project.pbxproj`:

| Setting | Value | Why |
|---|---|---|
| `ENABLE_APP_SANDBOX` | `NO` | shell commands |
| `CODE_SIGN_STYLE` / identity | Automatic, no team | ad-hoc "Sign to Run Locally" |
| `INFOPLIST_KEY_LSUIElement` | `NO` | a Dock icon and one main window (ADR 0016) |
| `PRODUCT_BUNDLE_IDENTIFIER` | Release `local.slate.app`; Debug `$(SLATE_BUNDLE_IDENTIFIER)` = `local.slate.app.debug` | the Debug build never shares settings or data with the installed Slate |
| `INFOPLIST_FILE` | Release `Config/Slate-Info.plist`; Debug `Config/Slate-Debug-Info.plist` | the Debug build has the scheme `$(SLATE_URL_SCHEME)` (`slate-debug`) and no Services entry |
| `SLATE_BUNDLE_IDENTIFIER`, `SLATE_DISPLAY_NAME`, `SLATE_URL_SCHEME` | Debug only | `ui-shots.sh` overrides them for its copy (`local.slate.app.shots`, "Slate Shots", `slate-shots`) |
| `MACOSX_DEPLOYMENT_TARGET` | `26.4` | |
| `SWIFT_VERSION` | `6.0` | Swift 6 language mode |
| `SWIFT_DEFAULT_ACTOR_ISOLATION` | `MainActor` | |
| `SWIFT_APPROACHABLE_CONCURRENCY`, `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY` | `YES` | the package turns on the same features in `Package.swift` |

The local package reference (`XCLocalSwiftPackageReference "Packages/SlateKit"`) and the `SlateComposition` product
dependency are in `project.pbxproj`. Change settings with `sed` or `perl -pi` on the matching line. Never touch the
file reference sections. Package settings live in `Packages/SlateKit/Package.swift`.

## Common problems

| Symptom | Fix |
|---|---|
| `'X' is inaccessible due to 'internal' protection level` | Another module uses it: add `package` (and an explicit `package init` for a struct) |
| `… is not available due to missing import of defining module 'SlateUI'` | `MemberImportVisibility`: add `import SlateUI` (or `SlateDomain`) to that file |
| swift-frontend crashes in IRGen on a `Binding(get:set:)` or a callback | A partly applied MainActor method was passed where an `@isolated(any)` closure is expected. Wrap it: `set: { build.setIncremental($0) }` instead of `set: build.setIncremental` |
| `xcodebuild: error: … does not contain a scheme named "Slate"` | Open the project in Xcode once, or build with `-target Slate` instead of `-scheme` |
| "No such module" only in the editor | Index noise; build once. Trust `swift build` and `Scripts/build.sh` |
| A test hangs or fails only sometimes | A `Task` inside a store is not awaited. Use `waitUntil { … }`, never `Task.sleep` (`/testing`) |
| Integration suites fail on a machine without git setup | They need `git` in `PATH` and `/bin/sh`. `Scripts/test.sh --skip integration` |
| Build ok, nothing visible | The window may be hidden: click the Dock icon of "Slate Debug" |
| Two Debug instances | `Scripts/quit.sh`, then `Scripts/run.sh`. Never `pkill -x Slate`: it also quits the installed Slate |
| The Debug build shows no notes and says nothing | Its notes folder is under `~/Documents`, `~/Desktop` or `~/Downloads`, and the build was started with `open`. Start it with `Scripts/run.sh`, or use a folder outside them, such as `~/Slate Debug` (`docs/PLAYBOOK.md` section 14) |
| `resource fork, Finder information, or similar detritus not allowed` | `xattr -cr Slate/` |
| Preview fails to render | A screen preview must include `.previewEnvironment()`; a row preview uses `<Row>Model.preview`. Select the `Slate` scheme |
| `layers: SlatePresentation imports SlateData` | The view or store reached past the port: inject the port or the use case through `init`, or add the call to `AppActions` |
| `layers: … holds more than one top-level type` | Split the file, or make the helper `private` when only that file uses it |
| `layers: … (rule radius)` and the other look rules | Use the token or block the message names (`/ui-components`, "Look rules in the layer check") |
| `layers: self-test: rule … does not catch` | A change to `check-layers.sh` broke a look pattern: fix the pattern, not the sample |
| Hover actions flicker | Keep actions in the tree and toggle `opacity`, see `/ui-components` |
