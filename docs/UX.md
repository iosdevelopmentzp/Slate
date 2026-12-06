# UX rule book (revision 3 in progress)

> Revision 3 is in progress (ADR 0031, `docs/ui-redesign-plan.md`). The sections change phase by phase, as each phase of the plan reaches `main`. A section that no phase has changed yet still describes revision 2 (2026-10-16), and so does the screen. Section 3 already has the tokens of revision 3.

The owner's requirement: **a high-quality interface that is simple to understand, friendly and soft, not strict.** The first build looked austere: thin dividers, dense rows, chips everywhere, Markdown marks in the text. This revision turns the requirement into rules an agent can check. Every screen, row, banner and setting is compared with it before a milestone is called done.

Reference points: Apple Notes (list and editor, calm), Bear (warm, rounded, one accent), Things 3 (keyboard, quick entry, soft cards). Slate copies their restraint and their softness.

---

## 1. Principles

1. **Native, but soft.** Standard AppKit and SwiftUI controls, the system font, SF Symbols, system colours, light and dark. On top of that: rounded corners everywhere (section 3), cards instead of dividers, generous spacing, the system accent colour (the one the user picks in System Settings), tinted folder icons. No custom fonts, no gradients, no custom window chrome.
2. **Two visible concepts.** Folders and Notes. Plus search, pin and Trash. Nothing else appears in the app in v1 (ADR 0007).
3. **One obvious action per place.** The sidebar has New Folder (the "+" in its Folders header), the list has "New note", the editor has the text and the format bar, the quick note field has Enter. Secondary actions appear on hover or in a right-click menu.
4. **Formatting by buttons and shortcuts, never by syntax.** The text on screen is formatted text (ADR 0008). A user who never learns a shortcut can do everything with the format bar.
5. **Keyboard first, mouse complete.** Every action has a shortcut and a menu entry, and every action can also be done with the mouse.
6. **No modal dialogs.** No alerts, no sheets. Destructive actions confirm inline (the question with Cancel and the red action, `BlockConfirm`) and show a toast with Undo for five seconds.
7. **Instant.** A click or a keystroke shows its result at once; longer work runs in the background with a small indicator and never blocks typing.
8. **Plain words.** Short, common words (section 7). No internal terms.
9. **Empty states help.** One friendly sentence and the one action that fills the screen.
10. **Forgiving.** Autosave, Undo everywhere, a Trash, versions. Never "Are you sure?".

## 2. Layout

Slate is one normal window with three columns (ADR 0016). One 44 pt line of controls runs across the top and is the title bar: the window buttons sit inside it, then the folders button and the list button, then the toolbar of each column (ADR 0031). It has a Dock icon and a menu bar icon. The close button and `⌘W` hide the window and give the focus back to the previous app; the Dock icon, a left click on the menu bar icon or `⌥⌘N` shows it again on the desktop you are on, with the same folder and note. When the window is already in front, the menu bar icon and `⌥⌘N` hide it. The window remembers its frame, and at launch it is open or hidden as it was when Slate quit.

```
┌───────────────────────────────────────────────────────────────────────────────┐
│ ● ● ● ▯ ▥        │ Notes 12 notes    ⇅  ▤  ✎     │ ‹ ›  📁 Work › iOS     Saved│  one 44 pt line
│   All notes   59 │ ( Search in Notes      ⌘F )    │                            │
│ Folders        + │ ┌────────────────────────────┐ │  Title                     │
│   📁 Notes    12 │ │ Title            2 min     │ │  ─ format bar ─────────    │
│   📁 Ideas   • 4 │ │ preview preview preview…   │ │                            │
│ › 📁 Work      9 │ └────────────────────────────┘ │  Body text, formatted.     │
│ Projects       + │ ┌────────────────────────────┐ │  • a list                  │
│ ⌄ 📦 MyApp     6 │ │ Title            Yesterday │ │  ☐ a checklist item        │
│ (scrolls)        │ │ preview…                   │ │                            │
│   🗑 Trash     ⚙ │ └────────────────────────────┘ │       ( ✓ Link copied )    │
└───────────────────────────────────────────────────────────────────────────────┘
  sidebar plane      list plane                       page
```

- Default 1040 × 680, minimum 820 × 520. Sidebar 220 pt (draggable 180 to 300, double-click for 220; a folder name that does not fit shows in full in a hint), list 320 pt (draggable 260 to 420, double-click for 320), page the rest. The edge after the sidebar and after the list shows a thin line when the pointer is on it and has the column cursor; the width is saved when the drag ends. **Window controls**: after the window buttons sit the folders button (`sidebar.left`, `⌘0`) and the list button (`rectangle.split.3x1`, `⌥⌘0`), always at the same two places; both choices are remembered. The toolbar of the first visible column starts after them. A column shows and hides by sliding (260 ms); the text of the note wraps once, at the end. Under 900 pt the sidebar hides by itself and comes back when the window is 900 pt or wider; a sidebar you hid stays hidden, and `⌘0` shows it in a narrow window too. Picking a folder, `⌘1`…`⌘9` or a search of all notes shows the list again. A double click on an empty part of a toolbar zooms the window. The **page toolbar** starts with Back and Forward (`chevron.left`, `chevron.right`, `⌃⌘←` and `⌃⌘→`, also first in the Go menu): they walk the notes and files opened in this window, like a browser, and bring back the folder that was shown with each; a note that is gone is skipped; an arrow is dimmed when there is nowhere to go. After them sits the **path** of the open note or file: its folders as quiet buttons in secondary text, separated by small chevrons, the first with the icon and colour of its top folder (a note at the top of the notes folder shows "Notes folder"). A click on a folder shows it in the list: the search closes, the list shows again, the tree in the sidebar opens down to the folder and scrolls to it, and the list scrolls to the note, which stays open. The hint names the whole folder path. Right click: Show in Finder, Copy Path, Copy Link. The path gets the width the right part of the toolbar leaves; when it is too long, the middle folders fold into "…", a menu of them. Go → Show in Folder (`⌥⌘R`) does the same for the folder of the open note. The right part of the page toolbar holds the buttons of the open note in two groups, 24 pt each with 4 pt between them and 12 pt between the groups: the **view group** (Find in Note `text.magnifyingglass`, Headings `list.bullet.indent`, Full Width `arrow.left.and.right`, accent while on) and the **note group** (Links here `link`, its hint counts the notes; Versions `clock.arrow.circlepath`; Export `square.and.arrow.up`, a menu; Ask Claude `sparkles`, a menu), then the saved state. A fixed rule of width keeps a path of at least 160 pt: on a page under 460 pt the note group folds into one "…" menu (Links Here, Versions, Export ▸, Ask Claude ▸), under 364 pt both groups do; a popover of a folded button opens from that menu. For a file the right part holds "Preview only" (a blue chip, when Slate cannot change the file), Quick Look, Open, Show in Finder and Versions.
- **Sidebar** (ADR 0031, phase `P5`): the row **All notes** with the count of every note; the group **Folders**; the group **Projects**; then a fixed **foot** that never scrolls. A group starts with a quiet header (`BlockSectionHeader`, 11 pt semibold, third text colour) and a "+" at its right end. Every row is a `BlockRow` of 30 pt: a 20 × 24 pt slot for the arrow, then the icon in one 18 pt column (All notes, Trash, the update row and a name field too, so every icon sits in one straight line), the name, and the count in 11 pt secondary text: the notes directly in the folder, the same number the list shows (ADR 0031). A folder shows its icon in the folder's colour (`folder.fill` by default); sub-folders (ADR 0011) sit under their folder as a tree, indented 16 pt per level, with an outline folder icon in the colour of their top-level folder; the arrow of a folder with sub-folders shows or hides them (remembered), and the rows come and go with the reveal motion. Selection is the accent fill of the row, at once. Hover is a faint fill. **The open note**: when the folder that holds the open note or file is not the selected folder, it shows a small accent dot before its count; when that folder is inside a closed folder, the nearest visible parent shows the dot; on the selected row only the selection shows. The dot is not a second selection (decision 224). **New folder**: the "+" in the Folders header (`⇧⌘N`) opens the name field right under the header, with the name selected; the sidebar scrolls to it. The "+" in the Projects header is a menu: New Project, Import Folder… (a folder dropped from Finder on the Projects header is imported too); the field of a new project opens under that header. Right click on a folder: New Folder Inside, Rename, Colour (eight dots), Icon, Move Up, Move Down, Show in Finder, Copy Path, Copy Link, Delete Folder…. Delete Folder… turns the row itself into the question with Cancel and a red Delete (`BlockConfirm`): "Delete “Ideas”?" in a wide sidebar, "Delete?" at the default width, only the two buttons at the narrowest; the hint has the whole sentence, "Delete “Ideas”? Its 4 notes move to Notes."; the row keeps its height and nothing below moves; Esc or five seconds cancel. Double click renames inline. Drag a note onto a folder to move it. Drag a folder onto another folder to move it inside; drop it on the Folders header or on the toolbar of the sidebar to make it a top-level folder. A drop target shows the drop fill and an accent outline, never the look of the selection. The toast has Undo. The folder for quick notes and projects stay at the top level. **Projects** (ADR 0014): the project rows with the `shippingbox.fill` icon, the same tree and the same menu. With no project, one line of secondary text explains what a project is. The menu of a top-level folder ends with Make a Project; the menu of a project ends with Link Repository… (or Change Repository…) and Make a Folder. Move Up and Move Down stay inside the group. A project's menu starts with **New Task**: an inline field under the project ("ABC-123 Task title"); Enter makes the task folder and its note and opens both. In the list of a project, task folders show a filled check icon and a status pill (To do grey, In progress blue, In review orange, Done green, Dropped secondary) and are sorted in progress, in review, to do, done, dropped. The editor of a task note in a project shows one line under the title: the status pill as a menu with the five statuses, the ticket and the branch (click copies). **Foot**: the update row when there is one, then the Trash row and the Settings button (`gearshape`, `⌘,`). The update row is a quiet row: an accent dot and "Update available · 3 changes" (a click shows the changes and Update Now), a small spinner and "Building · 1:23" while an update runs (only then does it change every second), or an orange triangle and "Update failed".
- **List**: the list toolbar holds, for a sub-folder, its path above the title ("Work › Meetings" in `secondary`, each part a link that shows that folder); the title (`columnTitle`, 17 pt semibold) with the count of its notes next to it ("4 notes", `meta`); then Sort (`arrow.up.arrow.down`, a `BlockIconMenu`: Date Edited, Date Created, Title; one choice for every list, remembered; pinned notes stay first; not in the Trash), Changes (`list.bullet.clipboard`, the changes of the folder) and New Note (`square.and.pencil`, `⌘N`), all shared icon buttons. Under it the search field (section 4). **Search is a mode of the list**: while a search is active the toolbar shows "Results", the count ("9 results") and Done, which ends the search and leaves the list where it was. Two chips under the field switch the scope: the listed folder and All notes; the scope belongs to the search, so the sidebar, the listed folder and Done stay where the search began. Results are grouped by folder path ("Work › Meetings › Weekly", with the count; "Notes folder" for notes at the top), in the order of their best hit, then **Files** with the same picture as in the list. Every result has one height: the title with the date, and one line of the matched text; the matched words have a yellow tint (`matchFill`), also in the title of a note found by its title. When the index stops at 100, "First 100 notes shown" is the last line. A click opens a result and keeps the search; the path in the page toolbar and the dot in the sidebar say where the note lives. Then the list in **groups**, each under a quiet header (`BlockSectionHeader`, sentence case, third text colour, 16 pt above a group): **Folders** (the sub-folders, with their count), **Pinned**, then the days when the sort is by date (**Today**, **Yesterday**, **This week** for the six days before today, **Earlier**; the date is the one the list sorts by), or **Notes** when the sort is by title, then **Files** (with their count). An empty group does not show. A list of only notes, sorted by title, with nothing pinned, shows no header. **Note cards** (section 3, card rows): 12 pt padding, 10 pt radius, 6 pt gap, the `cardFill` tint on the list plane, the selection fill when selected, the hover fill over it on hover (never weaker). Card content: the title (one line, `rowTitle`), the date on the right (`meta`, secondary), and the preview in up to two lines (`secondary`); a note with no preview text has no second line. The date has one of three forms: the time for today ("14:24"), the weekday for the six days before ("Friday"), the date for older notes ("29 Nov", with the year when it is another year). It changes only when the day changes. On hover the date gives its place to a "…" button with: Pin, Move to ▸, Duplicate, Show in Finder, Copy Path, Copy Link, Move to Trash. The same in the right-click menu. The menu and its Move to targets are built when it opens. A card dragged out of Slate (into a terminal, an agent window, Finder) carries the note's file (ADR 0010). Sub-folders are compact rows (36 pt, 8 pt radius, the `cardFill` tint): the folder icon in the folder colour, the name, the count; a click opens the sub-folder, a note card dropped on the row moves the note there. In a project, a task folder shows its status as the colour of its check icon and a short status tag, with no count. The list of a folder shows only the notes directly in it. Inside a sub-folder the path in the toolbar goes to the parents. Pin, sort, move, Trash, restore and a new note move the cards to their new place in 180 ms (`TokenMotion.reveal`); a change of folder and a selection do not move anything. The **Files** group (ADR 0014) holds every other file directly in the folder, as compact rows: a 24 pt icon or image thumbnail (made off the main thread at that size), the name, and the size and the date on the right. A click selects the file and shows it in the right column instead of a note (ADR 0020), in the page pattern of a note: the buttons in the page toolbar (section 2, page toolbar), then the icon and the name in the title style (28 pt bold) with "size · Edited …" under it in secondary text; under it a text file as plain monospaced text in the text column and side margins of a note that saves as you type, every other file as a Quick Look preview over the width of the page with the card radius. Double click opens Quick Look; on hover the size and date give their place to "…" with Quick Look, Open, Show in Finder, Save to Downloads, Copy Path, Versions…, Rename, Move to Trash (to the macOS Trash, with Undo in a toast). A row dragged out carries the file. Files dropped from Finder on the list are copied into the open folder; the list shows the drop tint while they hover.
- **Editor**: the title alone in its row, as a large field (`TokenFont.pageTitle`, 28 pt bold, up to two lines, no border, placeholder "Title"; `⌥`-click copies the file path). Under it **one meta line** in `secondary`, parts split by a quiet "·": for a task note in a project the status menu (a chip; the menu has the five statuses with a check mark), the ticket and the branch (click copies); "3 links here" when other notes link here (opens the Links here popover, the same as the toolbar button); "Edited 14:24" (the date in the form of the list); and "2 extra header lines" when the file header has lines Slate does not show (a header it cannot read, `STORAGE-FORMAT.md` 2.1, or unknown keys). That part opens and closes the header lines: monospaced secondary text on the card fill, selectable, read-only; they are closed when a note opens. The buttons of the note are in the page toolbar (above). Find in Note (`⌥⌘F`: the find bar over the text, with every match marked, ⌘G and ⇧⌘G for the next and previous match, and Replace); Headings (`⇧⌘O`: a menu of the headings, indented by level, the current section ticked); Export with Export as PDF and Export as HTML (the file goes to Downloads and shows in Finder); Versions; Links here (a popover lists the notes with the line around each link; a click opens the note); Ask Claude (section 4). Under the meta line the **Ask Claude card** when there is one, then the **format bar** (section 4), then the text with 24 pt side padding and a maximum text width of 720 pt centred when the column is wider. **Full Width** (View menu, `⇧⌘0`, or the toolbar button) lets the open note use the whole column: the banner, the title, the meta line, the Ask Claude card, the format bar and the text, with the same side padding and no width limit. The margins slide in 260 ms (`TokenMotion.layout`) while the text keeps its width; the text wraps once, at the end. Slate remembers it per note, outside the file; other notes stay at 720 pt. A heading shows a small arrow on its left on hover; a click collapses the text under it up to the next heading of the same or a higher level, and the arrow then stays, pointing right. Collapsing changes only the view, never the file; Slate remembers it per note. A note opens where you left it: the same first line on screen and the caret where it was, for the newest 500 notes, outside the file (a rename or a move keeps it). The place is saved when another note opens, when the window hides and on quit, and comes back with one scroll. A search result, a link to a heading, a new note and a `slate://` link go to their own target instead (a `slate://` link to the top). A note opened from search shows every search word marked in yellow until the next edit, Esc or another note. Under the editor nothing: no footer, no chips. **Saved state**: at the right end of the page toolbar, nothing while the note is saved, "Saving…" in `meta` only when a save takes more than one second; a save that fails is a banner (section 4). **One banner** at a time sits under the toolbar, at the top of the text column (section 4).
- **Quick note field** (`⌃⌥Space`): 520 pt wide, 14 pt radius, a soft shadow, the text at 15 pt, a bottom row with the folder menu on the left and "⏎ Save" on the right. Enter saves, `⌘Enter` saves and opens, `⇧Enter` is a new line, Esc closes and keeps the draft.
- **Settings**: one window, two pages in a sidebar, General (notes folder with Choose…, Open at login, Appearance, Text size, Back up to: a git address and "Back up now", Trash days, AI access: one switch per folder that agents may change, "Allow agents to create notes", "Allow agents to move notes to the Trash", and the line `claude mcp add -s user slate -- slate mcp` with a Copy button) and Shortcuts (three recorders: Open Slate, Quick note, New note). A "Check-up" box at the bottom of General with three one-line checks (notes folder, versions, search) and "Rebuild search".
- **First launch**: one small rounded window, "Where should Slate keep your notes?", the default path, Choose…, a big accent "Start" button. After Start the window opens on the welcome note.

## 3. Tokens: spacing, type, colour, shape, motion

Every size, radius, font, colour, fill, shadow and motion has a name in `SlateUI/Tokens/` (`TokenSpacing`, `TokenLayout`, `TokenRadius`, `TokenFont`, `TokenColor`, `TokenShadow`, `TokenMotion`). A view uses the names, never a typed number. The shared blocks that use them are in the `ui-components` skill.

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
| `TokenLayout.windowControls` | 144: the window buttons (`windowButtons`, 80), two 24 pt column buttons, 4 between them and 12 after | the start of the toolbar of the first visible column |
| `TokenLayout.rowHeight` / `compactRowHeight` | 30 / 36 | sidebar rows / sub-folder and file rows in the list |
| `TokenLayout.controlSmall` / `controlRegular` | 24 / 28 | icon buttons in a toolbar / in the format bar |
| `TokenLayout.fieldHeight` | 30 | search field, name fields |
| `TokenLayout.barHeight` | 36 | format bar |
| `TokenLayout.iconColumn` | 18 | the icon slot of every row |
| `TokenLayout.textWidth` | 720 | the text column of a note |
| `TokenLayout.narrowWindow` | 900 | under this width the sidebar hides by itself |
| `TokenLayout.popoverNarrow` / `popoverRegular` / `popoverWide` | 320 / 400 / 640 | the three popover widths |

### Radii

| Token | Value | Use |
|---|---|---|
| `TokenRadius.control` | 6 | icon buttons, text buttons, fields in bars, thumbnails |
| `TokenRadius.row` | 8 | selection pills, rows, hints, callouts, menus the app draws |
| `TokenRadius.card` | 10 | note cards, banners, the file card, images, tables |
| `TokenRadius.panel` | 12 | popovers, the Ask Claude card |
| `TokenRadius.float` | 14 | the quick note field, toasts |
| capsule | | status tags and chips only |

An inner radius is the outer radius minus the padding, but not under 4 (`TokenRadius.inner(outer:padding:)`). The values 5 and 7 and every typed radius go away.

### Type

| Token | Size and weight | Use |
|---|---|---|
| `TokenFont.pageTitle` | 28 bold | the title of a note or a file |
| `TokenFont.columnTitle` | 17 semibold | the title in the list toolbar; popover titles |
| `TokenFont.body` | 13 regular | sidebar rows, menus, buttons |
| `TokenFont.rowTitle` | 13 semibold | the title of a card or a row; primary buttons |
| `TokenFont.secondary` | 12 regular | previews, the meta line, paths, captions |
| `TokenFont.meta` | 11 regular | dates, counts, key hints |
| `TokenFont.sectionHeader` | 11 semibold | group headers, third text colour, sentence case |
| `TokenFont.tag` | 10 semibold | status tags only |
| `TokenFont.mono` | 12 monospaced | paths, commands, diffs |
| `TokenFont.iconSmall` / `iconRegular` / `iconColumn` | 12 medium / 13 medium / 14 regular | icons in a 24 pt button / in a 28 pt button / in the icon column |

Nothing is under 11 pt but a tag. The text of a note keeps its styles: Title 24 bold, Heading 18 semibold, Subheading 15 semibold, Body 15 regular, Code block 13 SF Mono; body line height 1.25 and paragraph spacing 5 (lists 1.2 and 2, headings 12 before and 4 after).

### Colours, fills, shadow

| Token | Light | Dark | Use |
|---|---|---|---|
| `TokenColor.planeSidebar` | white 0.935 | white 0.115 | sidebar |
| `TokenColor.planeList` | white 0.955 | white 0.135 | list column |
| `TokenColor.page` | white 1.0 | white 0.19 | the page, popovers, floating things, fields |
| `TokenColor.cardFill` | black 4 % | white 6 % | cards and compact rows on a plane; plain buttons |
| `TokenColor.hoverFill` | black 6 % | white 8 % | hover of rows and buttons |
| `TokenColor.pressedFill` | black 10 % | white 12 % | press |
| `TokenColor.selectionFill` | accent 16 % | accent 26 % | the selected row in the active column; an active icon button |
| `TokenColor.selectionFillQuiet` | black 8 % | white 10 % | the selected row in the other column |
| `TokenColor.dropFill` and `dropStroke` | accent 20 % and accent, 1.5 pt | the same | a drop target |
| `TokenColor.matchFill` | yellow 35 % | yellow 30 % | matched words in search results |
| `TokenColor.textPrimary`, `textSecondary`, `textTertiary` | the system label colours | | text |
| `TokenColor.separator` | the system separator | | only under the toolbar when the page is scrolled, in menus, and the outline of a floating thing |
| `TokenColor.success`, `warning`, `danger`, `info`, `agent` | green, orange, red, blue, purple | | banners, tags, toasts; a banner or chip fill is the colour at 12 % (`tintFillOpacity`) |
| `TokenColor.accent` | the system accent | | selection, links, primary buttons, the focus ring (2 pt) |
| folder colours | eight system colours: red, orange, yellow, green, teal, blue, purple, pink; default blue | | folder icons |

A disabled control is drawn at 40 % (`TokenColor.disabledOpacity`). `TokenShadow.floating`: black 16 %, radius 16, y 6, with a 0.5 pt separator outline (`.floatingShadow(cornerRadius:)`). Only popovers, toasts, the quick note field and the editor's floating cards use it; nothing else inside the window has a shadow. All fills are plain colours: no blur, no material, no gradient. No hex values outside `TokenColor`.

### Motion

| Token | Value | Use |
|---|---|---|
| press | none | press, selection, toggles: they show in the same frame |
| `TokenMotion.hover(isHovered:)` | in: none; out: ease out, 120 ms | hover fills, hover buttons |
| `TokenMotion.reveal(reduceMotion:)` | 180 ms, no bounce | a row comes or goes, a banner, a toast, a confirmation, list order |
| `TokenMotion.layout(reduceMotion:)` | 260 ms | a column shows or hides, Full Width |

With Reduce Motion on, reveal and layout are a 120 ms fade (`TokenMotion.spec(_:reduceMotion:)`, `revealTransition(edge:reduceMotion:)`). Animate opacity and offset, not sizes, wherever the text of a note is inside.

### Surfaces

Three planes, flat from top to bottom: the sidebar on `planeSidebar`, the list on `planeList`, the page on `page`. The change of tone marks the edge between columns: no divider line, no clip shape, no gap. Floating things (popovers, toasts, the quick note field) use `page` and `TokenShadow.floating`.

### Card rows

A card row is a `BlockRow` with the `.card` style on the list plane: the `cardFill` tint, `TokenRadius.card`, 12 pt padding, `rowTitle` for the title, `secondary` for the second text, `meta` for a date or a count. Compact rows (sub-folders and files in the list) are 36 pt high (`TokenLayout.compactRowHeight`) with `TokenRadius.row` and the same tint. Hover adds `hoverFill`, the selection is `selectionFill`; both show at once. A hover action takes the place of the date or the detail with opacity only, so nothing moves; a question (`BlockConfirm`) takes the same place and the row keeps its height.

### Screens that no phase has moved yet

They keep the revision 2 look through the old `Theme` names, which point to the tokens with the same values (`Theme.base` is `planeList`, `Theme.surface` is `page`, `Theme.cardRadius` is `TokenRadius.card`, and so on). Until their phase: the selection pill is the accent at 14 % (light) / 22 % (dark) and shows at once, with no fade; the quick note field has `shadow(radius: 12, y: 4)`; other changes still use the old 150 ms ease (`Theme.hoverAnimation`).

Both appearances are checked in every preview.

## 4. Components

| Component | Rules |
|---|---|
| **Folder row** | `BlockRow`, 30 pt: the arrow slot (20 × 24 pt), the icon in the 18 pt column, the name, the count in 11 pt secondary text. Selected: the accent fill. Hover: a faint fill. Drop target: the drop fill and an accent outline. A small accent dot before the count marks the folder of the open note (section 2). Inline rename on double click or Rename. Delete Folder… turns the row into `BlockConfirm` (section 2) |
| **New folder** | The "+" in the Folders header of the sidebar (`⇧⌘N`); the name field (`blockField`) opens right under the header with the name selected, its icon in the icon column |
| **Note card** | As in section 2. Pinned cards come first, in the Pinned group, with no pin glyph. A purple `wand.and.stars` left of the date marks a note an agent changed since the owner last opened it; its hint says "Changed by an agent since you read it". A card never shows a type, a ticket, a tag or a status. Move to Trash puts "Move to the Trash?" with Cancel and Move in place of the date, for 5 s; Esc cancels; the card keeps its height |
| **Search field** | `BlockField` look (30 pt, page fill, radius 6, accent ring on focus), a magnifier, the placeholder names the scope ("Search in Weekly", "Search all notes"; in the Trash "Filter the Trash by title", which filters titles only), a quiet "⌘F" while empty, a clear button while it has text. A 2 pt line on its lower edge shows the reading of a large folder (with "Reading notes, N of M" under the field only then) or a running search. With the focus in the field, ↑ and ↓ walk the results (a focus ring marks the one Enter opens), Enter opens it (the first result when none is marked), Esc leaves the field and keeps the results; in the Trash Esc clears the filter |
| **Format bar** | A flat strip of 36 pt (`TokenLayout.barHeight`) on the page: no border, no shadow, no fill; groups by space (12 pt between groups, 4 pt inside). First the paragraph style menu (112 pt, the shared plain button with the current style name and a small up-down chevron): Title, Heading, Subheading, Body, Code block, with their real shortcuts and a check mark at the current one. Then 28 pt `BlockIconButton`s with a hint that names the shortcut ("Bold (⌘B)"); an active button has the accent icon on the selection fill. Text group: Bold, Italic, Strikethrough, and the colour menu (a highlighter icon with a bar in the current colour): Highlight in yellow, green, blue, pink, purple, Remove Highlight, then Text Colour in red, orange, green, blue, grey, Default Colour, each with a swatch, a check mark at the current colour and `⇧⌘E` at yellow. `⇧⌘E` highlights in yellow, and again removes it. The same two menus are in the Format menu and at the top of the right-click menu of the text and of a table cell. List group: Checklist, Bulleted list, Numbered list, Quote, Code block. Insert group: Link, Image, Attach file, Table. Last group: Divider, Screenshot, Format JSON. A fixed rule of width (`FormatBarFold`) moves groups from the end into one "…" menu when the page is narrow: first the last group, then the insert group, then the list group, then the text group (the colours become a sub-menu); the bar is one row and never measures itself. At the smallest window with the list (a 500 pt page) the text and list groups stay. Code block also works inside a code block and turns it back into paragraphs. Attach file adds any file as a link; ⌘-click the link to open it |
| **Editor text** | Formatted text, no marks. Checklist boxes are round and tick with the accent. Images are rounded (10) blocks with a thin border, 8 pt above and below. Highlights are a soft coloured background (weaker in dark mode; yellow in dark mode is a darker, warm amber under the normal text colour), text colours are lighter in dark mode (ADR 0017). Links in the accent, open on `⌘`-click. A plain `http(s)://` address in the text is a link too and stays a plain address in the file; a typed address becomes a link after a space, a tab or Return. Pasting an address on selected text links that text; pasting it with no selection inserts a link named from the address (`ABC-123` for `/browse/ABC-123`, `project !12` for a merge request, `repo #12` for a pull request or issue, `repo@abc1234` for a commit, the page title for a wiki page, the file name for a design file) or the address itself. The pointer resting on a link for 0.3 s, or a caret in a link, shows a link card under it: an icon tile, the site in semibold and the page in secondary (for a note its name and "Note in Slate", for a file its name and folder, for an email the address), then Edit, Copy, Remove. A click on the card opens the link; it tints on hover and shows the full address as a hint. The card stays while the pointer is on it and goes away when the pointer leaves the link and the card. No network: the card shows only what the address says. The link card, the link bar around it and the `[[` list share one floating look: the page colour, a 12 pt radius, a 0.5 pt outline and the floating shadow (`EditorMetrics`). The right-click menu of a link has Open, Edit, Copy, Remove. Typing `[[` opens a list of notes under the text (300 pt wide, up to 8 rows of 28 pt, the floating look, the names in line with the caret; above the line when there is no room below): notes whose name starts with the typed text first, then a word in the name, then any match; when no name matches exactly, the last row is "Link to “text”". ↑ ↓ choose, Return or Tab inserts the link, Esc closes the list, a click picks a row. `[[Note#Heading]]` opens the note with the caret on that heading; `[[#Heading]]` moves to a heading of the same note. Typing the closing `]]` by hand turns `[[Note]]` or `[[Note|text]]` into a link at once. `⌘K` opens the link window: Text and Link to (a web address or a note name, note names complete as you type), Remove Link, Cancel, Save. Pasted text whose lines start with an Xcode console prefix (date, `App[pid:thread]`) or a `log stream` prefix loses those prefixes and becomes a Log code block (inside a code block only the prefixes go). Code blocks show their language in the top-right corner ("Swift", "Plain text"); on hover a small Copy button (24 pt, `doc.on.doc`) sits left of it and copies the code with its line breaks, then shows a check for 1.2 s and the toast "Copied the code"; a click on the language opens a menu of languages, and Swift, Objective-C, JSON, YAML, Shell, Diff and Log get Xcode-like colours. Raw blocks (Markdown the editor cannot show) in monospaced on a light tinted block. Code paths (`Login/LoginView.swift:42`), ticket keys (`ABC-123`), `!123` and commit hashes are shown in the link colour with a dotted underline when Slate can open them: tickets need Settings → General → Ticket address, the others a note inside a project with a linked repository (files) or a git remote (merge requests and commits). They stay plain text in the file. The link card for them has the icon, the name ("LoginView.swift:42", "ABC-123", "!123", the short hash) and "Opens in Xcode", "Ticket", "Merge request" or "Commit", and only Copy; a click opens it. A callout (`> [!NOTE]` and the other kinds, ADR 0022) is a block tinted in its colour at 9 % with a 3 pt bar on the left, 8 pt corners, an icon and a bold title line in the same colour; an empty title shows the kind name. Two callouts that follow each other have a 6 pt gap, so five callouts in a row read as five. A file in the text is a card (card radius, the file icon, the name and the kind and size); a file that is missing has the orange warning tint, a warning icon and "File not found" in orange. A Mermaid diagram that is being drawn shows a quiet placeholder; when Slate drew the same diagram before in this session, the placeholder keeps that height, so the text below does not move. Format → Callout ▸ Note, Tip, Important, Warning, Question makes one or changes its kind. Edit → Copy for Jira and Copy for Slack (also in the right-click menu, under Copy) copy the selection, or the whole note when nothing is selected, in Jira wiki markup or as Slack text; the toast says "Copied for Jira" or "Copied for Slack" |
| **Image** | An image in the text: 10 pt radius, a thin border, at most 360 pt high. Double-click opens Quick Look. On hover a dark button (28 pt, 6 pt radius, a down arrow) sits 8 pt from the top right corner and saves a copy to Downloads; the toast says "Saved <file> to Downloads". Images smaller than 56 pt get no button. A small grip (16 pt) at the bottom right corner on hover changes the width by drag; the image keeps its aspect ratio. Right click: Quick Look, Open, Mark Up in Preview (opens the image in Preview for arrows, boxes and text; the toast says "Save in Preview, and the note shows the new image."), Show in Finder, Copy Image, Save to Downloads, Size ▸ Small (240 pt), Medium (420), Large (640), Original Size. The width is stored in the file (ADR 0013) |
| **Table** | A block in the text (ADR 0009): 8 pt radius, a thin border, the header row semibold on a tinted background, cell padding 6 × 8, body text style. A click edits a cell in place. Enter goes to the cell below, `⇧Enter` starts a new line in the cell (ADR 0012), Tab and ⇧Tab to the next and previous cell; Tab on the last cell and Enter on the last row add a row. ↑ in the header row, ↓ in the last row, ← at the start of the first cell, → at the end of the last cell and Esc leave the table. The arrows also enter a table: ↓ from the line above goes to the header row in the column under the caret, ↑ from the line below goes to the last row, → at the end of the line before goes to the first cell, ← at the start of the line after goes to the end of the last cell. ⌘B, ⌘I, ⇧⌘X and ⌘K work in a cell. Several cells can be selected: Shift-click another cell, drag across cells, press Shift with an arrow at the edge of a cell's text, or press ⌘A twice. The selection is a tinted rectangle with an accent border. On it ⌘C copies the cells (tab-separated text and a table), ⌘X cuts, ⌘V pastes a block of cells from the top left cell and adds rows and columns when needed, Delete clears, ⌘B, ⌘I and ⇧⌘X toggle the style in every cell, typing replaces the first cell, an arrow or Esc goes back to editing one cell. The right-click menu on a selection starts with Clear Cells, and Align, Delete Rows and Delete Columns act on the whole selection. Find in Note (`⌥⌘F`) also searches the cells: a match in a cell is highlighted in place, and when the find bar closes on it that cell is being edited with the match selected. Replace works in cells too. On hover a thin "+" strip at the right edge adds a column and one at the bottom adds a row. On hover the row under the pointer shows a small grip at its left edge (not the header row) and the column shows one at its top edge. A click on a grip selects the row or the column and opens the table menu; dragging a grip moves the row or the column, and an accent line shows where it goes. Near the left edge, on the line between two rows, and near the top edge, on the line between two columns, a round accent "+" shows with an accent line along the border; a click adds a row or a column there. `⌥⌘↑` and `⌥⌘↓` move the row (or the selected rows), `⌥⌘←` and `⌥⌘→` move the column; the header row stays first. Right click on a cell: Add Row Above, Add Row Below, Add Column Left, Add Column Right, Move Row Up, Move Row Down, Move Column Left, Move Column Right, Align Left, Align Center, Align Right, Copy Table as Markdown, Copy Table as Text, Convert to Text, Delete Row, Delete Column, Delete Table ("Delete this table? Yes · No" when more than one cell has text). Columns take the width of their text; when the table is wider than the note text, columns shrink but not below 120 pt (or their text width), and the rest scrolls sideways inside the table: a trackpad swipe or Shift with the mouse wheel. A thin bar under the table shows the position on hover, and the cell being edited always scrolls into view. The edge where a wide table is cut fades into the page (24 pt), on the right while more columns follow and on the left once it is scrolled. The Table button and `⌥⌘T` insert a table with a header and one row. With lines selected they turn those lines into a table instead: tabs split the columns, or `|` when every line has one, otherwise each line is one cell; the first line is the header. Convert to Text does the opposite: one line per row, a tab between the cells, images from cells on their own lines under the row. Since S7 a cell can hold images: a thumbnail 80 pt high with a 4 pt radius next to the text. Drop an image on a cell, paste it into a cell, or use the Image button or `⇧⌘S` while a cell is being edited. Double-click a thumbnail for Quick Look; Delete removes a selected thumbnail. Right click on a thumbnail adds Quick Look, Open, Show in Finder, Copy Image, Save to Downloads and Size ▸ Small (60 pt wide), Medium (120), Large (200), Default Size (80 pt high) above the other items |
| **Toast** | Bottom centre of the page column, 16 pt above the edge, at most 400 pt wide; the role icon (green tick for success, blue `i` for information, red triangle for an error), the text in up to two lines, an optional Undo button; `page` fill, 14 pt radius, the floating shadow. It comes and goes with the reveal motion. 4 s, or 5 s with Undo, and then a thin line in the role colour runs out under the text in those five seconds. A new toast replaces the old one |
| **Empty folder** | In the list, one quiet line: `square.and.pencil` and "Nothing here yet." (`BlockEmpty`, compact). The action stays on the page and in the list toolbar ("+", `⌘N`) |
| **No results** | The compact `BlockEmpty`: "No notes match.", with Search All Notes when the scope is a folder |
| **Empty editor** | When no note is selected: `BlockEmpty` with `note.text`, "Pick a note or press ⌘N." and a New Note button |
| **Inline confirmation** | `BlockConfirm`: the question in secondary text, then Cancel and the red action as two small real buttons, inside the row; the row keeps its height and nothing below moves; Esc or five seconds cancel. In the list it takes the place of the date (note card) or of the detail line (Trash). The sidebar uses it for Delete Folder…; the screens that no phase has moved yet still show "Delete? **Yes** · No" in place of the hover button |
| **Banner** | One `BlockBanner` at a time under the page toolbar, at the top of the text column: the role icon, one sentence, small shared buttons; the role colour at 12 %, card radius; it slides in and out with the reveal motion. In this order of weight: **a failed save** (warning, "Slate could not save this note. Your text is safe here.", Try Again; the hint points to Activity); **changed on disk** (warning, "This note changed on disk. Your text is not saved yet.", Keep Mine, Take Theirs, Open Both); **text found after a crash** (info, `arrow.uturn.backward.circle`, "Unsaved text from 10:42 was found.", Restore, Discard); **a change by an agent** (agent, `wand.and.stars`, "An agent changed this note 5 min. ago.", Show Changes opens Versions with the version before the change selected and "Changes since" shown, Got It; either button, or leaving the note, clears the mark). Never a sheet. A file shows the changed-on-disk banner the same way |
| **Ask Claude card** | Under the meta line, in the agent tone of the banner (purple at 12 %), 12 pt radius: the sparkles icon and the prompt title, then "Claude is reading the note…" with a small spinner, the answer (selectable, scrolls after 200 pt), or the error in orange. Small shared buttons on the right: Insert (primary) and Copy for an answer, Stop while it runs, Close otherwise. The sparkles menu in the page toolbar has the prompts (ADR 0027) and Ask a Question…, which opens a one-line field (`blockField`) in the shared popover frame; Return asks |

## 5. States

| State | What the user sees |
|---|---|
| Loading a large folder | Cards fill in as the scan runs; a 2 pt line on the lower edge of the search field and "Reading notes, N of M" under it until it ends |
| Saving | Nothing while the note is saved. "Saving…" at the right end of the page toolbar when a save takes more than one second. A failed save is the orange banner with Try Again |
| Conflict | The changed-on-disk banner with Keep Mine, Take Theirs and Open Both |
| Versions | Every popover has one frame (`BlockPopover`): 16 pt padding, the title in 17 pt semibold, the page colour, a width of 320, 400 or 640 pt; rows are the shared rows with a hover fill; an empty list is one quiet line with an icon. The clock button in the page toolbar opens Versions: 320 pt while there are none ("No versions yet. Slate saves one every N minutes when something changed."), 640 pt with versions: "Name this version" with Save Version, the versions on the left (a named version shows its name in bold with a bookmark, an agent's version has a purple Agent chip with a wand), and on the right the chosen version as "Changes since" (added lines green with +, removed lines red with −, struck through) or as "Text", with Restore. The list header of a folder has the same clock button for the Changes of the folder (400 pt): the last 100 versions, each with what happened in plain words and up to six notes and files added, changed or removed ("and 3 more"); a click on a note opens it; "Clear History of <folder>…" at the bottom asks first in a red banner with Cancel and Clear History. A file's "…" menu and the clock of a file have Versions (400 pt): Quick Look and Restore show on the row under the pointer. The links button in the page toolbar and "N links here" in the meta line open "Links here" (400 pt) and Settings → General → Activity opens Activity (400 pt, Clear at the bottom). A list in a popover is as tall as its rows, up to 320 pt, and then scrolls. Settings → General has Clear History… under Back up to (ADR 0015) |
| Error from a command | A toast that says what failed and what to do next, for example "The backup failed. See Activity in Settings."; there is no Details button. The Activity list is in Settings → General → Check-up. A store passes the error role, which shows the red icon |
| Trash | Cards with the title and "From Notes · Thursday"; on hover Restore and Delete Now (small shared buttons) take the place of that line; Delete Now asks "Delete it now?" in the same place. The footer line "Notes are removed from the Trash after 30 days." in `meta` |

## 6. Interaction rules

- Hover reveals actions with opacity, never with a layout change.
- Every icon-only button has a hint and an accessibility label.
- Keyboard focus is visible. Tab goes sidebar → list → title → text, ⇧Tab goes back; a hidden column is skipped, and a page with no title (a file) goes straight to its text. In the text, Tab and ⇧Tab belong to the text (indent, outdent, several carets); `⌃Tab` and `⌃⇧Tab` walk the columns from anywhere, also from the text. The search field counts as the list: Tab from it goes to the title.
- The column with the keys shows its selected row in `selectionFill`; the selected row of every other column shows `selectionFillQuiet`. While you type in the note, both the sidebar and the list are quiet. A click on a row gives the keys to its column (and takes them from the note text), but never shows the focus ring; only a key move shows the 2 pt accent ring inside the row. A new window keeps the keys in the search field, as before, with the list as the active column: ↑ and ↓ walk the results from there, ⇧Tab goes to the sidebar, Tab to the title, and Esc leaves the field so the arrows walk the list.
- In the sidebar ↑ and ↓ show the folder above or below in the visible tree (All notes first, Trash last), → opens a closed folder, ← closes an open folder or goes to its parent, Return moves the keys to the list. In the list ↑ and ↓ select the sub-folder, note or file above or below, over the groups; a note or a file opens as with a click, a sub-folder only gets the ring, and Return shows it. Return on a note or a file moves the keys to its text. In search results ↑ and ↓ walk the results and Return opens one, as from the search field. In the Trash ↑ and ↓ move the ring, the row shows Restore and Delete Now, and Return restores it.
- Esc goes one level back: hint → menu → the search field (the focus leaves it, the results stay) → the search (it clears). In the window it only clears an active search; it never changes the folder and never hides the window.
- Drag and drop: a card onto a folder moves it; a folder onto a folder moves it inside; an image onto the text inserts it at the drop point; a text file onto the list makes a note.
- Text never jumps: the format bar has a fixed height and a fixed fold rule; the title grows to two lines at most; a save changes nothing on the page; Full Width moves the margins and wraps the text once, at the end.
- Right-click menus mirror the hover actions and the main menu.

## 7. Words in the interface

| In code and docs | In the interface |
|---|---|
| vault | Notes folder |
| space | Folder |
| capture | Quick note |
| attachment | Image or File |
| snapshot (history) | Version |
| index, reindex | (never shown) "Rebuild search" in Check-up |
| raw block | (never named) |
| trash | Trash |

Rules for text: a sentence, not a label with a colon, wherever there is room. Verbs on buttons ("Restore", "Keep mine"). No jargon. Error messages say what to do next.

## 8. Keyboard

| Keys | Action |
|---|---|
| `⌥⌘N` (global) | Show the Slate window on this desktop, or hide it when it is in front |
| `⌃⌥Space` (global) | Quick note |
| `⌘N` | New note in the current folder |
| `⇧⌘N` | New folder |
| `⌘F` | In the note text (or its find bar): Find in Note. Anywhere else: the search field (in the listed folder) |
| `⌃F` | Find in Note whenever a note is open, wherever the focus is. With no note open: the search field |
| `⇧⌘F` | The search field, also from the note text |
| `↑`, `↓`, `Enter` in the search field | Walk the results and open the marked one |
| `Tab`, `⇧Tab` | Next or previous column: sidebar → list → title → text. In the text they indent and outdent |
| `⌃Tab`, `⌃⇧Tab` | Next or previous column from anywhere, also from the text |
| `↑`, `↓` in the sidebar | The folder above or below (it shows at once) |
| `→`, `←` in the sidebar | Open the folder; close it, or go to its parent |
| `Return` in the sidebar | Move the keys to the list |
| `↑`, `↓` in the list | The sub-folder, note or file above or below; in search results the result above or below; in the Trash the note above or below |
| `Return` in the list | A note or a file: move the keys to its text. A sub-folder: show it. A search result: open it. In the Trash: restore the note |
| `⌘0` | Show or hide the folders |
| `⌥⌘0` | Show or hide the notes list |
| `⇧⌘0` | Full Width for the open note, on or off |
| `⌃⌘←`, `⌃⌘→` | Back and Forward through the opened notes |
| `⌥⌘R` | Show in Folder: the folder of the open note or file in the list and the sidebar |
| `⌥⇧⌘S` | Simulator Screenshot: a screenshot of the booted iOS Simulator into the note |
| `⌘⇧O` | Open as window |
| `⌘1` … `⌘9` | Folder by position |
| `⌘↑` / `⌘↓` in the list | Previous and next note |
| `⌘⇧P` | Pin or unpin |
| `⌘⌫` in the list | Move to Trash (inline confirm) |
| `⇧⌘T`, `⇧⌘H`, `⇧⌘J`, `⇧⌘B`, `⇧⌘M` | Title, Heading, Subheading, Body, Code block |
| `⇧⌘L`, `⇧⌘7`, `⇧⌘9` | Checklist, Bulleted list, Numbered list |
| `⌘'` | Quote |
| `⌘B`, `⌘I`, `⌘⇧X` | Bold, Italic, Strikethrough |
| `⌘K` | Link |
| `⇧⌘I` | Image |
| `⇧⌘A` | Attach file |
| `⌃⇧↑`, `⌃⇧↓` | Add a caret on the line above or below (Edit menu). Typing, Backspace, Delete, Tab, ⇧Tab and the arrows then act at every caret; Tab indents a list item and puts a tab elsewhere; a deletion never joins two paragraphs. Esc, a click, Enter, paste, a format command or Undo leave one caret. While there are several carets Slate draws all of them, so they blink together; they do not work in table cells |
| `⌥⌘T` | Table |
| `⌥⌘←`, `⌥⌘→` | Collapse or expand the section of the caret (outside table cells) |
| `⇧⌥⌘←`, `⇧⌥⌘→` | Collapse or expand every section |
| `⌥⇧⌘J` | Format JSON (also a `curlybraces` button in the format bar, or in its "…" menu when the bar is narrow): the selection, or the code block at the caret, becomes a `json` code block with two-space indents. Text before and after the selection on the same line stays as its own paragraph. Text that is not JSON stays as it is, with the toast "The selection is not valid JSON" |
| `⌘,` | Settings |
| `Esc` | Back |

All of them appear in the main menu of the window.

## 9. Checklist for a screen

1. Looks right in light and dark (`#Preview` with both).
2. Rounded per section 3; no 1 pt divider lines between columns or rows; spacing from the scale.
3. One primary action; secondary actions on hover or in a menu; the same in the context menu.
4. Every icon button has a hint and an accessibility label.
5. Empty, loading, error and conflict states exist and use the words of section 7.
6. No modal dialog, no alert, no sheet.
7. Keyboard: the column is reached with Tab and its rows with ↑ and ↓ (`ShellKeys` routes them; a row passes its `action` to `BlockRow`), Return does the main action of the row, the ring shows only after a key, shortcuts from section 8, Esc goes back.
8. Sizes, radii, fonts, colours, fills, shadows and motion only through the tokens of section 3 (`Token*`), the accent and the folder colours; repeated pieces only through the shared blocks (`Block*`). `Theme` is the old name; no new code uses it, and the last phase of ADR 0031 removes it.
9. Nothing on screen names a kind, a ticket, a tag, a status, the index, the vault or a snapshot. Exception (ADR 0014): inside a project, task folders and task notes show their status, ticket and branch.
