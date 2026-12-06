# Slate

Personal macOS notes app for an iOS developer: one normal window, a Dock icon and a menu bar icon (ADR 0016). Markdown files in a local notes folder, a SQLite search index, task notes with ticket and branch, quick capture from a hotkey.

Current stage: **Phases 2 to 4 built (v1, agents and tables, projects and versions); since then feature by feature** (editor, links, files, self-update, Ask Claude in ADR 0027). The owner's manual checks are open (`docs/STATUS.md`, "Manual checks"). v1 shows only Folders and Notes (ADR 0007); the parked features keep their Domain and Data code, their views are gone (the list is in `docs/STATUS.md`). Folders can be made, renamed, coloured and deleted with Undo; the look is soft and rounded (`docs/UX.md` revision 3, ADR 0031: three planes, one 44 pt line of controls, groups, tokens and shared blocks). The editor is a TextKit 2 rich text editor with a format bar; files stay Markdown (ADR 0008). The quick note field, Settings with backup, and Undo toasts for Move and Trash are done. Tables are block attachments in the editor. Next: the manual checks, then M8 ideas. `docs/STATUS.md` says what is real.

Read first, in this order: this file, the `slate-map` skill, `docs/STATUS.md`, `docs/ROADMAP.md`, then the document for the milestone (`docs/SPEC.md`, `docs/STORAGE-FORMAT.md`, `docs/ARCHITECTURE.md`, `docs/UX.md`). `docs/PLAYBOOK.md` has verified solutions and traps per topic; read its section before touching that topic.

## Project

- Xcode project `Slate.xcodeproj`, one app target `Slate`, macOS 26.4+, Swift 6 language mode, default actor isolation `MainActor`. The target holds only `Slate/SlateApp.swift`, `Assets.xcassets` (the accent colour) and `AppIcon.icon` (the app icon, an Icon Composer document) and links the product `SlateComposition`. `SlateApp` hands the app delegate to `AppContainer` through `@NSApplicationDelegateAdaptor`.
- `Config/Slate-Info.plist` (`INFOPLIST_FILE`) holds the `slate://` URL scheme and the "Add to Slate" service; Xcode merges the generated keys into it (`GENERATE_INFOPLIST_FILE` stays on).
- Two bundle ids (ADR 0031 point 13). Release is `local.slate.app`, the installed Slate. Debug is `local.slate.app.debug`, named "Slate Debug", with `Config/Slate-Debug-Info.plist`: the `slate-debug://` scheme and no Services entry. `AppBuildPolicy` says a build is the installed app only with `local.slate.app`; every other build has its own settings and support folder (`~/Library/Application Support/Slate Debug/`), no update check, no default global shortcuts, and proposes `~/Slate Debug` as its notes folder. The `slate` command and `slate mcp` keep `local.slate.app`.
- Local package `Packages/SlateKit` (tools 6.2, Swift 6). `project.pbxproj` holds the package reference.
- No App Sandbox. Xcode signs ad-hoc (`Sign to Run Locally`); `Scripts/install.sh` signs the installed app again with a local certificate from `~/.config/slate/sign-identity` when the file exists, so macOS keeps permissions between installs (ADR 0003 amendment). No notarization. Keep it this way: the app shells out to `screencapture`, `git` and `open`.
- `INFOPLIST_KEY_LSUIElement = NO`: Slate has a Dock icon and one main window; the close button hides the window (ADR 0016). The menu bar icon and `⌥⌘N` show the window on the current desktop.
- `Slate/` is an Xcode synchronized folder. Edit `project.pbxproj` only for build settings, never for file lists. New code goes into the package, not into `Slate/`.

## Build & Run

| Command | What it does |
|---|---|
| `Scripts/build.sh [Debug\|Release]` | Runs `Scripts/check-layers.sh` and `Scripts/check-deps.sh`, then builds with `xcodebuild -quiet` into `DerivedData/` and prints the `.app` path. `SKIP_LAYER_CHECK=1` skips the check |
| `Scripts/test.sh [args]` | Runs `swift test -q` on the package and prints one summary line. `--skip integration` skips the process suites, `--filter <Suite>` runs one suite |
| `Scripts/run.sh` | Builds Debug, quits the running Debug build (`Scripts/quit.sh`), starts "Slate Debug" as a binary, not with `open` (`docs/PLAYBOOK.md` section 14). Neither script touches the installed Slate |
| `Scripts/ui-vault.sh <folder>` | Writes the sample notes folder for pictures (about 60 notes, fixed ids, dates relative to now). Refuses a folder that exists or looks like a real notes folder |
| `Scripts/ui-shots.sh <out> [scene…]` | Builds its own copy (`local.slate.app.shots`) and takes the pictures of `docs/ui-redesign-plan.md` appendix D over a fresh sample folder. It takes the screen and the keyboard focus. Scenes are files in `Scripts/ui-scenes/`; the helper tool is `Scripts/ui-drive.swift`. See `docs/PLAYBOOK.md` section 15 |
| `Scripts/install.sh` | Builds Release, copies to `/Applications/Slate.app`, installs the `slate` CLI to `~/.local/bin`, then runs `install-skills.sh`, and prints the lines that add `slate mcp` to Claude Code and (when `~/.copilot` exists) to Copilot |
| `Scripts/install-skills.sh` | Run by `install.sh`: copies `Skills/` to `~/Library/Application Support/Slate/skills/` and links `slate` into `~/.claude/skills/` and `~/.copilot/skills/`, `slate-task` into `~/.claude/skills/` only. Never touches a folder, a file or a link that Slate did not make; always ends with 0. Its folders come from `SLATE_SKILLS_SOURCE`, `SLATE_SKILLS_STORE`, `SLATE_CLAUDE_SKILLS` and `SLATE_COPILOT_SKILLS` (ADR 0033, `docs/PLAYBOOK.md` section 13) |
| `Scripts/update.sh` | Run by the app (Update Now in the sidebar): in the build clone `~/Library/Application Support/Slate/source`, fetches `main`, resets to it and runs `install.sh`, writing each step to `~/Library/Application Support/Slate/update/status.json` (ADR 0023). A commit no longer installs anything; the installed Slate offers the update once `main` is pushed |
| `Scripts/generate-vault.sh <folder> <count>` | Writes sample notes for performance checks. `SLATE_PERF_VAULT=<folder> swift test --filter IndexPerformanceTests` times a full scan and a search over it |

Manual checks stay on the Release build (`Scripts/install.sh`); the Debug build is for development only.

Run `Scripts/build.sh` and `Scripts/test.sh` after every change. `build.sh` prints `layers: ok` and the app path; anything else is a layer violation, an error or a warning. `test.sh` prints one `Test run with … passed` line. A failing test, or a missing test for new logic, counts as a failure.

## Layout

Modules, one direction: `Composition → Presentation → Domain ← Data`; Presentation also uses UI and Editor; the CLI uses Domain and Data. The compiler enforces the direction. Full contract in `docs/ARCHITECTURE.md`, short rules in `.claude/rules/`, extra checks in `Scripts/check-layers.sh`.

| Path | Purpose |
|---|---|
| `Slate/` | App host: `SlateApp.swift` (`@main`, `@NSApplicationDelegateAdaptor(AppContainer.self)`), `Assets.xcassets` and `AppIcon.icon`. Nothing else |
| `Config/` | `Slate-Info.plist`: URL scheme and Services, merged with the generated Info.plist |
| `Packages/SlateKit/Sources/SlateDomain/` | models, values, ports, policies, codec, use cases, `Ports`, `UseCases` |
| `…/SlateData/` | live ports: `Files/`, `Index/` (GRDB and FTS5), `Watch/`, `Shell/`, `History/`, `Capture/`, `Secrets/`, `Persistence/`, `System/` (AppKit only here), `Assembly/Ports+Live.swift` |
| `…/SlateMocks/` | mocks and `Ports.mock()` |
| `…/SlateUI/` | the tokens (`Tokens/`) and shared blocks (`Blocks/`) of the UI (ADR 0031), `Tint`, formatters, hints, the toast, the search field |
| `…/SlateEditor/` | the TextKit 2 rich text editor that reads and writes Markdown (ADR 0008); imports nothing from the package |
| `…/SlatePresentation/` | `Shared/`, `Shell/` (`AppWindows`, `RootView`), `Features/<Name>/` |
| `…/SlateComposition/` | `AppContainer` (the app delegate, the only `public` type), `ServicesProvider` |
| `…/SlateTestSupport/` | spies and test helpers |
| `…/SlateCLI/` | the `slate` command |
| `Packages/SlateKit/Tests/` | six test targets (`SlateCLITests` runs the commands over a temporary folder), folders mirror `Sources/` |
| `Scripts/` | `build.sh`, `test.sh`, `check-layers.sh`, `check-deps.sh`, `layer-exceptions.txt`, `run.sh`, `quit.sh`, `install.sh`, `install-skills.sh`, `update.sh`, `generate-vault.sh`, `ui-vault.sh`, `ui-shots.sh`, `ui-drive.swift`, `ui-scenes/` |
| `docs/` | `SPEC.md`, `STORAGE-FORMAT.md`, `ARCHITECTURE.md`, `UX.md`, `ROADMAP.md`, `PLAYBOOK.md`, `BOOTSTRAP.md`, `STATUS.md`, `ui-redesign-plan.md` (the phases of the new UI, ADR 0031), `cli-skill-plan.md` (the phases of one CLI and one skill for agents, ADR 0033), `adr/` |
| `.claude/rules/` | `layers.md` (always), `domain.md`, `data.md`, `presentation.md`, `testing.md` (by path) |
| `Skills/` | Skills for agents, live after the next install (an install copies them to `~/Library/Application Support/Slate/skills/` and links them). `slate/`: for Claude Code and Copilot, answer from `slate docs` and change folders, notes and files only with `slate` commands (`SkillTextTests` parses every command in it). `slate-task/`: for Claude Code, keep task documentation in Slate through `slate mcp` |
| `.claude/skills/` | `slate-map` (where to look for a topic; load it first), `add-feature`, `add-use-case`, `build-and-run`, `panel-window`, `testing`, `ui-components` (the tokens and blocks of Slate), `update-docs` (the others were copied from DevHub; some examples still name DevHub features) |
| `.claude/hooks/` | session brief on start, changelog check on stop |

## Rules that apply from day one

- Third-party packages: exact versions only (`exact:` in `Package.swift`, both `Package.resolved` files in git, `Scripts/check-deps.sh`). Bundled files (now only `mermaid.min.js`, ADR 0024) are pinned by SHA-256 in `Packages/SlateKit/Vendored.lock`. A new package or bundled library, a version update or a removal needs the owner's permission first. Never run `swift package update` or reset package caches to newer versions without it.
- Responsiveness comes first, in every feature (ADR 0031 point 12). No heavy work on the main thread: no parsing, no file reads, no Markdown reading or writing, no search, no picture decode, no processes. A model is rebuilt only when its inputs change. Where SwiftUI cannot keep up (long lists, the editor), use AppKit or TextKit 2.
  - A view `body` reads, it does not compute: no `filter`, `sorted` or `map` over all notes or all folders in a `body`, or in a computed property that a `body` reads. The store keeps the ready list.
  - One row, one model: a row gets an `Equatable` model and ids, not closures made in the parent `body`. Selecting a note redraws two rows, not the list. Formatters are shared, never made per row.
  - Work grows with what is on screen, not with the notes folder or the note. Lists are lazy.
  - An `async` function is not off the main thread by itself: with `NonisolatedNonsendingByDefault` a use case or a struct port runs on the actor of its caller, and stores are on the main actor. Work on a whole note or on all notes goes into an actor or a `@concurrent` function.
  - About 16 ms of main-thread time for a key press and a scroll step, on a big note and a long list, is the guide, not a gate. A change must not make a screen clearly slower than before.
- The storage format in `docs/STORAGE-FORMAT.md` is a contract shared with other tools (Obsidian, the CLI, scripts). Change it only with a new ADR in `docs/adr/`.
- Every screen follows `docs/UX.md` revision 3 (ADR 0031): tokens and shared blocks from `SlateUI` for every size, colour and repeated piece (`check-layers.sh` fails on a radius, opacity, font size, motion or shadow typed in Presentation, on `.help(`, and on a formatter outside `SlateUI/Formatters/`); native but soft, rounded, two visible concepts (Folders, Notes), keyboard first, no modal dialogs, plain words from its section 7.
- v1 scope is `SPEC.md` section 0.9 (ADR 0007). A parked feature never appears in the UI. The editor is rich text with Markdown files (ADR 0008); no Markdown marks on screen.
- No comments in code (`check-layers.sh` fails on a comment line; `// MARK` is allowed). Names and small functions carry the meaning.
- Swift conventions as DevHub: `package` across modules, `guard` for early exit, `== false` instead of `!`, `[weak self]` closures start with `guard let self else { return }`, one type per file, block indentation for multi-line calls.
- Plain English in documentation, UI text, commit messages and the changelog: short sentences, common words, no idioms.
- Every change to code updates `CHANGELOG.md` under `[Unreleased]` and, when the stage moves, `docs/STATUS.md`. The Stop hook blocks a session that changed `Slate/`, `Packages/`, `Scripts/` or `.claude/` without touching the changelog.

## The app is anonymous

No company, product, host, ticket prefix, branch pattern or person name appears in Swift, resources, defaults, tests, fixtures, docs or commit messages (ADR 0006). Examples use `ABC-123`, `example.atlassian.net`, `gitlab.example.com`. Project facts come only from Settings and `.slate/` files in the user's notes folder. Xcode's generated file headers carry the owner's name: remove them.

## Working rules for the build agent

- One feature ID at a time (`docs/SPEC.md` section 4). Finish it end to end: Domain, Data, Presentation, tests, a manual check, `CHANGELOG.md`. Then squash it into `main` as one commit (see "Git" below).
- Read `docs/PLAYBOOK.md` before touching a topic it covers. Do not rediscover those problems.
- Run `Scripts/build.sh` and `Scripts/test.sh` after every change. Both clean before a commit.
- A step that fails twice in a row: stop, write what failed and what was tried into `docs/STATUS.md` under "Known gaps", and continue with the next item. Do not loop.
- Never widen the task: no refactor of untouched code, no new abstraction without a second user, no new package without an ADR.
- When a doc and the code disagree, fix one of them in the same session and say which.
- The skills under `.claude/skills/` were copied from DevHub. Treat their examples as patterns, take the Slate types from `docs/ARCHITECTURE.md`, and update a skill the first time its topic is touched.

## Git: one feature, one commit on `main`

- `main` gets exactly one commit per feature or fix. Never commit unfinished work on `main`.
- Start every feature or fix on its own branch from the newest `main`: `git switch -c feat/<short-name> main` (or `fix/`, `docs/`, `chore/`). Commit on the branch as often as is useful.
- When it is done (`Scripts/build.sh` and `Scripts/test.sh` clean, `CHANGELOG.md` and `docs/STATUS.md` updated), squash it into `main`:

  ```sh
  git switch main
  git merge --squash feat/<short-name>
  git commit
  git branch -D feat/<short-name>
  git push origin main
  ```

  Use `-D`: after a squash, git does not see the branch as merged.
- The squashed commit has one Conventional Commits message: `type(scope): summary`, then a body that says what changed for the user and why, in plain English.
- A later fix to a feature that is already on `main` is a new branch and a new commit. Never rewrite `main` after a push.
- Several features in one session: one branch each, squashed into `main` one after the other.
- Push `main` right after each squash, without asking, when `Scripts/build.sh` and `Scripts/test.sh` are clean on `main`. Update Now installs the pushed `main` (ADR 0023), so a push is a release: never push a red build, a failing test or unfinished work. If a check fails, do not push; fix it on a new branch first. A failed push (no network, a rejected push) is reported to the owner, never forced.
