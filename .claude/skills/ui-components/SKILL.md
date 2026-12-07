---
name: ui-components
description: "Reference for Slate's SwiftUI building blocks: the tokens of the new UI (TokenSpacing, TokenLayout, TokenRadius, TokenFont, TokenColor, TokenShadow, TokenMotion), the shared blocks (BlockIconButton, BlockIconMenu, BlockButton, BlockRow, BlockSectionHeader, BlockToolbar, BlockBanner, BlockConfirm, BlockChip, BlockChipButton, BlockEmpty, BlockPopover, BlockKeyHint, blockField), their states, the icon table, the words rule, the look rules of the layer check, the SlateUI module rules (package access, previews), formatters, Tint, hints, copy on click, and the row model and mapper pattern. Load before building or changing any UI in Slate."
---
> Matches `SlateUI` after phase `P15` of ADR 0031 (2026-12-06): the old blocks and `Theme` are gone. The plan is `docs/ui-redesign-plan.md`; the token tables are in `docs/UX.md` section 3.

# UI components

All shared UI lives in the `SlateUI` module (`Packages/SlateKit/Sources/SlateUI/`), one type per file: `Tokens/`,
`Blocks/`, `Formatters/`, `Hint/`, and at the top level `Tint`, `TagModel`, `ColorDot`, `CopyOnClick`, `FolderPicker`,
`ToastView` and `SearchField`. Check this file before you write a view element. A missing token or block is added to
`SlateUI` with a preview (and a test for its logic), never typed by hand or copied into a view.

## The SlateUI module

- SlateUI depends on nothing in the package: SwiftUI, AppKit, Foundation, Observation only. MainActor is the module
  default. It never imports `SlateDomain`; a block takes plain values (`String`, `Bool`, `Color`, `CGFloat`, closures).
- Presentation uses it from another module, so everything is `package`: the type, an explicit `package init`,
  `package var body` (`package func body(content:)` for a modifier), `package static` tokens, extension members
  (`.hint`, `.copyOnClick`, `.blockField`, `.floatingShadow`, `Tint.color`).
- Every Presentation file that uses a token, a block or an extension member has `import SlateUI`
  (`MemberImportVisibility`). A test that compares a `CGFloat` token with a literal imports `CoreGraphics`.
- A block has no store and reads no app environment value besides the hint centre. System values (`isEnabled`) are
  fine.
- Logic inside a block lives in a small type with a test in `Tests/SlateUITests/` (`BlockFillState`,
  `BlockConfirmTimeout`, `TokenMotion.spec`). Views have no tests.
- Every block has a light and a dark `#Preview` that shows rest, hover, pressed, selected, disabled and focus where
  the block has them. Hover and press are shown with the internal `previewing(_ state: BlockFillState)` of
  `BlockIconButton`, `BlockButton` and `BlockRow`.

## Tokens (`SlateUI/Tokens/`)

The full tables, with the use of each value, are in `docs/UX.md` section 3. Short form:

| Type | Names |
|---|---|
| `TokenSpacing` | `xxs` 2, `xs` 4, `s` 6, `m` 8, `l` 12, `xl` 16, `xxl` 24, `xxxl` 32 |
| `TokenLayout` | `toolbarHeight` 44, `windowButtons` 80, `windowControls` 144, `rowHeight` 30, `compactRowHeight` 36, `controlSmall` 24, `controlRegular` 28, `fieldHeight` 30, `barHeight` 36, `iconColumn` 18, `textWidth` 720, `narrowWindow` 900, `popoverNarrow` 320, `popoverRegular` 400, `popoverWide` 640 |
| `TokenRadius` | `control` 6, `row` 8, `card` 10, `panel` 12, `float` 14; `inner(outer:padding:)` (never under 4); capsule only for tags and chips |
| `TokenFont` | `pageTitle` 28 bold, `columnTitle` 17 semibold, `body` 13, `rowTitle` 13 semibold, `secondary` 12, `meta` 11, `sectionHeader` 11 semibold, `tag` 10 semibold, `mono` 12; icons `iconSmall` 12 medium (24 pt button), `iconRegular` 13 medium (28 pt button), `iconColumn` 14 |
| `TokenColor` | planes `planeSidebar`, `planeList`, `page`; fills `cardFill`, `hoverFill`, `pressedFill`, `selectionFill`, `selectionFillQuiet`, `dropFill` + `dropStroke` (`dropStrokeWidth` 1.5), `matchFill`; text `textPrimary`, `textSecondary`, `textTertiary`; `separator`, `accent`; roles `success`, `warning`, `danger`, `info`, `agent`; `tintFillOpacity` 0.12, `disabledOpacity` 0.4, `focusRingWidth` 2; `dynamic(light:dark:)` |
| `TokenShadow` | `floating` (black 16 %, radius 16, y 6, 0.5 pt separator outline), applied with `.floatingShadow(cornerRadius:)`: only popovers, toasts, the quick note field and the editor's floating cards. `hint` (black 8 %, radius 3, y 1, no outline): only the hint bubble |
| `TokenMotion` | `hover(isHovered:)` (in: none, out: ease out 120 ms), `reveal(reduceMotion:)` 180 ms, `layout(reduceMotion:)` 260 ms, `revealTransition(edge:reduceMotion:)`; press and selection have no animation; with Reduce Motion, reveal and layout are a 120 ms fade. `spec(_ kind: MotionKind, reduceMotion:) -> MotionSpec?` is the pure choice |

```swift
Text(model.title)
    .font(TokenFont.rowTitle)
    .foregroundStyle(TokenColor.textPrimary)
    .padding(.horizontal, TokenSpacing.m)
```

Read Reduce Motion in the screen (`@Environment(\.accessibilityReduceMotion)`) and pass it in:
`.animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: rows)`. For hover:
`.animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)`. Never `.animation` on a selection.

## Shared blocks (`SlateUI/Blocks/`)

| Block | Signature | What it is | Replaces (in the phase of the screen) |
|---|---|---|---|
| `BlockIconButton` | `BlockIconButton(systemImage:hint:size: .small, isActive: false, tint: nil, action:)` | The one icon button, 24 (`.small`) or 28 (`.regular`) pt: hover, press, active (accent icon on `selectionFill`), disabled; the hint and the accessibility label come from `hint` | `IconButton`, `RoundButton`, `FormatButton`, bare images |
| `BlockIconMenu` | `BlockIconMenu(systemImage:hint:size: .small) { items }` | The same look, opens a menu. The items closure is kept and called only inside the menu | `OverflowMenu`, the Sort, Export, Ask Claude, More and "+" menus |
| `BlockButton` | `BlockButton(_ title:, role: .plain, size: .regular, action:)` | A text button, radius 6: `.primary` (accent, white text), `.plain` (`cardFill`), `.destructive` (red, white text). `BlockButtonStyle(role:size:)` for a `Button` with a custom label | `AccentButtonStyle`, system capsules and prominent buttons |
| `BlockRow` | `BlockRow(isSelected:isActiveColumn:isDropTarget:isFocused:keepsTrailing:height: TokenLayout.rowHeight, style: .plain, action: nil, doubleAction: nil) { content } trailing: { actions }` | A row (`.plain`, radius 8, no rest fill) or a card (`.card`, radius 10, `cardFill`, padding 12, pass `height: nil`). Hover is its own state, so a hover redraws one row. Selection shows at once: `selectionFill` in the active column, `selectionFillQuiet` in the other. Drop look, 2 pt focus ring. Pass the click as `action` (and a double click as `doubleAction`), never as `.onTapGesture` around the row: the block then owns the tap, the button trait and the accessibility press (`BlockRowAccess`), and shows the press while the mouse is down over it (`BlockPress`, `\.blockPress`, read only by the hovered row). A row without an action adds no gesture. The trailing slot fades in on hover by opacity and never changes the layout; `keepsTrailing: true` keeps it visible (a running `BlockConfirm`, a busy spinner) | `softPill` and the hand-made rows |
| `BlockSectionHeader` | `BlockSectionHeader(_ title:, count: nil) { accessory }` | A group header: `sectionHeader` font, third text colour, sentence case, the count in `meta` | `ListSectionHeader`, the "Folders" and "Projects" labels |
| `BlockToolbar` | `BlockToolbar { leading } center: { … } trailing: { … }` | The 44 pt line of a column, side inset 12, the window drag area (`WindowDragGesture`) behind the controls. Leading and trailing keep their size; the centre takes the rest | the three hand-made headers |
| `BlockBanner` | `BlockBanner(role:icon:text:) { actions }` | A notice under the toolbar; roles `.info`, `.warning`, `.danger`, `.agent`, `.update` (accent); fill is the role colour at 12 %, radius 10 | the editor banners, the red delete block, `InlineConfirmation` |
| `BlockConfirm` | `BlockConfirm(question:confirmTitle:role: .destructive, onConfirm:onCancel:)` | "Move to the Trash?" with two real small buttons, for the trailing slot of a row. It takes the focus; Esc and five seconds (`BlockConfirmTimeout`) call `onCancel` | the three copies of "Yes · No" |
| `BlockChip` | `BlockChip(_ text:, systemImage: nil, tint: TokenColor.textSecondary)` | A capsule for a status or a count, `tag` font, fill the tint at 12 % | `Tag`, hand-made capsules |
| `BlockChipButton` | `BlockChipButton(_ title:, systemImage: nil, isSelected:, action:)` | A capsule that switches something (a search scope), 24 pt, `meta` font; selected is accent text on `selectionFill`. Its width can shrink: a long title is cut in the middle and shows in full on hover. Give a short neighbour `.fixedSize()` so the long one shrinks first | hand-made scope capsules |
| `BlockEmpty` | `BlockEmpty(systemImage:title:actionTitle: nil, shortcut: nil, size: .page, action:)` | An empty state: `.page` (centred, large icon, primary button, key hint) or `.compact` (one line in a list) | `EmptyStateView`, plain texts |
| `BlockPopover` | `BlockPopover(title:width: .regular, isFloating: false) { content }` | The frame of a popover: padding 16, `columnTitle` title, widths `.narrow` 320, `.regular` 400, `.wide` 640, `page` background. `isFloating: true` draws its own panel radius and `TokenShadow.floating` (a card the app places itself) | six popovers with their own padding and title |
| `BlockKeyHint` | `BlockKeyHint(_ keys:)` | Keys as quiet text ("⌘N"), `meta` font, third text colour | typed strings |
| `SearchField` | `SearchField(prompt:text:keyHint:progress:isBusy:focusRequest:commands:)` | The list search field since `P7`: an AppKit text field in the `BlockField` look, so ↑, ↓, Enter and Esc arrive as `SearchFieldCommands` (Esc also leaves the field); a key hint while empty, a clear button with text, a 2 pt line on the lower edge (`SearchFieldLine`: a fraction or a quiet busy line). A higher `focusRequest` focuses it | the old `SearchField` |
| `BlockField` | `TextField(…).blockField(isFocused:)` | The look of a name or search field: plain style, `body` font, 30 pt, `page` fill, radius 6, a 2 pt accent ring while focused. The caller owns the `@FocusState` | `FolderNameField`, `FileNameField`, `SearchField`, bordered system fields |

Keys and focus (since `P10`): `ShellFocus` (Presentation, `Shared/`) says which column has the keys. A row passes
`isActiveColumn: isSelected && focus.isActive(<column>)` and `isFocused: isSelected && focus.ringsRows(in: <column>)`, and
calls `focus.focusByPointer(<column>)` in its `action`, so a click gives the keys to its column without a ring. Read the
focus only when the row is selected, so a focus change redraws two rows.

`BlockFillState.resolve(isSelected:isActiveColumn:isHovered:isPressed:isEnabled:)` is the one rule for fills:
selection wins, then press, then hover; a disabled control shows no hover. `BlockControlSize` (`.small`, `.regular`)
gives the side and the icon font.

```swift
BlockRow(isSelected: isSelected, isActiveColumn: isSelected && focus.isActive(.list), isFocused: isSelected && focus.ringsRows(in: .list), keepsTrailing: isConfirming, action: select) {
    HStack(spacing: TokenSpacing.xs) {
        Image(systemName: model.icon)
            .font(TokenFont.iconColumn)
            .frame(width: TokenLayout.iconColumn)
        Text(model.title)
            .font(TokenFont.body)
            .lineLimit(1)
    }
} trailing: {
    if isConfirming {
        BlockConfirm(question: "Move to the Trash?", confirmTitle: "Move to Trash", onConfirm: { store.trash(model.id) }, onCancel: { store.cancelTrash() })
    } else {
        BlockIconMenu(systemImage: "ellipsis", hint: "More") { NoteMenuItems(id: model.id) }
    }
}
```

## Inside the text (`SlateEditor`)

`SlateEditor` imports nothing from the package, so it cannot use the tokens. Its AppKit controls read
`EditorMetrics` (`Spacing`, `Radius`, `Control`, `FontSize`, `Font`, `Shadow`, `Motion`, `Opacity`, `Stroke`,
`Callout`) with the same numbers, and the fills of `EditorColors` (`page`, `hoverFill`, `pressedFill`, `selectionFill`,
`warning`, `overlay`, `handle`). `EditorMetricsTests` in `SlatePresentationTests` fails when a token changes and the
editor does not. A floating thing in the text (link bar, `[[` list) uses `EditorFloatingStyle.apply(to:bounds:)` in
`updateLayer`. Fonts and colours are cached statics: never make one in a draw method. The editor's own icon button is
`TextBlockButton`; `Block…` names belong to `SlateUI`.

## States (plan appendix C)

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

## One icon per meaning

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

## Words

- Commands in menus and on buttons: Title Case ("New Folder", "Move to Trash", "Keep Mine", "Back Up Now").
- Sentences, hints, placeholders, section headers, row labels and empty states: sentence case ("All notes",
  "This week", "Nothing here yet.").
- The British spelling everywhere: "Colour".
- The words of `UX.md` section 7 stay: Notes folder, Folder, Quick note, Version, Trash.
- A sentence, not a label with a colon, where there is room. An error says what to do next.

## Look rules in the layer check

`Scripts/check-layers.sh` (run by `Scripts/build.sh`) fails when `SlatePresentation` has:

| Rule key | What fails | Use instead |
|---|---|---|
| `radius` | `cornerRadius: 8`, `radius: 3` | `TokenRadius` |
| `opacity` | `.opacity(0.4)`, `Color.black.opacity(0.1)` (a fraction; `0` and `1` for show and hide are fine) | `TokenColor` fills, `disabledOpacity`, `tintFillOpacity` |
| `font-size` | `.system(size: 13)`, `ofSize: 12` | `TokenFont` |
| `motion` | `duration: 0.2`, `.animation(.easeOut, …)`, `withAnimation(.spring)` | `TokenMotion` |
| `shadow` | `.shadow(` without `TokenShadow`, `NSShadow(` | `.floatingShadow(cornerRadius:)` |
| `help` | `.help(` | `.hint(_:)` |
| `formatter` | `DateFormatter()`, `RelativeDateTimeFormatter()`, `NumberFormatter()` and the other formatters outside `SlateUI/Formatters/` (also in `SlateComposition` and the rest of `SlateUI`) | a helper in `SlateUI/Formatters/` |
| `formatter-static` | a formatter in `SlateUI/Formatters/` made outside a `static let` | `private static let x: DateFormatter = { … }()` |
| `view-notes` | in `Views/` and `Shell/`: `summaries.filter`, `summaries.sorted`, `summaries.first`, `.visibleNotes.contains` | a ready list or a lookup by id in the store |

A real exception is one line in `Scripts/layer-exceptions.txt`: `rule <key> <path>  # reason`. Each run also checks the
rules on samples in a temporary folder, so a pattern that stops matching fails the build too.

## Row model and mapper

A list screen builds row models in its store; a row renders one. No colour, icon, text, hint or enabled flag is
chosen inside a view.

```
SlatePresentation/Features/<Name>/Models/<Row>Model.swift    struct <Row>Model: Identifiable, Equatable { … static let preview }
SlatePresentation/Features/<Name>/Models/<Row>Mapper.swift   enum <Row>Mapper { static func model(for:…) -> <Row>Model }
SlatePresentation/Features/<Name>/Views/<Row>.swift          struct <Row>: View { let model: <Row>Model … }
```

- The model holds display strings, SF Symbol names, `Tint` values, `[TagModel]`, flags and ids. No `Color`, no
  SwiftUI import.
- The mapper is pure: domain values, policies and formatters in, model out. The store keeps the ready list as a
  stored property and rebuilds it only when its inputs change; `body` never maps, sorts or filters it.
- A row takes its model and ids and calls the store or `AppActions` with its id; it gets no closure that captures a
  value built in the parent `body`. Its `@State` is editing input only (hover lives in `BlockRow`).
- A list of more than about 50 rows is lazy (`LazyVStack`, `List`) or AppKit.

## Formatters (`SlateUI/Formatters/`)

| Helper | Gives |
|---|---|
| `date.relativeDescription`, `date.relativeDescription(to: now)` | "2 hr. ago", "yesterday"; mappers pass `now`; one shared formatter (the list, the Trash and file rows use `ListDate`) |
| `ByteFormat.text(bytes)` | "1.2 GB" |
| `CountText.count(n, "note", "notes")`, `CountText.invariant(n, "notes")` | "1 note", "3 notes" |
| `DurationFormat.text(seconds)` | "320 ms", "4.1 s", "2 m 05 s" |
| `LogTimestamp.text(date)`, `LogTimestamp.time(date)` | "14:03:22.118", "14:03" |
| `ListDate.text(date, now:, calendar:)`, `ListDateForm.form(for:now:calendar:)` | the date of a list row: "14:24" today, "Friday" in the six days before, "29 Nov" before that, with the year in another year; changes only with the day |

No `DateFormatter`, `ByteCountFormatter` or hand-made plural in a view or a mapper outside these files. A new
formatter is one `static let`.

## Tint

`Tint` (`SlateUI/Tint.swift`) is the colour enum of row models: `green`, `orange`, `yellow`, `red`, `blue`,
`purple`, `indigo`, `teal`, `pink`, `gray`, `secondary`. `tint.color` (`Tint+Color.swift`) is the only mapping to
`Color`. Note status tints follow `docs/UX.md`: green done, blue in progress, orange in review, gray to do, secondary
dropped. Folder colours are the eight system colours (`ColorDot.image(_:side:)` draws a dot for a menu).

## Hints and truncation

Every icon without visible text explains itself on hover: `BlockIconButton` and `BlockIconMenu` do it;
anything else gets `.hint("…")`. Never `.help`: the system tooltip is slow. `.hint` reads the frame of its view only
while the pointer is over it. A hint says what happens and names the shortcut ("Find in Note (⌥⌘F)").

Nothing a user acts on may be cut: buttons keep their size (`.fixedSize()` is built into `BlockButton`,
`BlockChip`, `BlockKeyHint`). `BlockChipButton` keeps only its height: its title is a name that can be long. Text may truncate (`lineLimit(1)`, `.truncationMode(.middle)` for names and paths) and
then shows the full text on hover with `.hintWhenTruncated(text)`.

## Copy and toast

Static text a user may paste (a path, a ticket, a branch) gets `.copyOnClick(value, label:)`: pointer cursor,
underline on hover, a click copies and shows the toast. `CopyOnClick` calls the environment value
`\.copyToPasteboard`, which `inject(_:)` sets to `toaster.copy(_:label:)`. No `copyOnClick` on text inside a row whose
own click selects the row.

## Previews

```swift
#Preview("Light") {
    NoteRow(model: .preview)
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    NoteRow(model: .preview)
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
```

Slate follows the system appearance; never set `NSApp.appearance`. Layouts stretch: no fixed widths for rows or
screens.
