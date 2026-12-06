# The new UI: phases for `main`

> Done: all 16 phases are on `main` (2026-12-06; the step log of ADR 0031). This file is now the record of how the new UI was built. `docs/UX.md` revision 3 describes the result; the later work is section 3.2.

This is the work plan for ADR 0031 (`docs/adr/0031-new-ui.md`). Read the ADR first: it has the concept, the prohibitions and the smoothness rule. This file says who does what, in which order, and in which files.

- 16 phases, `P0` to `P15`, in 8 waves. Each phase is one feature for `main`: one branch, one squashed commit.
- A new thread can do a phase with only this file, the ADR and the project documents. It needs nothing from an earlier conversation.
- No phase starts without the owner's command. The orchestrator gives each phase its task.

Contents: 1. Rules for every phase · 2. Waves · 3. Before and after the plan · 4. Phase briefs · Appendix A tokens · B shared blocks · C states, icons, words · D pictures · E audit findings.

---

## 1. Rules for every phase

### 1.1 What the orchestrator gives in the task

- The phase ID and its branch name.
- The start commit: every phase of a wave starts from the same commit of `main`.
- The numbers: the `STATUS.md` decision number, the manual check numbers, and an ADR number when the phase needs one. A phase never picks these numbers itself. (This plan is decision 228. The `FAULT-1`/`FAULT-2` fix took decision 229 and manual check 168, so the phases start from decision 230, manual check 169 and ADR 0032.)
- The work folder: the folder that holds the worktrees of the threads. This plan writes it as `<work>`. It also holds `<work>/.vaults/` (sample notes), `<work>/.pictures/` (pictures) and the lock folders.
- The command for reports.

### 1.2 Read first

`CLAUDE.md`, `.claude/rules/`, the skills `slate-map`, `ui-components`, `testing` and `update-docs`, ADR 0031 (point 12 has the smoothness rule and the numbers), sections 1 and 2 of this file, your phase brief, the appendices it names, the `UX.md` sections it names, and the `PLAYBOOK.md` sections of the topics you touch.

The experiment is a sample to look at, never to copy. Its text is `git show experiment/ui-ux:docs/experiments/ui-ux/plan.md`; its 61 pictures of the old UI are in `docs/experiments/ui-ux/before/audit/` on that branch. Appendix E has every finding in one line, so you do not need the branch to know what an ID means.

### 1.3 Branch and files

- Work on your branch in your worktree. Commit as often as is useful. Do not switch branches, do not merge into `main`, do not push. The orchestrator squashes and pushes.
- Change only the files your brief lists under "Owns", plus new files in the same folders and their tests. New types and files start with the name of your area (`SidebarFoot`, `SearchScopeChips`), so two phases never add the same name.
- "Must not touch" lists the neighbours that are close. If you need a change in a file you do not own, stop and report `question`.
- **One wiring phase per wave.** The shared wiring files are `PresentationAssembly.swift`, `View+Inject.swift`, `RootView.swift`, `AppWindows.swift`, `MainMenuBuilder.swift`, `StoreHarness.swift` (tests) and `Theme.swift` with the `Token*` files. In each wave only the phase marked **wiring** may change them. `Package.swift`, `project.pbxproj` and the scripts belong to no phase unless its brief says so. One exception: any phase may add a scene file of its own in `Scripts/ui-scenes/` (1.6).
- Keep the members that other files call. In a store or a shared view you own, add members; do not rename or remove one that a file outside your list uses.
- `main` is released on every push. Your phase alone must leave a complete app: nothing a user needs goes away until the phase that brings it back in a new place.

### 1.4 Code and tests

- The project rules apply in full: layers, `package` access, one type per file, no comments, `== false`, plain English in UI text.
- Use tokens and shared blocks (appendix A and B) for every size, radius, font, colour, fill and motion. If a token or a block is missing, report it; do not type the number and do not build a local copy. After `P1` the tokens and blocks are frozen: only the wiring phase of a wave may add one, on the orchestrator's word.
- New logic has tests: a mapper, a policy, a store action, a grouping rule, a rule that picks a form. Stores are tested over spies with `StoreHarness`. Views have no tests, so keep logic out of views.
- `Scripts/build.sh` and `Scripts/test.sh` are clean before every report. `EditorStoreTests.typingSavesAfterAShortPause` and `EditorStoreJournalTests.aNewerJournalIsOfferedAndRestored` can time out when many threads build at once; run them again alone before you call it a failure. The three `FSEventsVaultWatcherIntegrationTests` of `STATUS.md` "Known gaps" are known.

### 1.5 Smoothness

ADR 0031 point 12: about 16 ms is a guide, not a gate. There is no bench in this plan. Every phase does this:

1. Read your diff against the responsiveness list of ADR 0031 point 12:
   - no parsing, file read, Markdown, search, picture decode or process on the main thread;
   - `body` reads ready models and does not map, sort or filter all notes or all folders, also not through a computed property of a store;
   - a stored model is rebuilt only when its inputs change;
   - a row gets an `Equatable` model and ids, not closures made in the parent `body`; a selection redraws two rows;
   - lists are lazy; formatters are shared, never made per row; hover redraws one row; a menu builds its items when it opens;
   - an `async` function is not off the main thread by itself: with `NonisolatedNonsendingByDefault` a use case or a struct port runs on the main actor when a store calls it. Work on a whole note or on all notes goes into an actor or a `@concurrent` function.
2. Where you add a stored model, add a test that it is not rebuilt when nothing it depends on changed. Test structure, not time.
3. If you touch the editor or the index, the performance tests that exist are not slower than on your start commit (`Scripts/test.sh --filter RichTextPerformanceTests`; `IndexPerformanceTests` with `SLATE_PERF_VAULT`). The search limit of 50 ms in `IndexPerformanceTests` already fails on `main` (57 to 100 ms with the trigram index); that is an open question for the owner (3.2), not your fault.
4. Your brief has a "Smoothness" part. It names what to watch and which known hot spots you may fix because you already change that code. Do not go after other hot spots, and do not start a tuning package of 3.2: deep tuning is later work.
5. Say in your report what you checked and what you fixed.

The numbers that exist for `main` are in ADR 0031 point 12. The research behind them is `git show experiment/ui-ux:docs/experiments/ui-ux/perf.md`; its section 4.4 is the source of the "Smoothness" parts of the briefs.

Pass rule: nothing in your screens is clearly slower than on your start commit.

### 1.6 Pictures

- The picture script (`Scripts/ui-shots.sh`, made by `P0`) starts its own copy of Slate over a fresh sample notes folder. It never touches the installed Slate, the owner's notes or a Debug run. Appendix D lists the scenes.
- **Before**: one full run on the start commit of each wave, kept in `<work>/.pictures/wave-<n>/before/`. The orchestrator runs it, or asks one thread to. It is the "before" of every phase of that wave.
- **After**: each phase runs the scenes its brief names into `<work>/.pictures/<phase>/after/`, at the end of its work.
- A run needs the screen: it takes the keyboard focus and moves the pointer. Send `question: ready for pictures` and wait for `go`. One run at a time.
- Pictures stay outside git: a full set is about 30 MB, and the build clone of the installed app fetches `main`. The report names the folder.
- Look at your pictures before you report: light and dark, nothing cut, nothing that jumps between two pictures of the same scene.
- Each scene is its own file in `Scripts/ui-scenes/`. A phase that needs a picture the scenes do not take adds a scene file with a new name; it does not change a scene of another phase.
- What the script cannot show (hover inside the text, drag and drop, the menu of the menu bar icon, some banners) goes into the manual check of the phase.

### 1.7 Documents

Every phase updates, in its last commit:

- `CHANGELOG.md`: lines under `[Unreleased]`, what changed for the user.
- `docs/STATUS.md`: one decision (the number from the task), one manual check block for the owner on the Release build (numbers from the task), the Screens table when a screen changed, "Known gaps" for anything left open.
- `docs/UX.md`: the sections your brief names. `UX.md` must say what the code does when your phase ends.
- `docs/ARCHITECTURE.md`: the folder map and the tables when a type, a store or a file moved.
- The skills and rules your brief names.

Two phases of one wave add lines at the same places of `CHANGELOG.md` and `STATUS.md`. The orchestrator squashes one phase at a time. Before your turn it may send `update`: merge the newest `main` into your branch, keep both sides in these documents, run the build and the tests again, report.

### 1.8 Report and end of a phase

A phase is done when: the build and the tests are clean; the pictures are taken and looked at; the smoothness check is written; the documents are updated; everything is committed on the branch.

Send one message and wait: `done: <phase>, <branch>, <last commit>; closed <IDs>; tests <new suites>; pictures <folder>; smoothness <one line>; open <points>`. Use `blocked:` or `question:` when you cannot go on. A step that fails twice: stop, write what failed and what you tried, report.

The orchestrator then squashes the branch into `main` with one Conventional Commits message, adds one line to the step log of ADR 0031 in the same commit, runs the build and the tests on `main`, and pushes.

---

## 2. Waves

```
wave 0   P0 tools*
wave 1   P1 foundation*
wave 2   P2 shell*     │ P3 popovers │ P4 richtext
wave 3   P9 place*     │ P5 sidebar  │ P6 list │ P7 search │ P8 editor
wave 4   P10 keys*     │ P11 calm
wave 5   P12 windows*  │ P13 previews
wave 6   P14 menus*
wave 7   P15 cleanup*
                                                   * the wiring phase of the wave
```

**Threads at once (owner's rule).** At most two phase threads run at the same time; a third only when it clearly helps and the work is short and independent. A wave with more phases runs in turns, one feature after another, so the usage limit is spent on finished features. The waves still say which phases may share a start commit and which files are free.

**Answers of the owner on this plan (2026-12-06).** Foundation as two phases (`P0`, `P1`): yes. Pictures outside git, in `<work>/.pictures`: yes. Two wiring phases may share a wave when their wiring files differ: yes; the orchestrator may pull a phase forward when no file is shared. The Debug build gets its own support folder, the `slate-debug` scheme, no Services entry, no default global shortcuts and no update check: yes. `P11` calm has no Settings switch during the trial: yes. The page title is 28 pt: yes. The decisions that ADR 0031 amends: yes.

| Wave | Phase | Branch | One line | Size |
|---|---|---|---|---|
| 0 | `P0` tools | `chore/ui-tools` | The Debug build of its own; the sample notes folder; the picture script | 3.5 h |
| 1 | `P1` foundation | `feat/ui-foundation` | Tokens and shared blocks in `SlateUI` | 3.5 h |
| 2 | `P2` shell | `feat/ui-shell` | Three planes, the 44 pt toolbar line, columns, narrow windows, the toast | 4 h |
| 2 | `P3` popovers | `feat/ui-popovers` | One frame for every popover | 2 h |
| 2 | `P4` richtext | `feat/ui-richtext` | The look of the blocks inside the text | 3.5 h |
| 3 | `P5` sidebar | `feat/ui-sidebar` | Groups, the foot, the dot for the open note | 3 h |
| 3 | `P6` list | `feat/ui-list` | Groups, quiet cards, dates, the direct folder count | 4.5 h |
| 3 | `P7` search | `feat/ui-search` | The list toolbar; search with its scope, its place and its keys | 4.5 h |
| 3 | `P8` editor | `feat/ui-editor` | The page: toolbar buttons, title, meta line, format bar, banner, files | 4.5 h |
| 3 | `P9` place | `feat/ui-place` | Each note keeps its scroll position and caret | 2.5 h |
| 4 | `P10` keys | `feat/ui-keys` | Tab between columns, arrows, a visible focus | 3.5 h |
| 4 | `P11` calm | `feat/ui-calm` | The header folds on scroll; the bars fade while typing (a trial) | 3.5 h |
| 5 | `P12` windows | `feat/ui-windows` | Quick note, first launch, Settings with two tabs | 3 h |
| 5 | `P13` previews | `feat/ui-previews` | No Markdown marks in previews and search excerpts | 2.5 h |
| 6 | `P14` menus | `feat/ui-menus` | Menus and words everywhere | 3 h |
| 7 | `P15` cleanup | `chore/ui-cleanup` | Old blocks and old `Theme` names go; checks in the layer script; the last read of the documents | 2 h |

Sizes are AI-session time for one thread, with tests and documents. A picture run adds about 10 minutes. All phases together are about 53 hours of work and about 28 hours on the clock, because the phases of waves 2 to 5 run side by side.

Why this order:

- `P0` and `P1` together are the foundation. They are two phases, because the tools and the tokens are two features with no shared file, and the first "before" pictures must exist before a token changes anything.
- `P0` first: every later phase needs pictures, and no run may touch the owner's Slate.
- `P1` before any screen: screens are built from tokens and blocks.
- `P2` before the columns: it builds the frame of the three toolbars. `P5` to `P8` then fill their own column. `P3` and `P4` need only `P1`, so they run next to `P2`.
- `P9` runs in wave 3 because it touches no view of `P8`, and `P11` needs both.
- `P10` needs the rows of `P5` and `P6`.
- `P14` changes words in many view files, so it runs when the screens are done. `P15` removes what is no longer used, so it is last.
- The orchestrator may run `P0` and `P1` at the same time (they share no file); `P1` then takes its pictures when `P0` is on `main`. The same holds for `P13`, which shares no file with any phase and may start earlier if a thread is free.

---

## 3. Before and after the plan

### 3.1 Prerequisite: `FAULT-1` and `FAULT-2` (not part of this plan)

The picture run of the experiment found two faults in function on `main`:

- `FAULT-1`: the commands that Slate adds to the main menu do nothing when they are chosen from the menu. `#selector(MenuTarget.perform(_:))` becomes `performSelector:`, a method of `NSObject`. Keys that exist only in the menu (Back, Forward, Show in Folder) are probably dead too. Files: `Shell/MenuTarget.swift`, `Shell/MainMenuBuilder.swift`.
- `FAULT-2`: right after launch the menu bar can be the default one of SwiftUI, without File, Edit, Format, Note and Go, until Slate is activated again. File: `Shell/AppWindows.swift`.

**Done:** fixed on `main` in `bef77f0` (decision 229, manual check 168). `MenuTarget.perform(_:)` is now `runCommand(_:)`, and `MainMenuKeeper` puts Slate's menu back when SwiftUI replaces it after launch.

The owner decided: a separate `fix/` branch on `main`, started on the owner's command, by the orchestrator. It must be on `main` before `P14`. It is best before `P0`, because then the `menus` scene of the picture script needs no second try. It touches wiring files, so it runs between two waves, never during one.

### 3.2 Later work: bench switch and deep tuning (not part of this plan)

The owner decided: after the new UI is in, as its own work. The input is the smoothness research of the experiment: `git show experiment/ui-ux:docs/experiments/ui-ux/perf.md` (final, merged at `6da144f`). No baseline run in the running app exists: the owner skipped it. The numbers that exist are in ADR 0031 point 12.

**The bench switch** (research section 5). A switch for Debug builds: started with `SLATE_BENCH_OUT=<file>`, the app drives itself over a sample folder (10,000 notes, 200 sub-folders, a 5,000-line note, a note with pictures and tables), measures the busy time of the main run loop per action, writes a JSON report and quits. About 27 actions: select, scroll, sort and switch in the list; open and scroll the sidebar; a search key; open a small, a long and a rich note; type, pause, scroll, select, resize and Full Width in the long note; the column animations. It comes with `Scripts/bench-vault.sh`, `bench-run.sh` and `bench-compare.sh`. A report is information, not a gate. The first step of the tuning work is this switch and one baseline run in Debug and one in Release, on an unlocked screen.

**Tests that need no app run** (research section 5.7) can start with the first package: store tests over 10,000 sample summaries with a time limit, and more cases in `RichTextPerformanceTests`.

**The tuning packages** (research section 4.3). The research calls them P1 to P10. This plan calls them `T1` to `T10`, so they are not mixed up with the phases.

| Package | Change | Expected gain | Cost | Risk | Already done by a phase |
|---|---|---|---|---|---|
| `T1` The list is kept, not computed | The visible list is a stored array; `VaultPath` and `FolderPath` keep their parts as stored values; rows are `Equatable` with ids; one shared date formatter; move targets when the menu opens | A selection change: from 2 × (5 to 70 ms) to under 1 ms | 1.5 to 2 h | Low | `P6` does the store and the rows. The stored values of `VaultPath` (Domain) stay for later |
| `T2` The sidebar is a model | One pass makes the counts of all folders, off the main thread; the rows are a stored array; a lazy stack | A sidebar redraw: from 417 ms to under 2 ms | 1 to 1.5 h | Low | `P6` makes the count table; `P5` makes the rows lazy and cheap. Making the table off the main thread stays for later |
| `T3` One saved note updates one row | `noteSaved(id)` reads one summary and replaces it; a full reload only for `indexUpdated` and `vaultRescanned`, at most once per 300 ms | After a save: no reload of all summaries, no redraw of the sidebar | 1.5 to 2 h | Medium | No |
| `T4` Search off the main thread | The title matches run in the index query or in a `@concurrent` function; notes and files are searched at the same time | A search key: from 9 ms to under 1 ms on the main thread | 1 h | Low | `P7` stops the search from running again after a save |
| `T5` A long note opens in steps | The Markdown is read off the main thread; the first screens are styled at once, the rest in small pieces; pictures load off the main thread at the shown size | Open of the long note: from 280 to 350 ms to under 30 ms until the first screen | 3 to 5 h | Medium to high | No. It must keep the place of a note (`P9`) |
| `T6` The Markdown write leaves the key press | Write from a copy in a `@concurrent` function; better: write again only the blocks that changed | After typing in a long note: from 127 ms to under 2 ms | 2 to 4 h | Medium | No |
| `T7` Use cases leave the main thread | `SaveNoteUseCase`, `RenameNoteUseCase`, the journal store and the other use cases that parse or encode a whole note become `@concurrent` or actors | A save of the long note: no parse and no encode on the main thread | 1 to 1.5 h | Low to medium | No |
| `T8` Width changes are cheap | The editor keeps the ranges of its attachments and diagrams; a width change touches only those | A resize step: from the whole note to what is on screen | 1 to 1.5 h | Low to medium | `P2` and `P8` change the width once per animation, which hides most of it |
| `T9` Selection, find and folds grow with the screen | The style state reads at most the first runs; the find copy is made when asked; a fold marks only its range | Select all: from the whole note to under 1 ms | 1.5 to 2.5 h | Low to medium | No |
| `T10` The list in AppKit | `NSTableView` for the notes list, with the same row look | Decide after `T1` to `T3` and one bench run | 4 to 6 h | High | No. The phases keep SwiftUI with a lazy stack (`LIST-16`) |

Order: `T1`, `T2`, `T3`; then `T7` and `T6`; then `T4`, `T8`, `T9`; then `T5`. `T10` only if the bench says so. The first five (`T1`, `T2`, `T3`, `T6`, `T7`) are about 6 to 9 hours and remove every "No" of ADR 0031 point 12 except the open time of a long note.

**Rules that come with the tuning work** (research section 6): in `.claude/rules/domain.md`, a value type that is read in a loop over all notes does not allocate in its accessors (`T1`), and which use cases must be `@concurrent` (`T7`); in `.claude/rules/presentation.md`, a store answers an event with the smallest update (`T3`); in `PLAYBOOK.md` section 14, how to run the bench and read its report. The other rules of that section go in earlier: `P0` and `P1` name them in their "Documents" part, and `P15` adds its two checks to the layer script.

**Open questions for the owner, before the tuning work starts** (research section 7):

1. Which Mac is the target? The numbers are from a fast one; an older Mac is 2 to 3 times slower.
2. How large is the real notes folder, and how long is the longest real note? With 500 notes the list packages matter less.
3. Debug or Release for the 16 ms guide? Proposal of the research: the bench code is also in a Release build with a compile flag, and the guide is read on the Release numbers.
4. When does the tuning work start, and may its bench runs happen at fixed moments?
5. The note list in SwiftUI or in AppKit? Proposal: decide after `T1` to `T3` and one bench run.
6. Is a short "loading" state fine when a very long note opens (`T5`)?
7. Should the update check be off unless the app is the installed one? `P0` of this plan does that for every build that is not the installed app; say no before `P0` if it should stay.
8. `IndexPerformanceTests` fails its own search limit (50 ms; 57 to 100 ms with the trigram index of ADR 0028). Raise the limit, or make the search faster?

When that work starts, it gets its own plan, a baseline run on the `main` of that day, and its own decision in `STATUS.md`.

### 3.3 Findings that no phase closes

| Finding | Why |
|---|---|
| `FEED-2` a second toast drops the first Undo; the "Details" button of `FEED-3` | New behaviour in `Toaster` that the owner did not decide. `P2` makes `UX.md` say what the code does |
| `BLOCK-5` purple means "important" and "agent" | Low gain |
| `BLOCK-6` Find in Note is the system find bar | Low gain, high risk |
| `EDIT-15` the menus of the format bar are see-through | The look of the system |
| `MENU-6` the last notes in the menu of the menu bar icon; a quick switcher; a headings rail | Parked (owner's answer 9) |
| `LIST-16` a lazy stack of SwiftUI cards for thousands of notes | Later tuning: `T10`, if the bench says so (3.2) |
| `EDIT-12` a note is parsed and styled on the main thread when it opens; the whole note is written to Markdown after typing | Later tuning: `T5`, `T6`, `T7` (3.2) |
| One saved note reloads all summaries and redraws the list and the sidebar | Later tuning: `T3` (3.2) |

---

## 4. Phase briefs

Paths are short. `Shell/…`, `Shared/…` and `Features/…` are under `Packages/SlateKit/Sources/SlatePresentation/`. `SlateUI/…`, `SlateEditor/…`, `SlateData/…` and `SlateDomain/…` are under `Packages/SlateKit/Sources/`. Tests mirror the sources under `Packages/SlateKit/Tests/<Module>Tests/`.

### P0 tools (wave 0, wiring)

**Goal.** A Debug build that cannot touch the owner's Slate, and a script that takes the same pictures of any build.

**Closes.** The owner's decision on the Debug bundle id (ADR 0031 point 13). No audit ID.

**Owns.** `Slate.xcodeproj/project.pbxproj` (build settings only), `Config/` (the Info.plist of the Debug build), `SlateComposition/AppContainer.swift`, `SlateData/Files/VaultSupportFolder.swift`, `Shared/PresentationAssembly.swift` (only `start`), `Shared/KeyboardShortcuts+Slate.swift`, `Shell/AppWindows.swift` (only `registerHotkeys`), one new policy in `SlateDomain/Policies/`, `Scripts/run.sh`, `Scripts/quit.sh`, new `Scripts/ui-vault.sh`, `Scripts/ui-shots.sh`, `Scripts/ui-drive.swift`, `Scripts/ui-scenes/`, `README.md`.

**Must not touch.** Every view. `Scripts/install.sh` and `Scripts/update.sh` keep working on the Release build as today.

**What to do.**

1. The Debug configuration of the app target gets `PRODUCT_BUNDLE_IDENTIFIER = local.slate.app.debug` and the display name "Slate Debug". Release keeps `local.slate.app`.
2. One rule, as a Domain policy with a test: a build is "the installed app" only when its bundle id is `local.slate.app`. Composition asks it once. For every other build:
   - no update check and no update row (`UpdateStore` is not started): today any build reads `~/Library/Application Support/Slate/update/` and runs `git fetch` in the build clone of the installed app;
   - its own support folder, `~/Library/Application Support/Slate Debug/<vault-id>/`, so two builds never share an index, a journal or a history;
   - no global shortcut by default: the three recorders in Settings start empty, so the installed Slate keeps `⌥⌘N` and `⌃⌥Space`;
   - its own URL scheme (`slate-debug`) and no Services entry, so a `slate://` link from an agent always opens the installed Slate;
   - the first launch window proposes a folder of its own, not the owner's folder.
3. `SlateCLI` keeps `local.slate.app`: the `slate` command and `slate mcp` follow the installed app. The Keychain service name stays.
4. `Scripts/run.sh` and `Scripts/quit.sh` act on the Debug build only (by bundle id and by the path of the build). Today `quit.sh` quits every process named Slate, also the installed one.
5. A known trap: a copy of Slate with a new bundle id, started with `open`, cannot read a notes folder under `~/Documents`; it shows no notes and says nothing. Started as a binary from the terminal it can. So check both ways for the Debug build and choose: the default folder of the Debug build is outside `~/Documents`, `~/Desktop` and `~/Downloads` (for example `~/Slate Debug`), or `run.sh` starts the binary directly, or both. Write the result into `PLAYBOOK.md`.
6. `Scripts/ui-vault.sh <folder>` writes the sample notes folder: about 60 notes with fixed ids; dates set back from the moment of the run, so the list shows Today, Yesterday, This week and Earlier; sub-folders two levels deep; a project with task folders in every status; a long note; a note with a wide table; a Mermaid diagram; pictures and attached files; every callout kind; a note with a file header Slate cannot read; a note with a long title; an empty folder; files in a folder (text, PDF, image); notes in the Trash. It refuses a folder that exists and a folder that looks like a real notes folder.
7. `Scripts/ui-shots.sh <out folder> [scene…]` takes the pictures of appendix D. Write it again for `main`; read the experiment's scripts first (`git show experiment/ui-ux:Scripts/experiment/ui-shots.sh`, `ui-drive.swift`, `ui-vault.sh`) and keep what they learned:
   - it builds its own copy: Debug, its own derived data folder, `PRODUCT_BUNDLE_IDENTIFIER=local.slate.app.shots`; it refuses to drive a build with the bundle id of the installed app or of the Debug build;
   - it starts the binary directly, not with `open` (see step 5), with `CFFIXED_USER_HOME=<work>/.vaults/shots/home`, and passes the notes folder as the launch argument `-vault.path`; it refuses a notes folder inside the real `~/Documents/Slate`;
   - it refuses to run on a locked screen (`lsappinfo front` says `loginwindow`): a locked screen draws nothing. It keeps the display awake while it runs;
   - every scene starts from a fresh sample folder and from clean settings (it clears its own settings domain before a scene);
   - the state of a scene goes in as launch arguments (`-navigator.source`, `-navigator.selectedNote`, `-window.sidebar`, `-window.list`, `-window.open`, `-appearance`, `-sidebar.expanded`, the window frames, `-ApplePersistenceIgnoreState YES`), so nothing is clicked to set a scene up; the three global shortcuts are turned off by launch arguments too;
   - buttons and menus are pressed through the Accessibility API (`ui-drive`); a real click or a pointer move is sent only when the copy is the front app;
   - a window is captured by its window number; a picture with a menu or a popover holds only the windows of Slate on a grey ground;
   - the path of the notes folder in the Settings and first launch pictures is covered with a grey bar; when the bar cannot be drawn, the picture is removed and the script says so;
   - it quits only its own process, by pid, also when a scene fails;
   - each scene is its own file in `Scripts/ui-scenes/`, with shared helpers in the main script, so a later phase adds a scene without changing a shared file;
   - it takes the lock `<work>/.screen.lock` (a folder) and refuses to run while that lock or `<work>/.bench.lock` exists;
   - it prints `ok` or `FAIL` per picture and exits with 1 when one failed.
8. Run all scenes once on your start commit into `<work>/.pictures/wave-1/before/`. This is the proof that the script works and the "before" of `P1`.

**Tests.** The Domain policy (which bundle id is the installed app). `VaultSupportFolder` (the folder name per build). `PresentationAssembly.start` does not start the update check when told so (a store test over the updater spy). The scripts have no unit tests: the full run with 61 `ok` lines is their test.

**Smoothness.** Nothing to watch.

**Pictures.** The full set, see step 8.

**Documents.** `CLAUDE.md` (Project: the two bundle ids; Build & Run: the new scripts; "manual checks stay on the Release build"), `README.md`, `PLAYBOOK.md` section 13 (replace the trap about `-vault.path` and the shared settings), a new section "UI pictures" (how to run, the known limits), and three traps in section 14: a run on a locked screen gives wrong pictures and wrong numbers; a copy with a new bundle id started with `open` cannot read `~/Documents`; a copy of Slate shares `~/Library/Application Support/Slate/update` with the installed app unless it runs with `CFFIXED_USER_HOME`, `ARCHITECTURE.md` sections 8 and 13, the `build-and-run` skill, `STATUS.md`, `CHANGELOG.md` (Infrastructure).

**Done when.** `Scripts/run.sh` opens "Slate Debug", which asks for a notes folder; the installed Slate keeps its folder, its shortcuts, its links and its update row while the Debug build runs; the full picture run prints 61 `ok` lines.

### P1 foundation (wave 1, wiring)

**Goal.** The tokens of appendix A and the shared blocks of appendix B exist in `SlateUI`. Nothing on screen moves yet, except that a selection shows at once.

**Closes.** `CONS-2` to `CONS-6` (the rules), `CONS-8`, `MOVE-1`, `MOVE-4`, `FEED-7`, `DOC-4`, `DOC-7`, `DOC-9`. It starts `CONS-1`, `CONS-7`, `FEED-5`, `FEED-6`: the blocks exist, the screens follow in later phases.

**Owns.** Everything in `SlateUI/` and `Tests/SlateUITests/`. `.claude/skills/ui-components/SKILL.md`, the component list in `.claude/rules/presentation.md`.

**Must not touch.** Every file in `SlatePresentation` and `SlateEditor`.

**What to do.**

1. Tokens (appendix A): `TokenSpacing`, `TokenLayout`, `TokenRadius`, `TokenFont`, `TokenColor`, `TokenShadow`, `TokenMotion`, one file each. The old `Theme` names stay and point to the tokens with the same values as today, so files that no phase has touched still build and look the same. `Theme.base` keeps its value: the three planes are tokens now and come on screen in `P2`.
2. `SoftPill`: no animation on selection; hover in at once, out in 120 ms (`MOVE-1`). This is the one visible change of the phase.
3. Blocks (appendix B), one type per file, each with a light and a dark `#Preview` that shows rest, hover, pressed, selected, disabled and focus where the block has them (appendix C). A block takes plain values. It has no store and reads no environment value besides the hint centre.
4. `HintBubble`: radius from the tokens. `HintModifier`: read the frame of the view when the hover starts, not all the time (`FEED-7`).
5. Remove the blocks that no view uses (`CONS-8`): `RowContainer`, `ListState`, `ListMessage`, `PanelCard`, `ToolbarBar`, `SectionHeader`, `ActionBar` with its four helper files, `RemovableChip`, `StatusDot`, `FieldLabel`, `IconTile`, `HoverActions`, `LinkButtonStyle`, `FlowLayout`. Check each with a search before you remove it. The blocks that views still use (`IconButton`, `RoundButton`, `OverflowMenu`, `Tag`, `EmptyStateView`, `InlineConfirmation`, `ListSectionHeader`, `SearchField`, `ToastView`) stay until their screens move; `P15` removes what is left.
6. `TokenMotion` gives the motion for Reduce Motion: `reveal` and `layout` become a 120 ms fade. The choice is a pure function with a test.
7. Rewrite the `ui-components` skill for Slate: the tokens, the blocks with their signatures, the states, the icon table, the words rule. Remove the DevHub examples.

**Tests.** `ThemeTests` (each old name equals its token). Token tests (the radius steps, the motion for Reduce Motion). Logic inside blocks lives in small types with tests: the five-second cancel of `BlockConfirm`, the middle fold of a path if a block does it. No test for a view.

**Smoothness.** `BlockRow` keeps hover as its own state, so a hover redraws one row. `BlockIconMenu` builds its items when the menu opens. No shadow in a block besides `TokenShadow.floating` on `BlockPopover`. All fills are plain colours.

**Pictures.** After: `window`, `lists`, `dark`. They must equal the "before" pictures; a difference is a fault.

**Documents.** `UX.md`: a line at the top (revision 3 in progress, ADR 0031, sections change phase by phase); section 1 point 1 (the system accent, `DOC-4`); section 3 becomes the token tables; section 9 point 8 (tokens, not `Theme`). `ARCHITECTURE.md` 7.5 (`DOC-7`) and the `SlateUI` line of the folder map. `CLAUDE.md`: "revision 2" becomes "revision 3 (ADR 0031)" where it names `UX.md`, and the responsiveness rule gets the five lines of ADR 0031 point 12 that it does not have yet (`body` reads and does not compute; one row, one model; work grows with what is on screen; `async` is not off the main thread by itself; about 16 ms is the guide). `.claude/rules/presentation.md`: a list that a view shows is a stored property of the store; a row takes a model and ids, never a closure that captures a value built in the parent `body`; formatters are shared; a list with more than about 50 rows is lazy or AppKit. `PLAYBOOK.md` section 14, three traps: `async` does not mean off the main thread; an `@Observable` computed property runs again for every `body` that reads it; a formatter per row. `STATUS.md`, `CHANGELOG.md`.

**Done when.** The build is clean; every block has its previews; the pictures did not move; the skill teaches only blocks that exist.

### P2 shell (wave 2, wiring)

**Goal.** The frame of the window: three planes, one 44 pt toolbar line that is the title bar, columns that move without wrapping the text, a window that copes with a narrow size, and the new toast.

**Closes.** `WIN-1` (the frame), `WIN-2` (planes), `WIN-3`, `WIN-4`, `WIN-5`, `WIN-6`, `WIN-7`, `WIN-9`, `MENU-5`, `FEED-1`, `FEED-3` (the look of the roles), `FEED-4`, `MOVE-3` (columns), `DOC-2`.

**Owns.** `Shell/{RootView,PanelToggles,ColumnResizer,WindowFrame,HeaderDragArea,WindowDragArea,MainWindow}.swift`, new files in `Shell/` for the page toolbar and the window controls, `Shell/AppWindows.swift` (only `makeWindow` and `hostingController`), `Shared/{WindowLayout,Toaster,ToastAction}.swift`, `Features/Location/**`, `SlateUI/ToastView.swift`, the wiring files. Frame only, one edit each: the top bar of `Shell/SidebarView.swift`, the header of `Features/NoteList/Views/NoteListColumn.swift`, the top row of `Features/Editor/Views/EditorView.swift` and of `Features/Files/Views/FileViewerView.swift`.

**Must not touch.** The rest of those four files; the stores of the columns; `MainMenuBuilder.swift`; the menus and the capture functions in `AppWindows.swift`.

**What to do.**

1. Planes: the sidebar on `planeSidebar`, the list on `planeList`, the page on `page`. Flat from top to bottom: no clip shape over the note column, no 4 pt gaps (`WIN-7`).
2. The toolbar line (`WIN-1`, `WIN-9`): each column starts with a 44 pt `BlockToolbar`; the window buttons sit inside the line; the window drag area is behind it. Move the controls that each column has today into its toolbar as they are. `P5`, `P7` and `P8` restyle them.
3. Window controls (`WIN-4`): the folders button (`sidebar.left`) and the list button (`rectangle.split.3x1`) sit at two fixed places after the window buttons, in every state of the columns. The toolbar of the first visible column starts after them (`TokenLayout.windowControls`).
4. The page toolbar is one view with two parts: the left part is Back, Forward and the path of the open note or file; the right part is a slot. `EditorView` and `FileViewerView` use it. The slot stays empty in this phase; the note buttons stay in the title row until `P8` moves them. The path gets the width that the right part leaves, and its middle folds into "…".
5. Columns show and hide by offset and opacity with `TokenMotion.layout`. The width of the note text is set once, at the end (`WIN-5`, `MOVE-3`). The list stays in the view tree when hidden, because the search field and its shortcuts live in it.
6. The edge between two columns shows a thin line on hover and resizes on drag. Set the cursor without `NSCursor.push` and `pop`. Write the width to the settings when the drag ends, not on every step (`WIN-6`).
7. Narrow windows (`WIN-3`): the minimum stays 820 pt. Under 900 pt the sidebar hides by itself; it comes back when the window is 900 pt or wider. A sidebar that the user hid stays hidden. Keep the two facts apart in `WindowLayout` (the user's choice is the one that is saved).
8. Esc in the window (`MENU-5`): clear the search when one is active; do nothing else. The jump to the parent folder goes.
9. Toast (`FEED-1`, `FEED-3`, `FEED-4`): bottom centre of the page column; two lines allowed; a role icon and tint (success, information, error); a thin line that runs out in five seconds when there is Undo. `Toaster` gets a role per toast as an added parameter with a default, so the stores of other phases build unchanged.

**Tests.** `WindowLayoutTests` (the narrow rule in both directions; the user's choice wins; the width is saved once per drag). `ToasterTests` (roles, the Undo time). `NoteLocationMapperTests` (the fold for a given width, if the rule changes). A test for the Esc rule if it lives in a testable place.

**Smoothness.** Watch: a column animation must not lay out the note text per frame; a drag step must not write settings; the toolbar must not read the note text or the whole `EditorStore`. Today `RootView` reads seven stores, so every selection change and every toast runs its whole `body` with its 20 hidden shortcut buttons: split it into small views that each read one store. Hot spots you may fix: `WIN-5`, `WIN-6`, `WIN-7`.

**Pictures.** After: `window`, `columns`, `dark`, `actions`, `lists`.

**Documents.** `UX.md` section 2 (the first paragraph and the layout picture; the widths; the window controls; Back, Forward and the path), section 3 (surfaces, motion), section 4 (Toast), section 5 (the error toast says what the code does, `DOC-2`), section 6 (Esc). `ARCHITECTURE.md` 7.4 and the `Shell/` line of the folder map. The `panel-window` skill. `STATUS.md`, `CHANGELOG.md`.

**Done when.** One line of controls at one height runs across the window in every column state; at 820 pt nothing is cut; hiding a column does not make a long note stutter; every control that existed before is still there.

### P3 popovers (wave 2)

**Goal.** Every popover uses one frame and the shared rows.

**Closes.** `FEED-5` and `FEED-6` for popovers; `CONS-1` for popovers; `CONS-7` (one icon per meaning) in these views.

**Owns.** `Features/History/Views/**`, `Features/History/Models/{VersionRowModel,VersionRowMapper}.swift`, `Features/Backlinks/Views/{BacklinksView,BacklinkRow}.swift`, `Features/Backlinks/Models/**`, `Features/Activity/**`, `Features/Update/Views/UpdateDetails.swift`, `Features/Update/Models/**`.

**Must not touch.** The stores; `BacklinksButton.swift`, `UpdateButton.swift`; the buttons that open the popovers.

**What to do.** `BlockPopover` for versions of a note, changes of a folder, versions of a file, links here, Activity and update details (widths 320, 400, 640; one padding; one title style). Rows as `BlockRow`. "Clear History…" asks with `BlockBanner` and its buttons. Empty lists use the compact `BlockEmpty`. The name field of Save Version uses `BlockField`. The diff keeps its colours, from tokens. Icons follow appendix C. Words follow appendix C.

**Tests.** `VersionRowMapperTests`, `BacklinkRowMapperTests`, `UpdateBadgeMapperTests` for every changed value.

**Smoothness.** Watch: a long version list is lazy; a row model is built once per load, not in `body`.

**Pictures.** After: `popovers`.

**Documents.** `UX.md` section 5 (Versions). `STATUS.md`, `CHANGELOG.md`.

**Done when.** The six popovers share padding, title style, rows and empty state in light and dark.

### P4 richtext (wave 2)

**Goal.** The inside of the page uses the same numbers as the rest of the app, and the blocks in the text are calmer.

**Closes.** `BLOCK-1`, `BLOCK-2`, `BLOCK-3`, `BLOCK-4`, `BLOCK-7`, `BLOCK-8`, `EDIT-16`.

**Owns.** In `SlateEditor/`: new `EditorMetrics.swift`; `EditorColors.swift`; `Core/{BlockIconButton,CodeCopyButton,ImageSaveButton,ImageResizeHandle,LinkBar,LinkPreviewView,NoteSuggestionList,LinkPopover}.swift`; `Styling/{FileAttachment,ImageAttachment,DividerAttachment,ParagraphDecoration}.swift`; `Styling/RichLayoutFragment.swift` (only how a callout band is drawn); `Tables/{TableStyle,TableBlockView+Grips,TableBlockView+Scroll}.swift`; `Diagrams/DiagramLayout.swift`.

**Must not touch.** The Markdown reader and writer, `RichTextController*.swift`, `RichTextEditorView.swift`, `TableBlockView.swift`, `RichTextStyler.swift`. No layout rule, no key and no Markdown changes. The sizes of the text styles stay.

**What to do.**

1. `EditorMetrics`: the radii, the fonts of the editor's own controls and the floating shadow, with the values of appendix A. Every AppKit control of the editor reads it. No number of the look stays typed in the owned files.
2. Rename the editor's internal `BlockIconButton` to `TextBlockButton`, so "Block…" means only the shared blocks of `SlateUI`.
3. One floating recipe for the link card, the link bar and the `[[` list (`BLOCK-7`).
4. Tables (`BLOCK-2`): one handle group at a time, shown 120 ms after the pointer rests; a fade on the edge where a wide table is cut.
5. Diagrams (`BLOCK-3`): while a diagram is drawn, a quiet placeholder with the last known height, so the text below does not jump.
6. A file card for a missing file uses the warning tint and icon (`BLOCK-4`).
7. Callouts (`BLOCK-8`): a 6 pt gap between two callouts that follow each other; corners of 8 pt.
8. The yellow highlight in dark mode: a darker, warmer fill and the normal text colour (`EDIT-16`).

**Tests.** `EditorMetrics` equals the tokens: a test in `SlatePresentationTests`, the one test target that sees both modules (if `Package.swift` must change for it, report). `DiagramLayout` (the placeholder keeps the last height). The callout gap rule and the table handle rule where they are pure functions. `RichTextPerformanceTests` still pass.

**Smoothness.** Watch: drawing code runs per frame while scrolling, so no allocation of fonts or colours per draw; read `EditorMetrics` constants. No new layer with a mask over the text. Do not change how pictures are loaded and decoded: that is tuning package `T5` (3.2).

**Pictures.** After: `editor`, `dark`, `popovers` (the link and `[[` pictures). Hover states in the text are not on pictures: put them in the manual check.

**Documents.** `UX.md` section 4 (Editor text, Image, Table: only the lines that changed). `ARCHITECTURE.md` section 6. `STATUS.md`, `CHANGELOG.md`.

**Done when.** No typed look number in the owned files; five callouts in a row read as five; a diagram that is drawn again does not move the text.

### P5 sidebar (wave 3)

**Goal.** A sidebar with clear groups, a straight edge, a fixed foot, and a mark for the folder of the open note.

**Closes.** `SIDE-1`, `SIDE-2`, `SIDE-4` to `SIDE-11`, `FEED-8`, `SRCH-6` (its part), `DOC-3` (sidebar).

**Owns.** `Shell/SidebarView.swift`, `Features/Vault/Views/**`, `Features/Vault/Models/{FolderRowModel,FolderRowMapper,FolderIcon,FolderTint,FolderTreeMapper}.swift`, `Features/Update/Views/UpdateButton.swift`, `Features/Update/Models/UpdateBadgeMapper.swift`.

**Must not touch.** `RootView.swift`, `NoteListStore.swift`, the toolbar frame that `P2` built. `VaultStore.swift` only for a new member that the tests cover; no change to what its actions do.

**What to do.**

1. Structure (`SIDE-1`): the row All notes; the group **Folders**; the group **Projects**; a fixed foot that does not scroll. One header style, `BlockSectionHeader`.
2. "+" in the Folders header makes a folder; the name field opens right under the header (`SIDE-2`, `FEED-8`). The grey "New folder" button at the bottom goes. Projects keeps its "+" menu (New Project, Import Folder…) as `BlockIconMenu`.
3. One icon column for every row, also All notes, Trash and a new folder field (`SIDE-4`). The arrow of a folder gets a 20 × 24 pt target (`SIDE-5`).
4. Rows are `BlockRow`, 30 pt. A drop target shows `dropFill` and `dropStroke`, not the look of the selection (`SIDE-6`).
5. The delete question is `BlockConfirm` inside the row; the row keeps its height and nothing below moves (`SIDE-7`).
6. The foot (`SIDE-8`, `SIDE-10`, `SIDE-11`): the Trash row; the Settings button; the update row as a quiet row with an accent dot. The row ticks once per second only while an update runs.
7. The dot (`SIDE-9`): the folder that holds the open note or file shows a small dot when it is not the selected folder. When that folder is inside a closed folder, the nearest visible parent shows the dot. Read one narrow value (the folder path of the open note), not the whole `EditorStore`.
8. The folder count reads `NoteListStore.count(in:)` as today. `P6` changes what it counts.
9. Words in `FolderMenu`: Title Case (appendix C).

**Tests.** `FolderRowMapperTests` (the dot, the drop state, the icon column), `FolderTreeMapperTests` (the dot on the nearest visible parent), `UpdateBadgeMapperTests`, `VaultStoreTests` for any new member.

**Smoothness.** Today the sidebar is a plain stack of all rows, and one redraw counts the notes of every folder again (417 ms with 207 folders and 11,003 notes in a Debug build). `P6` makes the count one lookup; you make the rest cheap: a lazy stack for the rows; no pass over all notes per row; the hover state of a drag lives inside the row, so a hover does not redraw the sidebar; the rows are not mapped again on every hover or selection change. A timer runs only while an update runs.

**Pictures.** After: `window`, `lists`, `actions`, `popovers`, `dark`.

**Documents.** `UX.md` section 2 (Sidebar), section 4 (Folder row, New folder, Inline confirmation). `STATUS.md` (also: the dot does not change decision 224, the pill is still the only selection), `CHANGELOG.md`.

**Done when.** A user can tell a section from an item; Trash and Settings never scroll away; the folder of a note opened from a search is marked.

### P6 list (wave 3)

**Goal.** A list that explains itself: groups, quiet cards, readable text, stable dates, and a number in the sidebar that matches the list.

**Closes.** `LIST-3` to `LIST-9`, `LIST-11`, `LIST-12`, `LIST-15`, `LIST-17`, `LIST-19`, `LIST-20`, `SIDE-3`, `SIDE-12`, `WIN-2` (quiet cards), `MOVE-2` (the list), `DOC-3` (list).

**Owns.** `Features/NoteList/NoteListStore.swift`, `Features/NoteList/Views/{NoteListView,NoteCard,SubfolderCard,TrashListView,TrashRow,NoteRowMenu}.swift`, `Features/NoteList/Models/{NoteRowModel,NoteRowMapper,NoteRowActions,MoveTargetModel,TrashRowModel,TrashRowMapper}.swift` and new models for the groups, `Features/Files/Views/{FileRow,FileRowMenu,FileThumbnail,FileNameField}.swift`, `Features/Files/Models/**`, a new date form in `SlateUI/Formatters/`.

**Must not touch.** `NoteListColumn.swift`, `Features/Search/**`, `Shared/NoteLookup.swift`, `SidebarView.swift`. Keep the `init` of `FileThumbnail` (the search results use it) and every `NoteListStore` member that other files call.

**What to do.**

1. The store keeps ready models. The visible list is a stored property, rebuilt in one place when the summaries, the source, the sort or the filter change (`LIST-15`). The groups are a stored model too.
2. The folder count (`SIDE-3`, `SIDE-12`, owner's answer 4): the number next to a folder is the notes directly in it. Build one count table when the summaries change; `count(in:)` reads it.
3. Groups (`LIST-4`, owner's answer 5), each with a `BlockSectionHeader`: Folders, Pinned, then days when the sort is by date (Today, Yesterday, This week, Earlier), then Files. With the sort by title: Folders, Pinned, Notes, Files. The grouping is a pure mapper with a test; it gets "now" and the calendar as inputs.
4. Dates (`LIST-6`, `LIST-20`): the time for today, the weekday for this week, the date for older notes. A pure function picks the form; a shared formatter makes the text.
5. Cards (`LIST-5`, `LIST-19`): `cardFill`; title `rowTitle`, preview `secondary` with no reserved lines when it is empty, date `meta`. Hover makes the fill stronger, never weaker. A card takes an `Equatable` model and ids and calls the store; it does not take closures made in the list `body`. The card itself reads whether it is selected, so a selection redraws two cards.
6. Actions (`LIST-7`): on hover the "…" button takes the place of the date. The menu and its Move to targets are built when the menu opens, not per visible card.
7. The Trash question is `BlockConfirm` in the title line; the card keeps its height (`LIST-8`).
8. Sub-folders and files are compact rows of 36 pt (`BlockRow`). A task folder shows its status as the colour of its icon and a short tag; the count and the chevron go (`LIST-3`). A file row loads its icon or thumbnail once, off the main thread, at the size it is shown (`LIST-17`).
9. Motion (`LIST-9`): pin, sort, move, trash, restore and a new note move the rows on screen with `TokenMotion.reveal`. A selection never animates.
10. An empty folder shows one quiet line (compact `BlockEmpty`); the page keeps the action (`LIST-11`).
11. The Trash list (`LIST-12`): Restore and Delete Now take the place of the detail line on hover; the shared buttons; the footer in `meta`.
12. Words in `NoteRowMenu` and `FileRowMenu`: Title Case (appendix C).

**Tests.** `NoteListStoreTests`: the visible list and the groups are not rebuilt on a selection change; they are rebuilt on a change of source, sort, filter or summaries; the count table gives direct counts and follows a move and a trash. Group mapper tests with a fixed "now": every group, the week edge, the sort by title. `NoteRowMapperTests` (the date form, the empty preview), `TrashRowMapperTests`, `FileRowMapperTests`, a formatter test in `SlateUITests` (which form, never the text).

**Smoothness.** This phase removes the largest known costs of the list, because it already changes that code. Today one read of the visible list filters and sorts all notes (5 ms by date, 70 ms by title, with 11,003 notes in a Debug build) and happens at least twice per click on a note; one redraw of the sidebar counts every folder again (417 ms). After this phase a click on a note sorts nothing and a count is one lookup. Watch: one shared date formatter, never one per row; the list stays lazy; only rows on screen animate. Do not change what happens after a save (one saved note still reloads all summaries): that is tuning package `T3` (3.2). The stored values of `VaultPath` are `T1`.

**Pictures.** After: `lists`, `window`, `actions`, `popovers`, `dark`.

**Documents.** `UX.md` section 2 (List), section 3 (card rows), section 4 (Note card, Empty folder, Inline confirmation), section 5 (Trash). `ARCHITECTURE.md` 7.1 (`NoteListStore`). `.claude/rules/presentation.md`: a list that a view shows is a stored property. `STATUS.md` (the decision also says that decision 100 changed), `CHANGELOG.md`.

**Done when.** The sidebar says 4 and the list shows 4; pinned notes have their group; nothing jumps when a question opens; a row that you pin moves to its new place while you watch.

### P7 search (wave 3)

**Goal.** The list toolbar says where the list is. A search says what it searched, how much it found and where each note lives, and it can be used from the keyboard without losing its results.

**Closes.** `LIST-1`, `LIST-2`, `LIST-13`, `LIST-14`, `SRCH-1` to `SRCH-5`, `SRCH-7` to `SRCH-12`, `SRCH-6` (its part).

**Owns.** `Features/NoteList/Views/NoteListColumn.swift`, `Features/NoteList/Models/{NoteSortMapper,IndexProgress}.swift`, `Features/Search/**` (with `SearchStore.swift`), `SlateUI/SearchField.swift`.

**Must not touch.** `NoteListView.swift`, `NoteListStore.swift`, `Shared/NoteLookup.swift`, `AppWindows.swift`, `RootView.swift`. Keep every `SearchStore` member that those files call (`isActive`, `clear()`, `results`, the query).

**What to do.**

1. The list toolbar, inside the frame of `P2` (`LIST-1`, `LIST-2`): the path above the title, each part a link to that folder (no bare chevron); the title; the count ("4 notes"); Sort as `BlockIconMenu`; Changes as `BlockIconButton` with the icon of appendix C; New Note.
2. The field (`SRCH-2`, `SRCH-8`, `LIST-13`, `LIST-14`): the placeholder names the scope ("Search in Weekly", "Search all notes"; in the Trash "Filter the Trash by title"); a quiet "⌘F" key hint in the empty field; the progress of a large folder as a 2 pt line on the lower edge of the field, with text only while the folder is read.
3. Search as a mode of the list (`SRCH-1`): the toolbar shows "Results", the count and Done. Done ends the search and the list is where it was.
4. Scope (`SRCH-2`, `SRCH-3`, owner's answer 3): two chips under the field, the listed folder and "All notes". The scope is a property of the search. Choosing "All notes" does not change the folder that the sidebar and the list show.
5. Results (`SRCH-4`, `SRCH-5`, `SRCH-12`): one group per folder path with the path as the header and the count; files last, with the same thumbnail as in the list; one row height; the matched words on a tinted background (`matchFill`); a note found by its title marks the word in the title; "First 100 shown" as the last row when the limit is reached.
6. Keys (`SRCH-7`): with the focus in the field, ↑ and ↓ move the selection in the results and Enter opens it. The first Esc moves the focus out of the field and keeps the results. Esc again clears the search (the window does this already).
7. While a search is active, a save of the open note updates that row only. The results do not run again and do not change order under the user (`SRCH-9`).
8. Rows (`SRCH-11`): the store keeps plain row models for a result set. The styled text of a match is made in the lazy row, only for rows on screen, and not again when another row changes. Do not build styled text for all results on a key press.
9. No result (`SRCH-10`): the compact `BlockEmpty`, with "Search All Notes" when the scope is a folder.
10. An opened result keeps the search as it is. The path in the page toolbar and the dot in the sidebar (`P5`) say where the note lives (`SRCH-6`).

**Tests.** `SearchStoreTests`: the scope starts at the listed folder; "All notes" does not call the navigator; a new scope runs the query again; the selection moves up and down and stops at the ends; Enter opens the selected result; a saved note does not reorder; the row models change only when the result set changes. `SearchResultMapperTests`: groups by path, the Files group, the title match, the limit row. `NoteSortMapperTests`.

**Smoothness.** Watch: add no work per key press on the main thread. Today the title matches cost about 9 ms per key with 11,003 notes (Debug build); moving them off the main thread is tuning package `T4` (3.2), not this phase. Rows are ready models; the result list is lazy. Hot spots you may fix: `SRCH-9`, `SRCH-11`.

**Pictures.** After: `search`, `lists`, `window`, `dark`.

**Documents.** `UX.md` section 2 (the list header), section 4 (Search field, No results), section 6 (Esc), section 8 (`⌘F`, `⇧⌘F`, ↑ ↓ Enter in a search). `ARCHITECTURE.md` 7.1 (`SearchStore`) and 9.7. `STATUS.md` (the decision also says that decision 32 changed), `CHANGELOG.md`.

**Done when.** The header never names a folder above a list of results; after "All notes" and Done the user is in the folder where the search began; a result can be found, walked and opened without the mouse.

### P8 editor (wave 3)

**Goal.** The page: the title stands alone, the buttons live in the toolbar, small facts live in one line, the format bar is flat, and a file looks like a note.

**Closes.** `EDIT-1` to `EDIT-11`, `EDIT-13`, `EDIT-14`, `FILE-1` to `FILE-3`, `WIN-1` (the page), `MOVE-2` (Full Width), `DOC-5`, `DOC-8`.

**Owns.** `Features/Editor/Views/**`, `Features/Editor/Models/{FormatBarMapper,FormatButtonModel,FormatColorModel,FormatStyleModel,TaskLineModel,TaskLineMapper,FileHeaderMapper,SaveState}.swift` and new models next to them, `Features/Assistant/Views/**`, `Features/Backlinks/Views/BacklinksButton.swift`, `Features/Files/Views/{FileViewerView,FilePreview}.swift`, `SlateEditor/PlainText/PlainTextEditorView.swift` (only the side margins).

**Must not touch.** `EditorStore*.swift` (`P9` changes it in this wave), the page toolbar view and `Features/Location/**` of `P2`, everything else in `SlateEditor`.

**What to do.**

1. The right part of the page toolbar (`EDIT-1`): fill the slot of `P2` with two groups of `BlockIconButton` and `BlockIconMenu`, 24 pt: view (Find in Note, Headings, Full Width) and note (Links here with its count, Versions, Export, Ask Claude). When the column is narrow, the note group folds into one "more" menu by a fixed rule of width.
2. The saved state (`EDIT-2`, `EDIT-13`): a small view of its own at the right end of the toolbar, which reads only the save state. Nothing when saved; "Saving…" when a save takes more than one second; a failed save is a `BlockBanner` under the toolbar. The page does not redraw on a save.
3. The title (`EDIT-14`): alone in its row, `TokenFont.pageTitle` (28 pt bold), two lines at most.
4. One meta line under the title (`EDIT-7`, `EDIT-8`) in `secondary`: for a task note the status menu, the ticket and the branch; "3 links here" (opens the same popover as the toolbar button); the edit date; "3 extra header lines" when the file header has lines Slate does not show. The header block is closed by default and opens from that part of the line.
5. The format bar (`EDIT-4`, `EDIT-5`, `EDIT-6`): a flat strip of 36 pt, no border, no shadow; groups by space; `BlockIconButton` of 28 pt. One row, and a fixed rule by width for the group that moves into "…"; no second row that is built and measured on each caret move. A button redraws only when its own state changed. The style menu and the colour menu use real key equivalents and real check marks.
6. One banner (`EDIT-9`): `BlockBanner` under the toolbar for a failed save, a change on disk, text found after a crash, and a change by an agent. One at a time, in this order of weight. Hints use `.hint`.
7. The Ask Claude card (`EDIT-10`): the agent tone of the banner block, the shared buttons, the shared field.
8. Full Width (`EDIT-11`): the margins move in `TokenMotion.layout`; the text wraps once, at the end.
9. The empty page keeps its sentence and gets the action ("New Note") as the shared button.
10. A file in the window (`FILE-1` to `FILE-3`): the same page toolbar with its own buttons (Quick Look, Open, Show in Finder, Versions), the title in the same style, a meta line with the size and the date, and "Preview only" as a clear chip next to Open. A text file gets the side margins of a note.

**Tests.** `FormatBarMapperTests` (the width rule for "…"; equal state gives equal models). A meta line mapper test (task facts, links, header lines, the order). A test for the banner order (a pure function). A test for the saved-state model (saved, saving after one second, failed). `FileHeaderMapperTests`, `FileRowMapperTests` for the viewer line.

**Smoothness.** Watch: no `body` reads `editor.text`; nothing in the toolbar or the title row is in the path of a key press; a caret move updates only the format buttons whose state changed; a save redraws only the saved-state view (today the editor `body` reads the open document, which is replaced after every save). Hot spots you may fix: `EDIT-5`, `EDIT-13`. Opening a long note (`EDIT-12`), the Markdown write after typing and the cost of a width change in the editor core are tuning packages `T5`, `T6` and `T8` (3.2).

**Pictures.** After: `editor`, `files`, `window`, `columns`, `actions`, `popovers`, `dark`.

**Documents.** `UX.md` section 2 (Editor, the file part of List), section 3 (editor title, format bar), section 4 (Format bar, the banners, Ask Claude card, Empty editor), section 5 (Saving, Conflict), section 6 ("text never jumps"). `STATUS.md` (the decision also says that decisions 160, 195 and 227 changed), `CHANGELOG.md`.

**Done when.** The title row holds only the title; every button has one home in the toolbar; a save does not blink; the format bar has no border; a file and a note share one page pattern.

### P9 place (wave 3, wiring)

**Goal.** A note opens where you left it: the same scroll position and the same caret.

**Closes.** The owner's answer 7.

**Owns.** `Features/Editor/EditorStore.swift` and a new `EditorStore+Place.swift`, a new `Shared/NotePlaces.swift`, `SlateEditor/RichTextEditorView.swift`, a new `SlateEditor/Core/RichTextController+Place.swift`, the wiring files (`PresentationAssembly.swift`, `StoreHarness.swift`).

**Must not touch.** `Features/Editor/Views/**`, the other `RichTextController` files.

**What to do.** Keep the place of a note (the caret and the first visible line) per note id in the app settings, like `WideNotes` and `SectionFolds`: nothing goes into the note file, and a rename or a move keeps it. Save the place when another note opens, when the window hides and on quit. Bring it back with one scroll after the first layout. A note opened from a search result, from a link to a heading or by a `slate://` link goes to its target, not to the old place. Keep the newest 500 places.

**Tests.** `NotePlacesTests` (store, read, the limit, an unknown id). `EditorStore` tests (the place is saved on a switch; a search result and a heading link win over the place). `RichTextControllerTests` (the caret and the scroll come back; a place past the end of a shorter text is safe). `RichTextPerformanceTests` still pass.

**Smoothness.** Watch: one scroll after layout, no full layout of a long note to find the place (TextKit 2 lays out what is on screen); no settings write per scroll step, only at the moments named above.

**Pictures.** None: a place does not show on a still picture. The manual check covers it.

**Documents.** `UX.md` section 2 (Editor). `ARCHITECTURE.md` 7.1 and the folder map. `STATUS.md`, `CHANGELOG.md`.

**Done when.** Open a long note, scroll, open another note, come back: the same lines are on screen and the caret is where it was.

### P10 keys (wave 4, wiring)

**Goal.** The hands stay on the keys: Tab walks the columns, arrows move inside them, and the focus shows.

**Closes.** `WIN-8`, `LIST-10`, `DOC-1`; the owner's answer 6.

**Owns.** `Shell/RootView.swift`, `Shell/MainWindow.swift`, `Shell/SidebarView.swift`, `Features/Vault/Views/FolderRow.swift`, `Features/NoteList/Views/{NoteListView,NoteCard,SubfolderCard,TrashListView,TrashRow}.swift`, `Features/Files/Views/FileRow.swift`, `Features/Search/Views/SearchResultsView.swift`, one new shared object for the active column in `Shared/`, the wiring files.

**Must not touch.** `Features/Editor/Views/**` and `SlateEditor` (`P11` works there in this wave); `AppWindows.swift`; the menus.

**What to do.**

1. Tab order: sidebar → list → title → text; ⇧Tab goes back. A hidden column is skipped.
2. In the sidebar ↑ and ↓ move the selection; → opens a folder, ← closes it or goes to its parent; Return shows the folder and moves the focus to the list.
3. In the list ↑ and ↓ move the selection through sub-folders, notes and files; Return opens and moves the focus to the text; the same in the search results and in the Trash.
4. The focused row shows a 2 pt accent ring inside its shape (appendix C). Only a move by the keyboard shows the ring; a click does not.
5. The column that has the focus shows `selectionFill`; the selected row of the other column shows `selectionFillQuiet` (`LIST-10`).
6. The keys that exist keep working: `⌘↑` and `⌘↓`, `⌘1` to `⌘9`, `⌘⌫`, and the rule that the text gets these keys when it has the focus.

**Tests.** The active-column object (the Tab order with hidden columns). Store tests for the arrow moves: the next and the previous folder in the visible tree, open and close, the ends; the next and the previous row over the groups of the list.

**Smoothness.** Watch: the focus is the state of one row; a move of the focus redraws two rows, not the list; no new layer per row.

**Pictures.** After: `window`, `lists`, `search`, `dark`. Add a scene file `focus` that moves the focus by key, so the ring and the two selection strengths are on a picture.

**Documents.** `UX.md` section 6 (focus and Tab order), section 8 (the new keys), section 9 point 7. `STATUS.md`, `CHANGELOG.md`.

**Done when.** From a fresh window a user reaches any folder, any note and the text with Tab, arrows and Return only, and always sees where the keys go.

### P11 calm (wave 4)

**Goal.** A trial: more room and more quiet while you read and write.

**Closes.** The owner's answer 12, `EDIT-3` (its last part).

**Owns.** `Features/Editor/Views/EditorView.swift` and the header views of `P8`, the page toolbar view of `P2`, `SlateEditor/RichTextEditorView.swift`, a new `SlateEditor/Core/RichTextController+ScrollEdge.swift`, a new `EditorStore+Calm.swift`.

**Must not touch.** `RootView.swift`, the rows of the sidebar and the list (`P10` works there), `Features/Settings/**`.

**What to do.**

1. The header folds: when the text is scrolled past the title, the title shows small in the page toolbar, between the path and the buttons, and the meta line goes away. Scrolling back to the top brings both back. The header lies over the text; only its offset and opacity change. The editor tells the store when a threshold is crossed, not per pixel.
2. Calm typing: after two seconds of typing, the toolbar buttons of the page and the format bar fade to 40 %. A move of the pointer or a shortcut key brings them back at once. They stay clickable while faded.
3. One preference key, `editor.calmPage`, default on. With it off, the page behaves as after `P8`. No switch in Settings during the trial; the manual check gives the `defaults` command.
4. One commit, so the trial can be taken out with one revert.

**Tests.** A test for the fold rule (the threshold in both directions, no flip-flop at the edge). A test for the calm timer over the clock spy (fades after two seconds of typing; a pointer move brings it back; the key turns it off). `RichTextPerformanceTests` still pass.

**Smoothness.** Watch: nothing runs per scroll step besides one compare with the threshold; the fade is one opacity change on two layers, set by a timer, not per key; the text never wraps because of the fold.

**Pictures.** After: `editor`. Add a scene file `calm` that scrolls a long note, so the folded header is on a picture.

**Documents.** `UX.md` section 2 (Editor) with the word "trial". `STATUS.md`: the decision, and a manual check that ends with the owner's verdict (keep, change or remove). `CHANGELOG.md`.

**Done when.** The name of the note stays in view while a long note is scrolled; the bars are quiet while typing and back at the first move of the pointer; the format bar is always reachable.

### P12 windows (wave 5, wiring)

**Goal.** The small windows follow the new look: the quick note field, the first launch window and Settings.

**Closes.** `QUICK-1` to `QUICK-4`, `SET-1` to `SET-7`, `MOVE-2` (quick note); the owner's answer 11.

**Owns.** `Features/Capture/**` (with `CaptureStore.swift`), `Shell/{CapturePanel,FirstLaunchView,FirstLaunchWindow}.swift`, `Features/Settings/Views/**`, `Features/Settings/Models/SettingsPage.swift`, `Shell/AppWindows.swift` (only `showCapture`, `saveCapture`, `closeCapture`, `captureOrigin`, `openSettings`, `makeSettingsWindow`), the other wiring files if needed.

**Must not touch.** The menus in `AppWindows.swift`, `MainMenuBuilder.swift`, `SettingsStore.swift` beyond a new member with a test.

**What to do.**

1. Quick note: Save is a real accent button (`QUICK-1`); a quiet key line at the bottom, "⏎ Save · ⌘⏎ Save and open · Esc Close" (`QUICK-2`); after Enter the panel shows a check and "Saved to Drafts" for 400 ms, then fades (`QUICK-3`); a failed save shows in the panel, which stays open; when the panel opens again with kept text it says "Draft kept"; in: a fade and a 4 pt rise, out: a 100 ms fade (`QUICK-4`). The panel still never takes the focus of the app the owner works in.
2. First launch: the shared accent button (`SET-5`).
3. Settings: two tabs in the window bar, General and Shortcuts (`SET-3`, `SET-7`); no sidebar. General has named groups (`SET-1`, `SET-2`): Notes folder, Start, Look, Links, Backup and versions, Trash, AI access, Check-up. A caption sits under its row without a line (`SET-6`). "Rebuild search" explains itself with a caption, not with `.help` (`SET-4`). Questions (Clear History) use the shared blocks.

**Tests.** `CaptureStoreTests` (the saved sign, a failed save keeps the panel and the text, "Draft kept"). `SettingsStoreTests` for any new member.

**Smoothness.** Watch: the quick note panel opens without building the main window's models; no timer runs while the panel is closed.

**Pictures.** After: `quick_note`, `first_launch`, `settings`.

**Documents.** `UX.md` section 2 (Quick note field, Settings, First launch), section 5. The `panel-window` skill. `STATUS.md`, `CHANGELOG.md`.

**Done when.** A user sees that a quick note was saved and where; Settings has two tabs and every group has a title.

### P13 previews (wave 5)

**Goal.** No Markdown marks in the previews of the list and in the excerpts of the search.

**Closes.** `LIST-18`, `DOC-10`; the owner's answer 16.

**Owns.** `SlateData/Index/{IndexedNoteBuilder,GRDBSearchIndex,IndexSchema,SearchSQL}.swift`, `SlateDomain/Policies/{SearchMatchPolicy,PreviewPolicy,MarkdownText}.swift`, their tests.

**Must not touch.** Every file in `SlatePresentation`, `SlateUI` and `SlateEditor`. The note files: only derived data changes.

**What to do.** The preview of a note and the excerpt around a match are plain text: no `#`, no `[[ ]]`, no `[!NOTE]`, no table pipes, no emphasis marks, no link addresses; a separator between blocks, so a heading and the next line do not run together. A search still finds the text that the user sees. The excerpt of a note found by its title is the start of its text. If the stored text of the index changes, raise the schema version, so the index is built again once at the next launch. This phase needs an ADR, because `STORAGE-FORMAT.md` section 9 describes the index: the orchestrator gives the number.

**Tests.** `IndexedNoteBuilderTests` (each kind of mark, the separator), `SearchMatchPolicyTests` and `PreviewPolicyTests`, `GRDBSearchIndexTests` (the excerpt of an index hit; a search for a word next to a mark). `IndexPerformanceTests` with `SLATE_PERF_VAULT`: the full scan and the search are not slower than on your start commit (the search limit of 50 ms already fails on `main`, see 1.5).

**Smoothness.** Watch: the plain text is made when a note is indexed, off the main thread, never when a row is drawn.

**Pictures.** After: `window`, `lists`, `search`.

**Documents.** The new ADR. `STORAGE-FORMAT.md` section 9. `STATUS.md`, `CHANGELOG.md`.

**Done when.** No picture of the list or of the search shows a Markdown mark.

### P14 menus (wave 6, wiring)

**Goal.** The menus mirror each other, say what they will do, and every word in the app follows one rule.

**Closes.** `MENU-1` to `MENU-4`, `MENU-7`, `DOC-6`; the owner's answer 13.

**Needs.** The fix for `FAULT-1` and `FAULT-2` (3.1) on `main`.

**Owns.** `Shell/{MainMenuBuilder,MenuTarget}.swift`, `Shell/AppWindows.swift` (the main menu, the menu of the menu bar icon, when the menu is built), `SlateEditor/EditorMenuActions.swift` when a title changes, and for words only: any view file.

**Must not touch.** Layout, sizes and behaviour of any view; the stores.

**What to do.**

1. One list of note commands, used by the Note menu and by the card menu (`MENU-1`): Pin, Move to, Duplicate, Copy Path, Copy Link, Show in Finder, Versions, Find in Note, Move to Trash.
2. Menu items say the state (`MENU-2`): "Hide Folders" or "Show Folders", "Hide Notes List" or "Show Notes List", a tick on Full Width.
3. The Format menu gets sub-menus: Style, List, Insert (`MENU-3`).
4. The main menu is built once and updated when the folders change, not on every activation (`MENU-7`).
5. The menu of the menu bar icon: the same words and order rule. No new item.
6. Words (`MENU-4`, owner's answer 13, appendix C): Title Case for commands in menus and on buttons; sentence case for sentences, hints, placeholders, section headers and empty states; the British spelling. Go through every view.
7. `UX.md` section 8 and the Screens table of `STATUS.md` still name "Open as window", which is gone since ADR 0016 (`DOC-6`): remove it.

**Tests.** `MainMenuBuilderTests` (the titles by state, the sub-menus, the one command list). A test that the Note menu and the card menu come from the same list.

**Smoothness.** Watch: no menu is built on activation or in a `body`.

**Pictures.** After: `menus`, `popovers`, `window`.

**Documents.** `UX.md` section 6 (menus mirror each other), section 7 (the words rule), section 8 (every key is in the main menu). `STATUS.md`, `CHANGELOG.md`.

**Done when.** Every command of the card menu is in the Note menu; no item says "Show or Hide"; one spelling and one case rule hold on every picture.

### P15 cleanup (wave 7, wiring)

**Goal.** One system is left: the old blocks and names are gone, a check keeps it that way, and the documents describe the app as it is.

**Closes.** `CONS-1` to `CONS-7` (for good).

**Owns.** `SlateUI/**` (with `Theme.swift`), `Scripts/check-layers.sh`, `Scripts/layer-exceptions.txt`, any view file for a mechanical swap of an old name for a token or a block, all documents and skills.

**Must not touch.** Behaviour. This phase changes no look on purpose: its pictures must equal the pictures before it.

**What to do.**

1. Search for every use of an old block (`IconButton`, `RoundButton`, `OverflowMenu`, `Tag`, `EmptyStateView`, `InlineConfirmation`, `ListSectionHeader`, `SoftPill`) and of an old `Theme` name. Swap what is left, then remove the old types and names.
2. Add checks to `Scripts/check-layers.sh` for `SlatePresentation`: no radius, opacity tint, fixed font size or animation duration typed as a number in a view; no shadow outside `TokenShadow`; no `.help(`; no `DateFormatter()`, `RelativeDateTimeFormatter()` or `NumberFormatter()` outside `SlateUI/Formatters/`, and there only in a `static let`; in `Views/` no `summaries.filter`, `summaries.sorted`, `summaries.first` and no `.visibleNotes.contains`. List a real exception with its reason in `layer-exceptions.txt`.
3. Take the full picture set into `<work>/.pictures/final/` and compare it with the first set of `P0`: every finding of appendix E that a phase closed must be gone on the pictures. List what is not.
4. Read `UX.md` once as a whole and make it revision 3: remove the "in progress" line, fix what two phases left uneven. The same for `ARCHITECTURE.md` section 7, the folder map, `CLAUDE.md`, the `slate-map`, `ui-components` and `panel-window` skills.
5. Collect the manual checks of all phases into one list in `STATUS.md` for the owner's pass on the Release build.

**Tests.** The tests of removed types go with them. `Scripts/check-layers.sh` passes and fails on a sample of each new rule.

**Smoothness.** Nothing new to watch.

**Pictures.** The full set, see step 3.

**Documents.** All of step 4. `STATUS.md`: Stage, Screens, Next steps (the later work of 3.2). `CHANGELOG.md`.

**Done when.** A search finds no old block and no typed look number in a view; the layer check guards it; `UX.md` is revision 3.

---

## Appendix A: tokens

`P1` adds them to `SlateUI`. After `P1` these tables live in `UX.md` section 3.

### Spacing and layout

| Token | Value | Use |
|---|---|---|
| `TokenSpacing.xxs` | 2 | between a title and its second line |
| `TokenSpacing.xs` | 4 | between an icon and its text; between buttons of one group |
| `TokenSpacing.s` | 6 | between cards |
| `TokenSpacing.m` | 8 | inner padding of rows and bars; side inset of the sidebar |
| `TokenSpacing.l` | 12 | card padding; side inset of the list and of a toolbar; between button groups |
| `TokenSpacing.xl` | 16 | padding of popovers and banners; between list groups |
| `TokenSpacing.xxl` | 24 | side inset of the page |
| `TokenSpacing.xxxl` | 32 | empty states |
| `TokenLayout.toolbarHeight` | 44 | the one line of controls |
| `TokenLayout.windowControls` | as wide as the window buttons and the two column buttons need | the start of the toolbar of the first visible column |
| `TokenLayout.rowHeight` / `compactRowHeight` | 30 / 36 | sidebar rows / sub-folder and file rows in the list |
| `TokenLayout.controlSmall` / `controlRegular` | 24 / 28 | icon buttons in a toolbar / in the format bar |
| `TokenLayout.fieldHeight` | 30 | search field, name fields |
| `TokenLayout.barHeight` | 36 | format bar |
| `TokenLayout.iconColumn` | 18 | the icon slot of every row |
| `TokenLayout.textWidth` | 720 | the text column of a note |
| `TokenLayout.narrowWindow` | 900 | under this width the sidebar hides by itself |

### Radii

| Token | Value | Use |
|---|---|---|
| `TokenRadius.control` | 6 | icon buttons, fields in bars, thumbnails |
| `TokenRadius.row` | 8 | selection pills, rows, hints, callouts, menus the app draws |
| `TokenRadius.card` | 10 | note cards, banners, the file card, images, tables |
| `TokenRadius.panel` | 12 | popovers, the Ask Claude card |
| `TokenRadius.float` | 14 | the quick note field, toasts |
| capsule | | status tags and chips only |

An inner radius is the outer radius minus the padding, but not under 4. The values 5 and 7 and every typed radius go away.

### Type

| Token | Size and weight | Use |
|---|---|---|
| `TokenFont.pageTitle` | 28 bold | the title of a note or a file |
| `TokenFont.columnTitle` | 17 semibold | the title in the list toolbar; popover titles |
| `TokenFont.body` | 13 regular | sidebar rows, menus, buttons |
| `TokenFont.rowTitle` | 13 semibold | the title of a card or a row |
| `TokenFont.secondary` | 12 regular | previews, the meta line, paths, captions |
| `TokenFont.meta` | 11 regular | dates, counts, key hints |
| `TokenFont.sectionHeader` | 11 semibold | group headers, third text colour, sentence case |
| `TokenFont.tag` | 10 semibold | status tags only |
| `TokenFont.mono` | 12 monospaced | paths, commands, diffs |

Nothing is under 11 pt but a tag. The text of a note keeps its styles (body 15 pt). Icons: 12 pt medium in a 24 pt button, 13 pt medium in a 28 pt button, 14 pt regular in the icon column.

### Colours, fills, shadow

| Token | Light | Dark | Use |
|---|---|---|---|
| `TokenColor.planeSidebar` | white 0.935 | white 0.115 | sidebar |
| `TokenColor.planeList` | white 0.955 | white 0.135 | list column |
| `TokenColor.page` | white 1.0 | white 0.19 | the page, popovers, floating things |
| `TokenColor.cardFill` | black 4 % | white 6 % | cards and compact rows on a plane |
| `TokenColor.hoverFill` | black 6 % | white 8 % | hover of rows and buttons |
| `TokenColor.pressedFill` | black 10 % | white 12 % | press |
| `TokenColor.selectionFill` | accent 16 % | accent 26 % | the selected row in the active column |
| `TokenColor.selectionFillQuiet` | black 8 % | white 10 % | the selected row in the other column |
| `TokenColor.dropFill` and `dropStroke` | accent 20 % and accent, 1.5 pt | the same | a drop target |
| `TokenColor.matchFill` | yellow 35 % | yellow 30 % | matched words in search results |
| `TokenColor.textPrimary`, `textSecondary`, `textTertiary` | the system label colours | | text |
| `TokenColor.separator` | the system separator | | only under the toolbar when the page is scrolled, and in menus |
| `TokenColor.success`, `warning`, `danger`, `info`, `agent` | green, orange, red, blue, purple | | banners, tags, toasts; a banner fill is the colour at 12 % |
| accent | the system accent | | selection, links, primary buttons |
| folder colours | eight system colours | | as today |

`TokenShadow.floating`: black 16 %, radius 16, y 6, with a 0.5 pt separator outline. Only popovers, toasts, the quick note field and the editor's floating cards use it.

### Motion

| Token | Value | Use |
|---|---|---|
| `TokenMotion.press` | none | press, selection, toggles |
| `TokenMotion.hover` | in: none; out: ease out, 120 ms | hover fills, hover buttons |
| `TokenMotion.reveal` | 180 ms, no bounce | a row comes or goes, a banner, a toast, a confirmation, list order |
| `TokenMotion.layout` | 260 ms | a column shows or hides, Full Width |

With Reduce Motion on, `reveal` and `layout` are a 120 ms fade.

---

## Appendix B: shared blocks

`P1` adds them to `SlateUI`, each with a light and a dark preview. They take plain values. The right column says what they replace; the phase that owns a screen does the replacing.

| Block | What it is | Replaces |
|---|---|---|
| `BlockIconButton(systemImage:hint:size:isActive:tint:action:)` | The one icon button: 24 or 28 pt; hover, press, active and disabled states; the hint and the accessibility label | `IconButton`, `RoundButton`, `FormatButton`, bare images |
| `BlockIconMenu(systemImage:hint:size:) { items }` | The same look, opens a menu; the items are built when it opens | `OverflowMenu`, the Sort, Export, Ask Claude, More and "+" menus |
| `BlockButton(_:role:action:)` | A text button: accent (primary), plain, destructive | `AccentButtonStyle`, system capsules, system prominent buttons |
| `BlockRow(isSelected:isActiveColumn:isDropTarget:isFocused:height:) { content } trailing: { actions }` | A row or a card: fill, hover, press, selection with no animation, drop look, focus ring; the trailing slot fades in on hover and never changes the layout | `softPill` and nine hand-made rows |
| `BlockSectionHeader(_:count:) { accessory }` | A group header in a list or the sidebar | `ListSectionHeader`, the "Folders" and "Projects" labels |
| `BlockToolbar { leading } center: { } trailing: { }` | The 44 pt line of a column, with the window drag area behind it | three hand-made headers |
| `BlockBanner(role:icon:text:) { actions }` | A notice under the toolbar: roles `info`, `warning`, `danger`, `agent`, `update` | three editor banners, the red delete block, `InlineConfirmation` |
| `BlockConfirm(question:confirmTitle:role:onConfirm:onCancel:)` | "Move to the Trash?" with two real small buttons, in the trailing part of a row; Esc and five seconds cancel | three copies of "Yes · No" |
| `BlockChip(_:systemImage:tint:)` and `BlockChipButton` | A capsule: status, folder, scope, count | `Tag`, four hand-made capsules |
| `BlockEmpty(systemImage:title:actionTitle:shortcut:size:)` | An empty state in two sizes, `page` and `compact` | `EmptyStateView`, plain texts |
| `BlockPopover(title:width:) { content }` | The frame of a popover: padding 16, the title style, widths 320, 400, 640 | six popovers with their own padding and title |
| `BlockKeyHint(_:)` | Keys as quiet text ("⌘N") | typed strings |
| `BlockField` (a style) | The look of a name field or a search field: `page` fill, radius 6, accent ring on focus | `FolderNameField`, `FileNameField`, `SearchField`, system bordered fields |

`SlateEditor` cannot import `SlateUI`. `P4` adds one `EditorMetrics` there with the same numbers.

---

## Appendix C: states, icons, words

### States

| State | Look |
|---|---|
| Rest | no fill (rows on a plane), `cardFill` (cards) |
| Hover | `hoverFill` over the rest fill; trailing actions fade in without moving anything |
| Pressed | `pressedFill` |
| Selected, active column | `selectionFill`; the title stays in the primary colour |
| Selected, other column | `selectionFillQuiet` |
| Keyboard focus | a 2 pt accent ring inside the shape |
| Disabled | 40 % opacity, no hover |
| Drop target | `dropFill` and `dropStroke` |
| Busy | a small spinner in the trailing slot; the row stays usable |

### One icon per meaning

| Meaning | Icon |
|---|---|
| Versions of a note | `clock.arrow.circlepath` |
| Changes of a folder | `list.bullet.clipboard` |
| Text found after a crash | `arrow.uturn.backward.circle` |
| Links here | `link` |
| Restore | `arrow.uturn.backward` |
| Ask Claude | `sparkles` |
| Changed by an agent | `wand.and.stars` |
| Show in Finder | `arrow.up.forward.square` |
| Move to | `folder` |
| Back, Forward | `chevron.left`, `chevron.right` |
| To the parent folder | the name of the parent as text, no icon |
| Show or hide the folders | `sidebar.left` |
| Show or hide the list | `rectangle.split.3x1` |
| Headings | `list.bullet.indent` |
| Find in Note | `text.magnifyingglass` |
| Search | `magnifyingglass` |

### Words

- Commands in menus and on buttons: Title Case ("New Folder", "Move to Trash", "Keep Mine", "Back Up Now").
- Sentences, hints, placeholders, section headers, row labels and empty states: sentence case ("All notes", "This week", "Nothing here yet.").
- The British spelling everywhere: "Colour".
- The words of `UX.md` section 7 stay: Notes folder, Folder, Quick note, Version, Trash.
- A sentence, not a label with a colon, where there is room. An error says what to do next.

---

## Appendix D: pictures

Window 1280 × 800, light, the sample notes folder of `Scripts/ui-vault.sh`, unless the name says otherwise. The names are the ones of the experiment, so a new picture can be laid next to an old one.

| Scene | Pictures |
|---|---|
| `window` | `01-window` |
| `lists` | `02-list-all-notes`, `03-list-folder-subfolders-files`, `04-list-subfolder`, `05-list-project-tasks`, `06-task-note`, `07-empty-folder-empty-editor`, `08-trash` |
| `editor` | `10-editor-wide-table`, `11-editor-wide-table-full-width`, `11-editor-wide-table-note-only`, `12-editor-diagram`, `13-editor-pictures-files`, `14-editor-callouts`, `15-editor-file-header`, `16-editor-long-title` |
| `files` | `17-file-text`, `18-file-preview-pdf`, `19-file-preview-image` |
| `columns` | `20-columns-no-folders`, `21-columns-note-only`, `22-window-minimum-size` |
| `dark` | `30-dark-window`, `31-dark-folder-files`, `32-dark-table`, `33-dark-callouts`, `34-dark-pictures-files` |
| `search` | `40-search-in-folder`, `41-search-all-notes`, `42-search-result-open`, `43-search-no-results` |
| `quick_note` | `50-quick-note-empty`, `51-quick-note-text`, `52-dark-quick-note` |
| `settings` | `60-settings-general`, `61-settings-shortcuts`, `62-dark-settings-general` |
| `first_launch` | `65-first-launch` |
| `actions` | `70-new-folder-field`, `71-note-trash-confirm`, `72-toast-undo`, `73-toast-copied`, `74-find-in-note`, `75-folder-delete-confirm` |
| `popovers` | `80-hover-note-card`, `81-note-context-menu`, `82-folder-context-menu`, `83-versions-popover`, `84-folder-changes-popover`, `85-sort-menu`, `86-style-menu`, `87-headings-menu`, `88-ask-claude-menu`, `89-colour-menu`, `97-export-menu` |
| `menus` | `90-menu-file`, `91-menu-edit`, `92-menu-format`, `93-menu-note`, `94-menu-go`, `95-menu-view` |

Known limits of the sample run: no picture of the menu of the menu bar icon; no hover inside the text (table grips, link card, copy button); no failed save, no banners, no drag and drop, no update row, no Ask Claude card; a Mermaid diagram may still show "Drawing diagram…"; `73-toast-copied` puts a path on the clipboard. A phase that changes one of these adds it to its manual check, or adds a scene when that is cheap.

---

## Appendix E: audit findings in one line

The full text, with the place in the code for each finding, is in the experiment's `plan.md` (how to read it: 1.2 of this file). **PERF** marks a finding about smoothness. The audit measured none; ADR 0031 point 12 has the numbers that exist.

### Window

| ID | Finding | Phase |
|---|---|---|
| `WIN-1` | Three header zones at three heights | `P2`, then `P5`, `P7`, `P8` |
| `WIN-2` | Sidebar and list share one colour; cards and page share one colour | `P2`, `P6` |
| `WIN-3` | The minimum window (820 pt) is narrower than the columns need (868 pt) | `P2` |
| `WIN-4` | The row over the page moves sideways when columns hide; the folders button lives in three places | `P2` |
| `WIN-5` | **PERF** Hiding a column animates the real width, so the note text wraps on every frame | `P2` |
| `WIN-6` | The resize handle is invisible; a pushed cursor can stay; **PERF** a settings write per drag step | `P2` |
| `WIN-7` | The page has round corners only on its left, by a clip shape; a 4 pt gap | `P2` |
| `WIN-8` | No column shows keyboard focus; rows are not focusable | `P10` |
| `WIN-9` | A 32 pt strip with only the window buttons lies over all columns | `P2` |

### Sidebar

| ID | Finding | Phase |
|---|---|---|
| `SIDE-1` | Flat, mixed structure: a section looks like an item | `P5` |
| `SIDE-2` | Two patterns for "new": a "+" for projects, a grey full-width button for folders | `P5` |
| `SIDE-3` | The folder number counts sub-folders too; the list shows only direct notes | `P6` |
| `SIDE-4` | The icon column is not straight | `P5` |
| `SIDE-5` | The arrow of a folder is a 12 × 12 pt target | `P5` |
| `SIDE-6` | A drop target looks like the selected folder | `P5` |
| `SIDE-7` | The delete question opens under the row and pushes rows down; three copies | `P5` |
| `SIDE-8` | The gear and the hide button take the most visible place | `P5` |
| `SIDE-9` | Nothing marks the folder of the open note when another folder is listed | `P5` |
| `SIDE-10` | Trash is at the end of the scrolling list | `P5` |
| `SIDE-11` | The update button is the loudest thing and redraws every second | `P5` |
| `SIDE-12` | **PERF** Counts per row in the body: folders × notes string tests per redraw | `P6` |

### Note list

| ID | Finding | Phase |
|---|---|---|
| `LIST-1` | The header mixes three button styles; two "back" arrows with two meanings | `P7` |
| `LIST-2` | In a sub-folder the title is only the last name; no count | `P7` |
| `LIST-3` | A task folder row holds five things; the name is cut | `P6` |
| `LIST-4` | Sub-folders, notes and files are the same white card; pinned notes have no group | `P6` |
| `LIST-5` | Preview 11 pt grey, date 10 pt grey; empty previews keep two lines | `P6` |
| `LIST-6` | Relative dates change all the time | `P6` |
| `LIST-7` | The "…" button costs 28 pt of every card; **PERF** a menu per visible card | `P6` |
| `LIST-8` | The Trash question makes the card grow | `P6` |
| `LIST-9` | The list never animates a change of order | `P6` |
| `LIST-10` | Selection in the list and in the sidebar has the same strength | `P10` |
| `LIST-11` | Two big empty signs side by side | `P6`, `P8` |
| `LIST-12` | Trash cards keep an empty band for hidden buttons | `P6` |
| `LIST-13` | In the Trash the same field only filters titles | `P7` |
| `LIST-14` | The progress line always keeps 8 pt | `P7` |
| `LIST-15` | **PERF** The visible list is filtered and sorted on every read | `P6` |
| `LIST-16` | **PERF** A lazy stack of heavy SwiftUI cards | later (3.2) |
| `LIST-17` | **PERF** A file row asks the system for its icon in the body | `P6` |
| `LIST-18` | Previews and excerpts show Markdown marks | `P13` |
| `LIST-19` | On hover a card loses its fill | `P6` |
| `LIST-20` | Dates mix four forms in one list | `P6` |

### Search

| ID | Finding | Phase |
|---|---|---|
| `SRCH-1` | Results sit under the header of the folder, with buttons that do not act on them | `P7` |
| `SRCH-2` | The scope is one grey line; the placeholder is "Search" | `P7` |
| `SRCH-3` | "Search all notes" moves the sidebar; the place is lost | `P7` |
| `SRCH-4` | A result shows only the top folder | `P7` |
| `SRCH-5` | Matches are bold in pale text; no count; a silent stop at 100 | `P7` |
| `SRCH-6` | An opened result has no home in the sidebar | `P5`, `P7` |
| `SRCH-7` | Enter opens only the first result; no arrows; one Esc clears everything | `P7` |
| `SRCH-8` | Four shortcuts for two functions, shown nowhere | `P7` |
| `SRCH-9` | **PERF** Every save of the open note runs the search again and can reorder it | `P7` |
| `SRCH-10` | "No notes match" has its own style | `P7` |
| `SRCH-11` | **PERF** Each result row builds its styled text in the body | `P7` |
| `SRCH-12` | Result cards have three heights; the excerpt of a title match lacks the word; plain file icons | `P7` |

### Editor

| ID | Finding | Phase |
|---|---|---|
| `EDIT-1` | The title shares its row with up to seven small grey buttons | `P8` |
| `EDIT-2` | "Saved" blinks on every save; a failed save is a tiny label | `P8` |
| `EDIT-3` | 112 to 200 pt of chrome before the first line of text | `P8`, `P11` |
| `EDIT-4` | The format bar is an island with a border and a shadow; sizes differ from `UX.md` | `P8` |
| `EDIT-5` | **PERF** The format bar builds and measures two rows on every caret move | `P8` |
| `EDIT-6` | Hand-made menu marks: shortcuts and ticks typed into titles | `P8` |
| `EDIT-7` | Task facts, links here and dates in three places | `P8` |
| `EDIT-8` | The file header block is open by default | `P8` |
| `EDIT-9` | Three banner copies; only one can show; they appear without motion | `P8` |
| `EDIT-10` | The Ask Claude card uses system buttons and a system field | `P8` |
| `EDIT-11` | Full Width switches with a jump | `P8` |
| `EDIT-12` | **PERF** A note is parsed and styled on the main thread when it opens | later (3.2) |
| `EDIT-13` | **PERF** The whole editor view redraws on every change of the save state | `P8` |
| `EDIT-14` | The title of the note and a "Title" paragraph look the same | `P8` |
| `EDIT-15` | The menus of the format bar are see-through | not planned |
| `EDIT-16` | The yellow highlight is dull in dark mode | `P4` |

### Blocks in the text, files, quick note, Settings

| ID | Finding | Phase |
|---|---|---|
| `BLOCK-1` | The editor's own controls use their own radii, fonts and shadows | `P4` |
| `BLOCK-2` | A table shows every handle at once; a cut table gives no sign | `P4` |
| `BLOCK-3` | The text jumps when a diagram arrives | `P4` |
| `BLOCK-4` | A missing file looks like a normal file card | `P4` |
| `BLOCK-5` | Purple means "important" and "agent" | not planned |
| `BLOCK-6` | Find in Note is the system find bar | not planned |
| `BLOCK-7` | Three floating things with three radii and shadows | `P4` |
| `BLOCK-8` | Callouts that follow each other touch | `P4` |
| `FILE-1` | The file header has its own style | `P8` |
| `FILE-2` | A text file runs from edge to edge | `P8` |
| `FILE-3` | "Preview only" is the hardest text to read | `P8` |
| `QUICK-1` | "⏎ Save" looks like a label | `P12` |
| `QUICK-2` | The keys are only in a hover hint | `P12` |
| `QUICK-3` | Nothing in the panel says that the note was saved, or that a save failed | `P12` |
| `QUICK-4` | The panel fades in and leaves with no motion | `P12` |
| `SET-1` | Seven groups, five without a title | `P12` |
| `SET-2` | Backup, Clear History and Trash days share one group | `P12` |
| `SET-3` | A split view with a sidebar for two pages | `P12` |
| `SET-4` | "Rebuild search" explains itself with the system tooltip | `P12` |
| `SET-5` | First launch uses the system prominent button | `P12` |
| `SET-6` | A caption sits in its own row between two settings | `P12` |
| `SET-7` | The Settings window has a button that hides a two-item sidebar | `P12` |

### Menus, feedback, consistency, motion

| ID | Finding | Phase |
|---|---|---|
| `MENU-1` | The Note menu lacks commands that the card menu has | `P14` |
| `MENU-2` | "Show or Hide the Folders" does not say the state | `P14` |
| `MENU-3` | The Format menu has 25 items in one list | `P14` |
| `MENU-4` | Mixed case and mixed words in menus | `P14` |
| `MENU-5` | Esc with no search jumps to the parent folder | `P2` |
| `MENU-6` | The menu of the menu bar icon is hidden knowledge | not planned (parked) |
| `MENU-7` | **PERF** The main menu is built again on every activation | `P14` |
| `FEED-1` | The toast is centred on the window, one line, no icon | `P2` |
| `FEED-2` | A new toast drops the Undo of the old one | not planned |
| `FEED-3` | All toasts look the same; errors point to Activity without a link | `P2` (look) |
| `FEED-4` | Undo has no time cue | `P2` |
| `FEED-5` | Two confirm patterns | `P1`, then each screen |
| `FEED-6` | Four empty-state styles | `P1`, then each screen |
| `FEED-7` | **PERF** Every hinted view tracks its frame all the time | `P1` |
| `FEED-8` | "New folder" opens its field far from the button | `P5` |
| `CONS-1` | The same piece built many times | `P1` to `P15` |
| `CONS-2` | Radii 5, 6, 7, 8, 10, 12, 14 and more, many typed by hand | `P1`, `P15` |
| `CONS-3` | Ten font sizes; much text at 10 pt grey | `P1`, `P15` |
| `CONS-4` | Side insets and row heights with no scale | `P1`, `P15` |
| `CONS-5` | Fixed greys and typed opacities with no name | `P1`, `P15` |
| `CONS-6` | Five shadow recipes | `P1`, `P15` |
| `CONS-7` | One icon with two meanings | each screen |
| `CONS-8` | Fourteen shared blocks that no view uses | `P1` |
| `MOVE-1` | Selection fades in over 150 ms; hover differs per button | `P1` |
| `MOVE-2` | No motion where it would explain a change | `P6`, `P8`, `P12` |
| `MOVE-3` | Motion where it costs: column widths, banners | `P2`, `P8` |
| `MOVE-4` | Durations and curves typed by hand | `P1` |

### Where documents and code disagree

| ID | Document says | Code does | Phase |
|---|---|---|---|
| `DOC-1` | `UX.md` 6: Tab order and a visible focus | Rows are not focusable | `P10` |
| `DOC-2` | `UX.md` 5: an error toast has "Details" | The text says "See Activity in Settings." | `P2` (the document) |
| `DOC-3` | `UX.md` 4: the question replaces the hover button | It opens under the row | `P5`, `P6` |
| `DOC-4` | `UX.md` 1 and 3: one warm accent colour | The system accent | `P1` (the document) |
| `DOC-5` | `UX.md` 3: format bar buttons 28 × 28, radius 6, no shadow | 28 × 26, radius 7, a border and a shadow | `P8` |
| `DOC-6` | `UX.md` 8 and `STATUS.md` Screens: "Open as window" | The panel is gone (ADR 0016) | `P14` (the documents) |
| `DOC-7` | `ARCHITECTURE.md` 7.5: `Theme.base` is a system colour | Fixed greys | `P1` (the document) |
| `DOC-8` | `UX.md` 2: the file header row is quiet | Open by default | `P8` |
| `DOC-9` | The `ui-components` skill lists DevHub blocks and sizes | Slate uses none of them | `P1` |
| `DOC-10` | ADR 0008: no Markdown marks on screen | Previews and excerpts show them | `P13` |
