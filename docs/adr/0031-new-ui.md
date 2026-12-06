# ADR 0031: The new UI

Status: accepted, 2026-12-05. Built in phases `P0` to `P15` (2026-12-06, `docs/ui-redesign-plan.md`; the step log below). Amends `UX.md` revision 2 (it became revision 3, phase by phase), ADR 0016 point 8 (Esc), and `STATUS.md` decisions 32, 81, 100, 160, 175, 189, 195, 224 and 227. The work plan is `docs/ui-redesign-plan.md`.

## Context

The owner finds the UI of Slate unclear in places. The goal: a UI that is fresher, more structured and clearer, and that answers at once.

An experiment on the branch `experiment/ui-ux` looked at every screen of `main`. It made 61 pictures of the running app and wrote down about 120 findings, each with an ID (`WIN-1`, `SRCH-3`, …). The ten that matter most:

1. Search is cut off from its context. The header still names the folder, the scope is one grey line, a result does not say where the note lives, and one Esc destroys the results.
2. The window has no single line of controls: three header zones at three heights.
3. The title of a note shares its row with up to seven small grey buttons.
4. The sidebar and the list have one colour. The note cards and the page have one colour. The page is not the clear main place.
5. Sub-folders, notes and files in the list all look like the same white card. Pinned notes have no group.
6. Small grey text: previews at 11 pt, dates and section titles at 10 pt.
7. The same piece is built many times with small differences: 7 kinds of icon button, 6 kinds of capsule, 9 hand-made rows, 3 inline confirmations, 4 empty states.
8. A click feels slow, because selection fades in over 150 ms. Other changes jump, because pin, sort, move and trash have no motion at all.
9. The number next to a folder counts notes in sub-folders too. The list shows only the notes directly in the folder.
10. The minimum window is narrower than the three columns need.

The experiment branch is a sample. It is never merged, and its code is never copied to `main`. The owner answered the 16 open questions of the experiment on 2026-12-05. This ADR records the concept and those answers. The plan turns them into phases for `main`.

## Decision

### 1. Five rules

1. **The page is the place.** The note page is the only white surface. The sidebar and the list are quieter planes around it.
2. **One line of controls.** A 44 pt toolbar runs across the three columns. Every control has one home in it and never moves.
3. **Always say where you are.** The sidebar marks the folder that is listed. The list header names its path. The toolbar shows the path of the open note. A search says what it searched and how much it found.
4. **Groups, not more boxes.** Headers and space make the structure. Cards stay, but quiet.
5. **Answer at once, move with a reason.** A press and a selection show with no animation. Motion is short (at most 260 ms) and only explains a change. The text of a note never wraps during an animation.

### 2. Three planes

| Plane | Light | Dark | Holds |
|---|---|---|---|
| Sidebar | white 0.935 | white 0.115 | folders, projects, the foot with Trash and Settings |
| List | white 0.955 | white 0.135 | the list toolbar, the search field, groups, quiet cards |
| Page | white 1.0 | white 0.19 | the note or the file; also popovers and floating things |

A card in the list has a faint fill (black 4 % in light, white 6 % in dark), not white. The planes are flat from top to bottom. The change of tone marks the edge between columns: no divider line, no clip shape, no gap. All fills are plain colours: no blur and no material for now.

### 3. One toolbar line, 44 pt

The toolbar is the title bar of the window. The window buttons sit inside it.

- **Window controls**: the window buttons, then the folders button and the list button. These two always sit at the same two places. The toolbar of the first visible column starts after them.
- **List column**: the path and the title of the listed folder, the count, Sort, New Note. In a search: "Results", the count and Done.
- **Page column**: Back and Forward, the path of the open note, then two groups of buttons, view (Find, Headings, Full Width) and note (Links here, Versions, Export, Ask Claude), then the saved state.

Nothing in the toolbar depends on the text of the note.

### 4. Always say where you are

| Fact | Where the user sees it | Rule |
|---|---|---|
| The folder whose notes are listed | The pill in the sidebar; the path and the title in the list toolbar | Always the same folder in both |
| The open note or file | The selected row in the list, when it is in the listed folder; the path in the page toolbar, always | The path is never hidden. When it is long, the middle folds into "…" |
| The folder of the open note, when it is not the listed one | A small dot on that folder in the sidebar | When the dot and the pill would be on the same row, only the pill shows |
| A search | The list toolbar says "Results"; the field names the scope; two chips switch it; the count is next to them | The sidebar does not change while a search is active |

The dot is not a second selection. `STATUS.md` decision 224 refused a second selection, and that still holds: the pill is the only selection.

### 5. Groups

- **Sidebar**: All notes; **Folders** with a "+" in the header; **Projects** with a "+"; a fixed foot with Trash, Settings and the update row.
- **List**: Folders (sub-folders as compact rows), Pinned, then days when the sort is by date (Today, Yesterday, This week, Earlier), then Files (compact rows).
- **Search results**: one group per folder path, then Files.
- **Settings**: named groups; two tabs, General and Shortcuts.
- **Format bar, toolbar, menus**: groups by space or by sub-menu, not by borders.

### 6. Motion

| Motion | Value | Use |
|---|---|---|
| press | none | press, selection, toggles: they show in the same frame |
| hover | in: none; out: ease out, 120 ms | hover fills, hover buttons |
| reveal | 180 ms, no bounce | a row comes or goes, a banner, a toast, a confirmation, a change of the list order |
| layout | 260 ms | a column shows or hides, Full Width |

Animate opacity and offset, not sizes, wherever the text of a note is inside. One motion at a time per region. With Reduce Motion on, reveal and layout become a 120 ms fade.

### 7. Tokens and shared blocks

Every size, radius, font, colour, fill, shadow and motion has a name in `SlateUI`. Every repeated piece (icon button, row, section header, toolbar, banner, confirmation, chip, empty state, popover frame, key hint, field) is one shared block. `SlateEditor` cannot import `SlateUI`, so it keeps one `EditorMetrics` with the same numbers. The tables are in `docs/ui-redesign-plan.md`, appendix A and B, until the foundation phase moves them into `UX.md` section 3 and the `ui-components` skill.

### 8. What changes, screen by screen

| Screen | Now (`UX.md` revision 2) | New |
|---|---|---|
| Window | Three header zones at three heights; a 32 pt strip with only the window buttons | One 44 pt toolbar line that is the title bar. Three planes. Columns hide and show by offset; the text wraps once, at the end. A thin line on hover marks the edge that resizes a column |
| Narrow window | The minimum is 820 pt; the columns need 868 pt, so the window cuts them | The minimum stays 820 pt. Under 900 pt the sidebar hides by itself and comes back when there is room |
| Sidebar | "Folders" in the window bar with the gear; a grey "New folder" button at the bottom; Trash at the end of the scrolling list; the count includes sub-folders | Groups with one header style; "+" in the Folders header; a straight icon column; a fixed foot with Trash, Settings and a quiet update row; a dot on the folder of the open note; the count is the notes directly in the folder |
| Note list | Sub-folders, notes and files as the same white card; a relative date ("10 min. ago"); a 10 pt date and an 11 pt preview; a question that makes the card grow | Groups with headers; quiet cards; sub-folders and files as compact rows; the time for today, the weekday for this week, the date for older notes; preview 12 pt, date 11 pt; the question takes the place of the trailing part and the height stays; rows move when you pin, sort, move or trash |
| List header | The folder name, a bare sort image, a round "+", a bare chevron to the parent | The path above the title, each part a link; the count; Sort; New Note; all with the shared button |
| Search | Results replace the cards under the old header; "Search all notes" moves the sidebar; one Esc clears everything | The header becomes "Results" with the count and Done. The field names the scope; two chips switch it. The scope does not move the sidebar. Results are grouped by folder path, and matched words have a tinted background. ↑ and ↓ walk the results from the field, Enter opens. The first Esc leaves the field and keeps the results; the second clears |
| Page (note) | The title shares its row with up to seven buttons; "Saved" blinks in the corner; a format bar with a border and a shadow; three banner copies | The buttons move to the toolbar in two groups. The title stands alone, at 28 pt. One meta line under it: status, ticket, branch, links here, edited, extra header lines. A flat format bar. One banner block. The saved state has a fixed, quiet place: nothing when saved, "Saving…" after one second, a clear orange banner when a save fails |
| File in the window | Its own header style; text from edge to edge | The same toolbar, title and meta line as a note; the same side margins; "Preview only" is easy to read |
| Text blocks | The editor's own radii, fonts and shadows; busy table edges; callouts that touch | `EditorMetrics` with the token values; one handle group at a time on a table and a fade on a cut edge; a 6 pt gap between callouts; a placeholder with the last height while a diagram is drawn; a missing file stands out |
| Quick note | "⏎ Save" looks like a label; the keys are in a hover hint; the panel just goes away | A real Save button; a quiet key line; "Saved to Drafts" in the panel before it fades; "Draft kept" when it opens again with text |
| Settings | A split view with a sidebar for two pages; groups without titles | Two tabs, General and Shortcuts; named groups; Trash in its own group; captions under their rows |
| Popovers | Six popovers with their own padding and titles | One popover frame; the shared rows, confirmations and empty states |
| Menus and words | Mixed case; "Show or Hide the Folders"; a Format menu with 25 items; the Note menu lacks commands that the card menu has | Title Case for commands, sentence case for sentences, the British spelling ("Colour") everywhere. A menu item says the state ("Hide Folders"). Format has sub-menus. The Note menu and the card menu come from one list |
| Toast | Bottom centre of the window, one line | Bottom centre of the page, two lines, a role icon, a thin time line for Undo |
| Keyboard | Rows are not focusable | Tab goes sidebar → list → title → text. Arrows move in the sidebar and the list. The focus is visible. The active column shows the accent selection; the other column shows a grey one |
| Esc | Clears the search; with no search it jumps to the parent folder | Esc only closes what is open: a hint, a menu, a question, the search field, then the search. It never changes the folder |
| A place per note | A note opens at its top | The scroll position and the caret of each note come back. They live in the app settings, not in the note file |
| Calm page (a trial) | The header and the bars always show | When the text is scrolled, the title folds into the toolbar and the meta line goes away. After two seconds of typing the toolbar buttons and the format bar fade to 40 %; a move of the pointer brings them back. The owner decides after the trial whether it stays |
| Previews and search excerpts (later) | They show Markdown marks (`## Overview`, `[[link]]`, table pipes) | Plain text with a separator between blocks. This changes the index, so it comes with its own ADR |

### 9. What stays from `UX.md` revision 2

Native but soft. Two visible concepts, Folders and Notes. One obvious action per place. Formatting by buttons and shortcuts, never by syntax. Keyboard first, mouse complete. No modal dialogs. Plain words. Empty states help. Forgiving: autosave, Undo, Trash, versions. Rounded shapes, cards, and no divider lines between columns. The sizes of the text styles inside a note (body 15 pt). The accent is the system accent colour; `UX.md` says so from now on, in place of "one warm accent colour". The eight folder colours. Every feature, every shortcut and the storage format.

### 10. The owner's answers (2026-12-05)

| # | Question | Answer |
|---|---|---|
| 1 | Quiet cards and three planes | Yes |
| 2 | Note buttons in the toolbar line; a fixed place for the saved state | Yes |
| 3 | Search: the scope does not move the sidebar, the first Esc keeps the results, ↑ and ↓ walk the results from the field | Yes |
| 4 | The number next to a folder | Only the notes directly in the folder |
| 5 | Groups (Pinned, Today, Yesterday, This week, Earlier) and the new date forms in the list | Yes |
| 6 | Keyboard walk with a visible focus | Yes |
| 7 | A place per note | Yes |
| 8 | A translucent sidebar | Solid colours now. A material is a question for the later smoothness work |
| 9 | Parked features (last notes in the menu bar menu, a quick switcher, a headings rail) | Not now |
| 10 | Narrow windows | Keep 820 pt; under 900 pt the sidebar hides by itself |
| 11 | Settings | Two tabs, General and Shortcuts |
| 12 | Calm page | Yes, as a trial |
| 13 | Words | Title Case for commands, sentence case for sentences, the British spelling |
| 14 | The accent | Keep the system accent; change `UX.md` |
| 15 | Dead menu commands (`FAULT-1`, `FAULT-2`) | A separate fix on `main`, on its own `fix/` branch, on the owner's command. Not part of this plan |
| 16 | Markdown marks in previews and search excerpts | Later, as its own phase that changes the index |

### 11. Prohibitions

- No heavy work on the main thread: no parsing, no file reads, no Markdown reading or writing, no search, no processes.
- A view `body` does not map, sort, filter or build a large model. A store rebuilds a model only when its inputs change.
- No shadow inside the window. Only popovers, toasts, the quick note field and the editor's floating cards have one, and all use the same recipe.
- No animation on press and on selection.
- No animation of a size that makes the text of a note wrap on every frame.
- No hover that changes the layout. Hover shows actions with opacity.
- No blur and no material. No gradients, no custom fonts.
- No new modal dialog, alert or sheet.
- No parked feature in the UI (ADR 0007). No new feature that the table in point 8 does not name.
- No Markdown marks on screen (ADR 0008).
- No size, radius, font, colour, opacity or duration typed by hand in a view, once the tokens exist.
- No second copy of a shared block. A new shared piece goes to `SlateUI` once.
- No change of the storage format. The one exception is the later phase for previews, with its own ADR.
- No new package and no new bundled library.
- No code copied from the experiment branch. The experiment is read as a sample; the work is done again on `main`, with tests.

### 12. Smoothness

The owner set a first rule on 2026-12-05 (a 16 ms gate, measured with a bench switch in the Debug build against a baseline) and replaced it the same day. The rule that holds:

- The goal is an app that answers at once, built with good practice. It is not top performance.
- About 16 ms of main-thread time for a key press and for a scroll step, on a big note and a long list, is a **guide, not a gate**. A phase does not wait for bench numbers and does not fail on them.
- A phase must not make a screen clearly slower than it is on the commit where its branch starts.
- A phase may fix a known hot spot only when it already changes that code.

Good practice is the responsiveness rule of `CLAUDE.md` and `.claude/rules/presentation.md`, made concrete by the smoothness research of the experiment:

- **No heavy work on the main thread**: no parsing, no file reads, no Markdown reading or writing, no search, no picture decode, no processes.
- **A view `body` reads, it does not compute.** No `filter`, `sorted` or `map` over all notes or all folders in a `body`, or in a computed property that a `body` reads. The store keeps the ready list and changes it only when its inputs change.
- **One row, one model.** A row gets an `Equatable` model and ids, not closures made in the parent `body`. Selecting a note redraws two rows, not the list. Formatters are shared, never made per row.
- **Work grows with what is on screen**, not with the notes folder or the note.
- **Lists are lazy.** AppKit or TextKit 2 where SwiftUI cannot keep up.
- **An `async` function is not off the main thread by itself.** The package uses `NonisolatedNonsendingByDefault`: a use case or a struct port runs on the actor of its caller, and the stores are on the main actor. Work on a whole note or on all notes belongs in an actor or in a `@concurrent` function.

How a phase checks this, without a bench:

1. It reads its own diff against the list above and says in its report what it checked.
2. Where it adds a stored model, a test proves that the model is not rebuilt when nothing it depends on changed. Tests check structure, not time.
3. The performance tests that exist (`RichTextPerformanceTests`, `IndexPerformanceTests`) are not slower than on its start commit when the phase touches their area.
4. The owner's manual check on the Release build asks one question: is the screen at least as quick as before?

What is known about `main` today (commit `f0144ee`; Debug builds on a fast Mac, 11,003 notes in 207 folders, a note of 5,000 lines and 146 KB; the Release build is faster by a factor that was not measured):

| Action | Main-thread time | Under about 16 ms? |
|---|---|---|
| A key press in the long note | 1.4 to 1.5 ms median, 5.1 ms worst | Yes |
| The pause after typing in the long note: the whole note is written to Markdown | 127 ms | No |
| Opening the long note | 280 to 350 ms; reading the Markdown alone is 113 ms | No |
| One redraw of the sidebar: it counts the notes of every folder again | 417 ms | No |
| One read of the visible list: filter and sort all notes | 4.8 ms sorted by date, 70 ms sorted by title, at least twice per selection change | No for the title sort |
| A search key press: the title matches | 8.8 ms; the index search runs off the main thread in 57 to 100 ms | Close |
| A scroll step, a selection in a long note, a window resize, Full Width, the column animations | not measured | unknown |

These redraws of the list and the sidebar happen on every selection change, after every save and after every file change on disk. Three causes are behind most of it: views compute over all notes in `body`; one small change reloads everything; the editor and the save work on the whole note on the main thread. The plan lets the phases that rewrite the list, the sidebar and the window frame remove the first cause in their own code. The other two are later work.

Deep tuning and the bench switch are later work, after the new UI is in. The research (`git show experiment/ui-ux:docs/experiments/ui-ux/perf.md`) is the input for it: ten tuning packages with gain, cost and risk, the design of the bench switch, the sample folder, and eight open questions for the owner. `docs/ui-redesign-plan.md` section 3.2 has the short form. That work starts with a baseline run on the `main` of its day and tunes against it.

### 13. The Debug build

- The Debug build gets its own bundle id, `local.slate.app.debug`. The Release build keeps `local.slate.app`.
- So a Debug run has its own settings. It never opens the owner's notes folder by itself and never changes the owner's settings.
- A build that is not the installed app does not check for updates, sets no global shortcut by default, does not take the `slate://` links or the Services entry of the installed Slate, and keeps its index, journal and versions in its own support folder.
- The `slate` command and `slate mcp` keep reading the settings of the installed app.
- Manual checks stay on the Release build (`Scripts/install.sh`).
- App runs for pictures use one more bundle id and a home folder of their own, so they touch neither the installed Slate nor a Debug run.

### 14. How the work runs

The plan has 16 phases in 8 waves. Each phase is one feature for `main`: one branch, one squashed commit, with tests, pictures before and after, and updated documents. A wave holds phases that share no file, and only one phase of a wave may change the shared wiring files. The orchestrator squashes each phase into `main`, pushes, and adds one line to the step log below. No phase starts without the owner's command.

## Consequences

- `UX.md` changes phase by phase. The foundation phase marks it as revision 3 in progress; the last phase reads it once more as a whole.
- Old shared blocks and the old `Theme` names live next to the new ones until the last phase removes them. During that time a screen that no phase has touched yet looks as before.
- Between two waves `main` is always a complete app. A phase never takes away something a user needs before the phase that brings it back in a new place.
- `STATUS.md` decision 100 changes: the folder count is the direct count. Decision 189 and ADR 0016 point 8 change: Esc does not jump to the parent folder. Decision 195 changes: the file header block is closed by default. Decision 227 changes: Full Width moves the margins in 260 ms and the text wraps once. Decisions 32, 81, 160 and 175 describe places and sizes that move into the toolbar line.
- A Debug build asks for a notes folder at its first run and has its own permissions (screen recording, accessibility) in System Settings.
- No phase measures actions in the running app. The numbers in point 12 come from tests and from single functions. If a screen feels slower after a phase, the owner's manual check is the place where it shows, and the fix is its own change.
- Opening a long note, the pause after typing in it, and the reload of all notes after one save stay as slow as they are today until the later tuning work.

## Alternatives rejected

- Merge the experiment branch: it has no tests, and it was made to be thrown away.
- One large commit for the whole new UI: `main` is released on every push (ADR 0023), so each step must be a complete app.
- A bench gate in every phase: the owner chose good practice now and measurement later.
- A translucent sidebar now: it costs blending and needs measurement first.

## Step log

The orchestrator adds one line per squashed phase: the date, the phase, the commit, one sentence.


- 2026-12-06, P0 tools, `2032034`: the Debug build is "Slate Debug" (`local.slate.app.debug`) and cannot touch the installed Slate; scripts write a sample notes folder and take pictures of an isolated copy.
- 2026-12-06, P1 foundation, this commit: the tokens and the shared blocks are in `SlateUI`, 14 unused blocks are gone, and a selection shows at once; the screens look the same.
- 2026-12-06, P4 richtext, this commit: the controls inside the text (callouts, tables, diagrams, images, file cards, link popovers) use the new metrics and colours; callouts have round corners and a gap, a wide table fades at the column edge, a diagram keeps its height while it draws.
- 2026-12-06, P2 shell, this commit: three planes, one 44 pt line of controls with the window buttons in it, columns that slide and wrap the note once, the folders hide by themselves under 900 pt, and the toast sits at the bottom of the page with a role icon.
- 2026-12-06, P9 place, this commit: each note opens where it was left, with its caret and its first line on screen; a search hit, a heading link, a new note and a slate:// link still win.
- 2026-12-06, P3 popovers, this commit: the six popovers share one frame, shared rows and a quiet empty state; Clear History asks in a red banner; a popover grows with rows that arrive after it opens.
- 2026-12-06, P6 list, this commit: the list is in groups with quiet cards and plain dates, a folder counts only its own notes, cards move to their new place, and a click no longer sorts the list again.
- 2026-12-06, P5 sidebar, this commit: the sidebar has groups with a "+" in each header, one straight icon column, a fixed foot with Trash and Settings, and a dot on the folder of the open note.
- 2026-12-06, P7 search, this commit: the list toolbar says where you are; search is a mode of the list with its scope, a count and Done, results in groups by path, and the keys walk and open the results.
- 2026-12-06, P8 editor, this commit: the note buttons live in the page toolbar in two groups, the title stands alone at 28 pt with a meta line under it, the format bar is a flat strip that folds to fit the narrowest page, and a save shows nothing unless it is slow or fails.
- 2026-12-06, P10 keys, this commit: Tab walks the columns and the arrows walk the sidebar and the list with a visible focus; a real click and a drag on a row work again, and every row has an accessibility press.
- 2026-12-06, P11 calm (trial), this commit: the header lies over the text, folds on scroll and leaves a small title in the toolbar; the toolbar and the format bar fade while you type; a heading jump and a restored place land under the header.
- 2026-12-06, P12 windows, this commit: the quick note shows where it saved and keeps its draft after a failed save, Settings has the tabs General and Shortcuts, and the first launch window uses the new blocks.
- 2026-12-06, P13 previews, this commit: card previews and search excerpts are plain text without Markdown marks (ADR 0032); the index is rebuilt once.
- 2026-12-06, P14 menus, this commit: one list of note commands for the Note menu and the card menu, live titles, grey commands with no note, Format sub-menus, the same words everywhere, and the main menu is built again only when it was lost.
- 2026-12-06, P15 cleanup, this commit: the old blocks and Theme names are gone, check-layers.sh keeps the views on tokens and blocks, UX.md is revision 3, and the final pictures match P14. The new UI is built.
- 2026-12-06, after P15, this commit: the path above the list title is removed by the owner's word, because it was always cut short (STATUS decision 246).
