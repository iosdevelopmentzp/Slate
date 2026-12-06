---
paths:
  - "Packages/SlateKit/Sources/SlatePresentation/**"
  - "Packages/SlateKit/Sources/SlateUI/**"
---

# Presentation and UI rules

## Modules

- SlatePresentation depends on SlateDomain, SlateUI and SlateMocks. Every file imports `SlateDomain` and
  `SlateUI` when it uses them. `import SlateMocks` only in `Shared/PresentationAssembly+Preview.swift`. Never
  `import SlateData`; never `UserDefaults`, `Process` or `NSPasteboard` (only `Shared/PasteboardWriter.swift` and `Shared/PasteboardReader.swift`).
- SlateUI depends on nothing in the package: SwiftUI, AppKit, Foundation, Observation only. A component that would
  need a Domain type takes plain values instead (`FolderPicker.chooseFolder(directory:prompt:message:)`).
- MainActor is the module default in both. Stores, row models, mappers and views stay internal; tests reach them with
  `@testable import SlatePresentation`. `package` only on what Composition uses (`PresentationAssembly` and its
  init, `AppWindows`, `SettingsStore` members, `CommandLog`, `CommandLogRecorder`, `PreferenceKeys`).
- SlateUI is used by another module, so every component is `package`: the type, `package init`, `package var body`,
  `package static` tokens in `Token*`, formatters, `Tint.color`, `@Entry package var`.

```swift
package struct BlockKeyHint: View {
    package let keys: String

    package init(_ keys: String) {
        self.keys = keys
    }

    package var body: some View {
        Text(keys)
            .font(TokenFont.meta)
            .foregroundStyle(TokenColor.textTertiary)
    }
}
```

## Composition

- `PresentationAssembly` (`Shared/`) builds every shared object and store, in order. A new store is one property and
  one line there, one `.environment(...)` line in `View+Inject.swift`, and one `lazy var` in the tests' `StoreHarness`.
- `PresentationAssembly.preview()` builds the same graph over `Ports.mock()`, `InMemoryKeyValueStore` and `MockData`.
  A screen preview calls `.previewEnvironment()`.
- `inject(_:)` also sets `\.copyToPasteboard` to `toaster.copy`, so `CopyOnClick` in SlateUI needs no `Toaster`.
- `AppWindows(assembly:)` (`Shell/`) owns the status item, the panel and the pinned window. See `/panel-window`.

## Store

```swift
@MainActor
@Observable
final class WorktreesStore: WorktreeLookup {
    private(set) var worktrees: [Worktree] = []
    private(set) var busyIDs: Set<Worktree.ID> = []

    @ObservationIgnored private let repository: any WorktreeRepository
    @ObservationIgnored private let removeWorktree: RemoveWorktreeUseCase
    @ObservationIgnored private let session: ProjectSession
    @ObservationIgnored private let activity: ActivityLog
    @ObservationIgnored private let events: AppEvents
    @ObservationIgnored private let refreshTask = RefreshTask()

    init(repository: any WorktreeRepository, removeWorktree: RemoveWorktreeUseCase, session: ProjectSession, activity: ActivityLog, events: AppEvents) { … }

    func refresh() async {
        await refreshTask.run { [weak self] in
            guard let self else { return }
            let loaded = try await repository.list(projectPath: session.selectedProject.path)
            try Task.checkCancellation()
            guard loaded != worktrees else { return }
            worktrees = loaded
            events.post(.worktreesChanged)
        }
    }
}
```

- A store owns UI state and every mutation of it. It calls ports directly for one-step actions and use cases for
  logic. It logs to `ActivityLog`, posts and subscribes to `AppEvents`, persists through `KeyValueStore`.
- Never another feature's concrete store. Read through a lookup protocol (`WorktreeLookup`, `SimulatorLookup`,
  `IdentityLookup`, `CheckoutContext` in `Shared/`). Change through a use case, refresh through an event.
- Never raw command arguments, never `UserDefaults`, never a static service, never `import SwiftUI`.
- Every store action and refresh has a test in `Tests/SlatePresentationTests/Stores/` over spies.
- `RefreshTask` for refreshes. An action catches its error and logs it to `ActivityLog`. No `guard isLoading == false`.
- Post an event only when data changed. Do not react to the echo of your own post.

## Row model and mapper

```swift
struct WorktreeRowModel: Identifiable, Equatable {
    let id: Worktree.ID
    var title: String
    var icon: String
    var iconTint: Tint
    var statusTags: [TagModel]
    var canDelete: Bool
    var deleteWarnings: [String]

    static let preview = WorktreeRowModel(…)
}

enum WorktreeRowMapper {
    static func model(for worktree: Worktree, baseBranch: BranchName, derivedDataSize: Int64?, isBuildSource: Bool) -> WorktreeRowModel
}
```

- The screen builds models from its store and lookups; the row renders one. Colour, icon, label and hint are chosen in
  the mapper from domain values, policies and formatters. Sorting, grouping and filtering live in the store or the
  mapper.

## View

- One view per file in `Views/`. A row takes a model and ids; its `@State` is confirmation or editing input only
  (hover comes from `BlockRow`), or a hover flag when the row swaps two things in one place (the date and the "…"
  button of a note card). Constant styling (a fixed tint on a button, a warning icon) may stay in the view;
  a choice made from domain state may not.
- A screen reads its store, `ProjectSession`, `AppActions` and the lookups it needs to build its models (`SimulatorsView` reads five). A row reads `Toaster` and `AppActions`, or the store of its screen and `Navigator` to call them with its id and to read its own selection (`NoteCard`, `FileRow`); everything else arrives as a model.
- Responsiveness first (`CLAUDE.md`, ADR 0031 point 12). `body` reads ready models; it does not map, sort, filter or
  parse large data. A store rebuilds a model only when its inputs change, and file reads, Markdown, search and
  processes run off the main thread. Observe the narrowest state a view needs, so one change does not redraw the
  whole window.
- A list that a view shows is a stored property of the store (`private(set) var rows: [RowModel]`), set when its
  inputs change. Never a computed property that filters or sorts: `@Observable` runs it again for every `body` that
  reads it. When an input lives in another object (the list source in `Navigator`), keep the built list with the key
  it was built from and build it again only when the key changes (`NoteListStore.currentListing()`), and test that a
  selection does not build it again (`listBuildCount`).
- A row takes an `Equatable` model and ids, never a closure that captures a value built in the parent `body`. The row
  calls the store or `AppActions` with its id, so selecting one row redraws two rows, not the list.
- Formatters are shared (`SlateUI/Formatters/`, or one `static let` in a mapper); never a `DateFormatter`,
  `NumberFormatter` or `ByteCountFormatter` made per row or per `body`.
- A list with more than about 50 rows is lazy (`LazyVStack`, `List`) or AppKit (`NSTableView`).
- Cross-feature actions go through `AppActions` (`appActions.buildAndRun(worktreeID:)`). Never `navigator.show` plus a
  store call in one closure.
- Formatting through `SlateUI/Formatters/` (`ListDate` for dates in a list, `Date+RelativeDescription`, `ByteFormat`,
  `CountText`, `DurationFormat`, `LogTimestamp`). No `DateFormatter` in a view or a mapper (the layer check fails on one).
- Sizes, radii, fonts, colours, fills, shadows and motion through the tokens (`TokenSpacing`, `TokenLayout`,
  `TokenRadius`, `TokenFont`, `TokenColor`, `TokenShadow`, `TokenMotion`) and `Tint`; never a typed number. Repeated
  pieces through the shared blocks of `SlateUI/Blocks/`: `BlockIconButton`, `BlockIconMenu`, `BlockButton`, `BlockRow`,
  `BlockSectionHeader`, `BlockToolbar`, `BlockBanner`, `BlockConfirm`, `BlockChip`, `BlockChipButton`, `BlockEmpty`,
  `BlockPopover`, `BlockKeyHint`, `.blockField(isFocused:)`, with `TagModel` for chips in row models; the list search
  field is `SearchField`, the toast `ToastView` (through `ShellToast`). `Scripts/check-layers.sh` fails on a typed
  radius, opacity, font size, motion or shadow, on `.help(`, on a formatter made outside `SlateUI/Formatters/`, and on
  `summaries.filter`, `summaries.sorted`, `summaries.first` or `.visibleNotes.contains` in a view. See `/ui-components`.
- Every screen and every row ends with `#Preview`. A row preview uses `<Row>Model.preview`; a screen preview uses
  `.previewEnvironment()`.
