# Slate architecture

The contract for every change in `Packages/SlateKit/` and `Slate/`. It copies the proven shape of `../DevHub` (`docs/ARCHITECTURE.md` there) and adds what a notes app needs: a file store, an index, an editor module and a CLI. When this file and the code disagree, fix one of them in the same session.

---

## 1. Layers and modules

```
Composition  →  Presentation  →  Domain  ←  Data
                  ↓        ↓
                 UI      Editor
CLI  →  Domain, Data
```

One local Swift package `Packages/SlateKit`, tools 6.2, Swift 6 language mode. The compiler enforces the direction: a module imports only what `Package.swift` lists.

| Module | Depends on | Default isolation | Holds |
|---|---|---|---|
| `SlateDomain` | nothing | nonisolated | models, values, ports, policies, use cases, errors, `Ports`, `UseCases` |
| `SlateData` | Domain, GRDB, swift-markdown | nonisolated | live implementations of the ports, parsers, `ShellRunner`, `Ports.live(…)` |
| `SlateMocks` | Domain | nonisolated | `Mock*` ports, `MockVault` sample data, `InMemoryKeyValueStore`, `Ports.mock()` |
| `SlateUI` | nothing in the package | MainActor | the tokens, the shared SwiftUI blocks, `Tint`, formatters, hints, the toast and the search field |
| `SlateEditor` | swift-markdown (under `Markdown/` only) | MainActor | the rich text view on TextKit 2, the Markdown reader and writer, format commands, list behaviour, image blocks (section 6, ADR 0008) |
| `SlatePresentation` | Domain, UI, Editor, Mocks, KeyboardShortcuts | MainActor | stores, row models and mappers, views, events, `PresentationAssembly`, `AppWindows` |
| `SlateComposition` | Domain, Data, Mocks, Presentation | MainActor | `AppContainer` (the only `public` type), URL scheme handling, Services provider, launch at login |
| `SlateTestSupport` | Domain | nonisolated | `Spy<Port>` for every port, `TemporaryDirectory`, `waitUntil`, fixtures |
| `slate` (executable, target `SlateCLI`) | Domain, Data, swift-argument-parser, MCP (`modelcontextprotocol/swift-sdk`) | nonisolated | the command line tool and `slate mcp`, the MCP server for agents (ADR 0010) |

- `SlatePresentation` imports `SlateMocks` in one file only: `Shared/PresentationAssembly+Preview.swift`.
- `SlateEditor` imports AppKit, SwiftUI, Foundation, Observation and, only under `Markdown/`, the `Markdown` product of swift-markdown. It knows nothing about notes, vaults or the index. This keeps the riskiest code replaceable.
- The app target `Slate` is `Slate/SlateApp.swift` plus `Assets.xcassets` (the accent colour), `AppIcon.icon` (the app icon, an Icon Composer document that Xcode compiles into `Assets.car` and `AppIcon.icns`) and `Slate.entitlements` (empty). It links the product `SlateComposition`.

### 1.1 `Package.swift`

```swift
// swift-tools-version: 6.2
import PackageDescription

let shared: [SwiftSetting] = [
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]
let mainActor: [SwiftSetting] = shared + [.defaultIsolation(MainActor.self)]

let package = Package(
    name: "SlateKit",
    platforms: [.macOS("26.4")],
    products: [
        .library(name: "SlateComposition", targets: ["SlateComposition"]),
        .executable(name: "slate", targets: ["SlateCLI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/groue/GRDB.swift.git", from: "<latest release>"),
        .package(url: "https://github.com/swiftlang/swift-markdown.git", from: "<latest release>"),
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts.git", from: "<latest release>"),
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "<latest release>"),
    ],
    targets: [
        .target(name: "SlateDomain", swiftSettings: shared),
        .target(name: "SlateData", dependencies: [
            "SlateDomain",
            .product(name: "GRDB", package: "GRDB.swift"),
            .product(name: "Markdown", package: "swift-markdown"),
        ], swiftSettings: shared),
        .target(name: "SlateMocks", dependencies: ["SlateDomain"], swiftSettings: shared),
        .target(name: "SlateUI", swiftSettings: mainActor),
        .target(name: "SlateEditor", dependencies: [.product(name: "Markdown", package: "swift-markdown")], swiftSettings: mainActor),
        .target(name: "SlatePresentation", dependencies: [
            "SlateDomain", "SlateUI", "SlateEditor", "SlateMocks",
            .product(name: "KeyboardShortcuts", package: "KeyboardShortcuts"),
        ], swiftSettings: mainActor),
        .target(name: "SlateComposition", dependencies: ["SlateDomain", "SlateData", "SlateMocks", "SlatePresentation"], swiftSettings: mainActor),
        .target(name: "SlateTestSupport", dependencies: ["SlateDomain"], swiftSettings: shared),
        .executableTarget(name: "SlateCLI", dependencies: [
            "SlateDomain", "SlateData",
            .product(name: "ArgumentParser", package: "swift-argument-parser"),
            .product(name: "MCP", package: "swift-sdk"),
        ], swiftSettings: shared),
        .testTarget(name: "SlateDomainTests", dependencies: ["SlateDomain", "SlateTestSupport"], swiftSettings: shared),
        .testTarget(name: "SlateDataTests", dependencies: ["SlateData", "SlateMocks", "SlateTestSupport"], swiftSettings: shared),
        .testTarget(name: "SlateEditorTests", dependencies: ["SlateEditor"], swiftSettings: mainActor),
        .testTarget(name: "SlateUITests", dependencies: ["SlateUI"], swiftSettings: mainActor),
        .testTarget(name: "SlatePresentationTests", dependencies: ["SlatePresentation", "SlateMocks", "SlateTestSupport"], swiftSettings: mainActor),
    ]
)
```

Pin each dependency to its latest release at bootstrap and write the versions into `docs/STATUS.md`. No other package without an ADR.

---

## 2. Folder map

```
Slate.xcodeproj                  app target Slate, links SlateComposition
Slate/
  SlateApp.swift                 @main, Settings { EmptyView() }, @NSApplicationDelegateAdaptor(AppContainer.self)
Config/Slate-Info.plist          CFBundleURLTypes (slate) and NSServices (Add to Slate); merged with the generated Info.plist
Config/Slate-Debug-Info.plist    the Debug build: CFBundleURLTypes ($(SLATE_URL_SCHEME), slate-debug), no NSServices
  Assets.xcassets                AccentColor
  AppIcon.icon                   the app icon (Icon Composer: icon.json and Assets/mark.svg)
  Slate.entitlements             empty
Packages/SlateKit/
  Package.swift
  Sources/
    SlateDomain/
      Models/                    Note, NoteDocument, NoteSummary, NoteHeader, NoteType, Space, Tag, TodoItem, Attachment, Link, SearchHit, Snapshot, TrashItem, CloudStatus, ConflictVersion, ActionDefinition, LinkPattern, SmartView, IssueDetails
      Values/                    NoteID, VaultPath, SpaceName, FolderPath, Stem, ContentHash, TicketKey, BranchName
      Ports/                     one protocol per file (section 4.3)
      Policies/                  pure functions (section 4.4)
      Codec/                     NoteCodec, FrontmatterParser, FrontmatterWriter, VaultEditPlanCodec
      Guide/                     SlateGuide (topic list, index, lookup) and one SlateGuide+<Topic> file per topic (section 4.6)
      UseCases/                  one struct per file (section 4.5)
      Errors/                    SlateError and friends, LocalizedError
      Assembly/                  Ports, UseCases(ports:)
    SlateData/
      Files/                     FileVaultStore, FileCoordination (coordinated read, write, move, atomic replace; waits 1 s, then plain), CoordinationGate, CoordinatedAccess, OwnWrites, VaultFolder, JSONFile, FileAttachmentStore, FileTrashRepository, FileTemplateRepository, FileVaultConfigRepository, FileJournalStore, VaultBootstrap
      Index/                     GRDBSearchIndex, IndexSchema, SearchSQL, IndexedNoteBuilder (swift-markdown), FTSMatchBuilder, FTSTextFilter
      Watch/                     FSEventsVaultWatcher, ChangeCoalescer
      Shell/                     ShellRunner, ShellResult, CommandFormatter
      Assistant/                 ClaudeAssistant (ADR 0027)
      History/                   GitHistoryRepository, GitLogParser
      Capture/                   ScreencaptureTool
      Cloud/                     UbiquityStatusProvider
      Network/                   URLSessionLinkTitleFetcher, JiraIssueClient (+ private DTOs)
      Secrets/                   KeychainSecretStore
      Persistence/               UserDefaultsKeyValueStore
      System/                    AppKit allowed here only: WorkspaceOpener (open, reveal), SystemClock
      Actions/                   ShellActionRunner
      Export/                    SlackFormatExporter, HTMLExporter (swift-markdown allowed)
      Assembly/                  Ports+Live.swift
    SlateMocks/                  Mock<Port> one per file, MockVault (sample notes), InMemoryKeyValueStore, Ports+Mock.swift
    SlateUI/
      Tokens/                    TokenSpacing, TokenLayout, TokenRadius, TokenFont, TokenColor, TokenShadow (+ View+FloatingShadow), TokenMotion, MotionKind, MotionSpec (ADR 0031)
      Blocks/                    the shared blocks: BlockIconButton, BlockIconMenu, BlockButton, BlockRow, BlockSectionHeader, BlockToolbar, BlockBanner, BlockConfirm (+ BlockConfirmTimeout), BlockChip, BlockChipButton, BlockEmpty, BlockPopover, BlockKeyHint, BlockField, with their styles and small enums
      Formatters/, Hint/         date, size, count and time texts; the hint centre, bubble and modifiers
      (top level)                Tint, Tint+Color, TagModel (the value of a chip in a row model), ColorDot, CopyOnClick, FolderPicker, ToastView (+ ToastRole), SearchField (the list search field: an AppKit text field in the `BlockField` look, with SearchFieldEditor, SearchFieldTextField, SearchFieldCommands and SearchFieldLine)
    SlateEditor/
      RichTextEditorView.swift   NSViewRepresentable, the entry point for the host
      EditorConfiguration.swift  text size, colours, image height limit as plain values
      EditorHandlers.swift       closures the host supplies (section 6.1)
      EditorCommands.swift       observable command sink and style state for the format bar (EditorCommand, EditorStyleState)
      EditorPlace.swift          the place of a note: caret and first line on screen, as text offsets
      EditorPlaceLink.swift      the store's handle to read and restore the place; the editor view gets it from the environment value `editorPlaceLink` (Core/RichTextController+Place)
      EditorMenuActions.swift    selectors of the Format menu
      Model/                     BlockKind, BlockAttributes, InlineStyle, RichText, NSAttributedString+RichText (the slate.* keys)
      Markdown/                  MarkdownReader, MarkdownWriter, ListReader, ListWriter, InlineReader, InlineWriter, WikilinkScanner, SourceLines (swift-markdown allowed here only)
      Core/                      RichTextController (+Editing, +Commands, +Delegates, +Link, +Mouse, +ScrollEdge: the top inset), EditorActivityWatch and ScrollEdge (the fold edge and typing for the calm trial), RichTextView (NSTextView subclass), LinkPopover
      Commands/                  KeyboardMap
      Styling/                   RichTextStyler, RichLayoutFragment, ParagraphDecoration, ImageAttachment, DividerAttachment
      Paste/                     PasteboardReader, HTMLImport, RichTextController+Paste (NSPasteboard allowed here)
      Diagrams/                  MermaidRenderer (WebKit allowed here only), DiagramCache, DiagramLayout, DiagramPicture (image, size, error, PDF), Resources/ (mermaid.min.js, diagram.html; ADR 0024)
    SlatePresentation/
      Shared/                    Surface, ListSource, Navigator, ActivityLog, ActivityRecorder (CommandRecording → ActivityLog), Toaster (+ ToastAction for Undo), PasteboardWriter, PasteboardReader, WindowLayout, WideNotes, SectionFolds, NotePlaces (the place of each note: caret and first line, newest 500), TextFocus, ShellFocus (the column with the keys, the ring, the list row of the keys; `ShellColumn`, `ShellReveal`, `ShellRevealTarget`), ListKeyRow and ListKeyMove (the order of the list for ↑ and ↓), NoteDragPayload, RefreshTask, VaultChangeFeed, NoteLookup, PresentationAssembly (+Preview), View+Inject, View+PreviewEnvironment
      Shared/Events/             AppEvent, AppEvents, SubscriptionToken
      Shell/                     AppWindows (status item, window, capture panel), MainWindow, CapturePanel, MainMenuBuilder, MainMenuCommands, MenuNoteCommand (the one list of note commands for the Note menu and the card menu), MenuTarget, MainMenuKeeper, FirstLaunchWindow, FirstLaunchView, RootView and the Shell* views of the frame (columns, page toolbar, toast, shortcuts), PanelToggles (window controls), SidebarView with its parts (SidebarFoot, SidebarSourceRow, SidebarOpenFolder, SidebarHeader), ColumnResizer, the keys (ShellKeys, ShellKeyMonitor, ShellKeyMonitorView, ShellKeyCode, ShellKeyScroll, ShellResponders, ShellPageInput, ShellPageInputs, SidebarKeyMove, SidebarKeyItem, SidebarKeyAction)
      Features/Vault/            VaultStore, Models/ (FolderRowModel, FolderRowMapper, FolderTreeRow, FolderTreeMapper, FolderTree, FolderNode, FolderDisclosure, FolderRowLook, FolderRowLayout, FolderEdit, FolderIcon, FolderTint), Views/ (FolderTreeItem, FolderRow, FolderDisclosureSlot, FolderNameField, FolderMenu, FolderDrop)
      Features/NoteList/         NoteListStore, Models/ (NoteRowModel, NoteRowMapper, NoteListGroup, NoteListSection, NoteListGroupMapper, NoteListKey, NoteListing, NoteListFolderTable, TrashRowModel, TrashRowMapper, ListToolbarModel, ListToolbarMapper, NoteSortMapper, IndexProgress), Views/ (NoteListColumn, NoteListView, NoteCard, SubfolderCard, NoteRowMenu, TrashListView, TrashRow)
      Features/Editor/           EditorStore (+Attachments, +Journal, +Place, +Calm), Models/ (EditorCalm: the calm page trial, SaveState, BodyFocus, MarkdownInsertion, FormatBarMapper, FormatBarFold, FormatButtonModel, FormatStyleModel, EditorToolbarForm, EditorMetaLineMapper, EditorBannerPolicy, SaveIndicatorMapper, EditorColumnGeometry, EditorPageState, FilePageLineMapper), Views/ (EditorView: the toolbar buttons, `EditorSaveStatus` and `EditorPage`; `EditorPage`: `EditorBannerSlot`, then `EditorBody` with the text view under `EditorHeaderOverlay` (`EditorHeader` with the title and the meta line, the Ask Claude card, `FormatBar`), which folds the header on scroll; `EditorFoldedTitle`, `EditorQuietFade` and `EditorCalmWake` for the calm trial; each reads only the state it shows, so a save redraws the saved state and not the text view)
      Features/Search/           SearchStore, Models/ (SearchScope, SearchResultID, SearchResultSet, SearchResultGroup, SearchResultRowModel, FileSearchRowModel, SearchResultMapper, SearchFieldPrompt), Views/ (SearchResultsView, SearchResultRow, FileSearchRow, SearchMatchText, SearchScopeChips)
      Features/Location/         Models/ (NoteLocationModel, NoteLocationMapper, LocationSegment, LocationItem, LocationActions), Views/ (NoteLocationBar, LocationPath, LocationSegmentButton, LocationMoreMenu): the folders of the open note or file in the top row of the note
      Features/Capture/          CaptureStore, Models/ (CaptureNotice, CapturePanelMetrics), Views/ (CaptureView, CaptureTextView, CaptureStatusLine, CaptureSavedSign, CaptureFolderMenu, CaptureAttachmentStrip)
      Features/History/          HistoryStore, VersionsStore, Models/ (VersionRowModel, VersionRowMapper, VersionChangeModel, VersionChangeFile, VersionPreview, ClearTarget), Views/ (HistoryView, ChangesView, FileVersionsView, VersionRow, DiffText, SaveVersionField, PopoverScrollList: the list of every popover, as tall as its rows up to 320 pt)
      Features/Settings/         SettingsStore, Models/ (SettingsPage, AppAppearance), Views/ (SettingsView for one tab, GeneralSettingsView, SettingsBackupSection, ClearHistoryRow, AgentAccessSection, SettingsUpdatesSection, SettingsCheckUpSection, SettingsCaption, ShortcutSettingsView)
      Features/Activity/         Models/ (ActivityRowModel, ActivityRowMapper), Views/ (ActivityView, ActivityRow)
      Features/Assistant/        AssistantStore, AssistantState, Views/ (AssistantMenuItems, AssistantQuestionField, AssistantCard, AssistantCardSlot) (ADR 0027)
    SlateComposition/            AppContainer, URLCommandParser, URLCommandHandler, ServicesProvider, LoginItem
    SlateTestSupport/            Spy<Port> per port, PortSpies, Ports+Spies, TemporaryDirectory, WaitUntil, TestError, VaultFixture (writes a sample vault into a temporary folder)
    SlateCLI/                    SlateCommand (root, sub-commands from CommandGroups: +Notes, +System, +Folders (FolderCommand and one Folder<Name>Command per sub-command), +Guide (`DocsCommand`), +Plans (`PlanCommand` with `PlanCheckCommand`, `PlanApplyCommand`, `PlanUndoCommand`; `PlanReferences` resolves the notes, folders and files of a plan as the commands do), and +Items), New, Open, Append, Today, Search, List, Path, MCP, CLIContainer (+Edits: `apply` of a plan, `show` of a report), VaultCommand (a command that runs on a given container), VaultLookup (a note by id, path, link or title; a folder by path, absolute path or link), EditOptions (`--dry-run`), EditOutput (the answer of a changing command), EditRefused, FolderListing, FolderLookArguments;
                                 MCPCommand (relay by default, `--worker` runs the server), MCPRelay, MCPWorker, ProcessMCPWorker, LineReader, JSONRPCLine, ExecutableStamp, MCPServerFactory, MCPToolCatalog (38 tools: coreTools, then +Folders with create_folder, delete_folder, set_folder_look, +Guide with slate_guide, and +Items, +Plans, empty for now), MCPToolRunner (+Read, +Write, +Sections, +Questions, +Files, +Folders, +Projects; a tool not in its switch goes to +FolderTools, +ItemTools, +PlanTools, +GuideTools, each returns nil for a tool that is not its own), MCPArguments, MCPArgumentCheck
  Tests/
    SlateDomainTests/ SlateDataTests/ (+ Integration/) SlateEditorTests/ SlateUITests/ SlatePresentationTests/
Scripts/
  build.sh test.sh check-layers.sh layer-exceptions.txt run.sh install.sh generate-vault.sh
docs/
  SPEC.md STORAGE-FORMAT.md ARCHITECTURE.md UX.md ROADMAP.md PLAYBOOK.md BOOTSTRAP.md STATUS.md adr/
```

---

## 3. Access and imports

Same as DevHub:

- `package` on every type and member another module uses, including `package init`, `package var body`, `package static let`. Internal for what one module uses alone. `public` only on `AppContainer`, its `init()` and its `NSApplicationDelegate` methods; the CLI target is an executable and needs no `public`.
- A struct built in another module gets an explicit `package init` in declaration order with the same defaults as its stored properties.
- `MemberImportVisibility`: a file that uses a member from another module imports that module.
- Domain, Data, Mocks, TestSupport and CLI never write `nonisolated` on a type. UI, Editor, Presentation and Composition are MainActor by module default.
- Never `MainActor.assumeIsolated`. `@unchecked Sendable` only for a class that guards its own state with a lock or a serial queue (the spies, `InMemoryKeyValueStore`, `ChangeCoalescer`).
- One top-level type per file; the file name is the type name; `<Type>+<Concern>.swift` for extensions. Exceptions by case: a `private` helper under about 30 lines next to its only user, a protocol with one trivial implementation, a `private enum Keys`. Everything else is listed in `Scripts/layer-exceptions.txt` with a reason. A file over about 300 lines gets split.
- No comments. No `.shared`. No singletons.

---

## 4. Domain

### 4.1 Models (value types)

| Type | Fields |
|---|---|
| `NoteSummary` | `id`, `path`, `space`, `stem`, `title`, `type`, `status`, `ticket`, `pinned`, `created`, `updated`, `preview`, `openTodos`, `attachmentCount`, `hasCode`, `hasImage`, `inCloud`, `inConflict`, `headerOpaque` |
| `NoteDocument` | `id`, `path`, `header: NoteHeader`, `body: String`, `hash: ContentHash`, `rawHeader: String?` (set when opaque) |
| `NoteHeader` | the known keys of `STORAGE-FORMAT.md` 2.2 as optionals, plus `unknownLines: [String]` |
| `NoteDraft` | `title`, `type`, `space`, `bodyOverride: String?`, `header fields` |
| `NoteType` | `name`, `title`, `icon`, `defaultSpace`, `fields`, `titlePattern`, `branchPattern`, `statuses`, `doneStatuses` |
| `Space` | `folder`, `icon`, `defaultType`, `noteCount` |
| `TodoItem` | `noteID`, `line`, `text`, `isDone`, `due` |
| `Attachment` | `file`, `relativeLink`, `kind` (`image`, `file`) |
| `Link` | `kind` (`wiki(target, alias, heading)`, `url`, `pattern(id)`), `range` |
| `SearchQuery` | `terms: [String]`, `phrases: [String]`, `filters: [SearchFilter]`, `excludes` |
| `SearchHit` | `summary`, `snippet`, `matchRanges`, `score` |
| `VaultChange` | enum: `.paths(Set<VaultPath>)` for changed, new or removed notes, `.rescan` for folder, config and template changes. The reindex reads the disk for each path, so the kind of change is not needed |
| `CloudStatus` | `local`, `current`, `downloading(progress)`, `notDownloaded`, `conflict(count)` |
| `ConflictVersion` | `id`, `modified`, `deviceName`, `size` |
| `Snapshot` | `hash`, `date`, `message` |
| `TrashItem` | `path`, `originalPath`, `trashedAt` |
| `LinkPattern`, `SmartView`, `ActionDefinition`, `IssueDetails` | per `STORAGE-FORMAT.md` section 7 |
| `SpaceIcon` | ADR 0033: the 16 icons a person can pick for a top-level folder, `symbol` (the SF Symbol name kept in `spaces.json`) and `name` (`star`); `named(_:)` takes either. `FolderIcon` in Presentation keeps the titles |
| `SpacePlace` | ADR 0033: `.before(SpaceName)`, `.after(SpaceName)`, `.first`, `.last` |
| `VaultEdit`, `VaultEditPlan` | ADR 0033: one change of the notes folder (`folder.new`, `folder.rename`, `folder.move`, `folder.delete`, `folder.look`, `folder.order`, `note.move`, `note.rename`, `note.trash`, `note.restore`, `note.pin`, `file.move`, `file.rename`, `file.trash`; `kind` is the name of the step) and a list of them |
| `VaultTree` | ADR 0033: a picture of the notes folder for the planner: the spaces config (look, order, projects, the default folder), the sub-folders, the notes, the other files, the original paths of the trashed notes, and `noteTexts`: the text of the notes a plan moves and of the notes that link to them (C5) |
| `NoteMoveMap`, `LinkRewriteReport`, `MoveOutcome<Value>` | ADR 0033 C5: the old and new path of each moved note (lookup by path and by top-level folder and stem, without regard to case); the notes whose links changed and those that could not be written; a move result with its `LinkRewriteReport` |
| `VaultEditPreview`, `VaultEditReport` | ADR 0033: per step the resolved step, the refusal or the result, `from`, `to`, the numbers of notes and files and `linksChanged`; the report adds `result` (`done`, `would run`, `refused`, `not run`) and `versions` (`kept`, `off`) |

Models hold no `Color`, no SF Symbol chosen by the app (an icon name read from a config file is data and stays), no display strings.

### 4.2 Values

`NoteID` (UUID string), `VaultPath` (relative path with `/` separators, never absolute, knows its `space`, `stem`, `depth`, `folder`), `SpaceName`, `Stem`, `ContentHash` (SHA-256 hex), `TicketKey` (validated by the pattern from Settings), `BranchName`.

### 4.3 Ports

Protocols with `async throws` methods. Long work returns `AsyncStream`. A port never exposes a file descriptor, SQL, a command line or raw output.

| Port | Methods | Live implementation |
|---|---|---|
| `VaultFileStore` | `enumerate() -> [FileMeta]`, `enumerateFiles() -> [FileMeta]` (files that are not notes, at any depth inside the top-level folders), `read(VaultPath) -> FileContents` (bytes, hash, meta), `meta(VaultPath) -> FileMeta?`, `write(VaultPath, data:, expected: ContentHash?) -> WriteResult` (`.written(hash)`, `.conflict(diskHash:)`), `create(VaultPath, data:) -> ContentHash` (fails when the file exists), `move(from:to:)`, `fileNames(inFolder:)`, `folders() -> [FolderPath]` (every sub-folder below the top-level folders, not `_` or hidden ones), `createFolder(FolderPath)`, `moveFolder(from:to:)`, `removeFolder(FolderPath)` (removes an empty folder, moves a folder with other files to the macOS Trash), `files(in: FolderPath) -> [FileMeta]` (files that are not notes, directly in the folder), `importFile(URL, into:) -> VaultPath`, `trashFile(VaultPath) -> URL` (to the macOS Trash), `restoreFile(URL, to:)`, `importFolder(URL, into:) -> FolderImport` (copies every visible file, keeps files already there, finds the git repository above the source) | `FileVaultStore` (an actor) |
| `SearchIndex` | `summaries(space:)`, `summary(id:)`, `fileStates() -> [VaultPath: IndexedFileState]`, `upsert(IndexedNote)`, `upsert(contentsOf:)`, `updateState(_:for:)`, `remove(path:)`, `search(SearchQuery, limit:) -> [SearchHit]`, `notes(named:)`, `notes(withTicket:)`, `notesLinking(to:)`, `tags() -> [TagCount]`, `todos(isDone:)`, `fileStamps() -> [VaultPath: FileStamp]`, `upsert(files:)`, `removeFile(path:)`, `searchFiles(SearchQuery, limit:) -> [FileHit]` (ADR 0020), `reset()` | `GRDBSearchIndex` (M3; `MemorySearchIndex` was removed). The spy and the mock answer `search` with `SearchMatchPolicy` and `searchFiles` with `FileIndexPolicy` |
| `IndexedNoteBuilding` | `build(NoteDocument) -> IndexedNote` (the document carries its meta and hash; uses swift-markdown), `text(ofFile:data:) -> String?` (UTF-8 text or the text of a PDF through PDFKit) | `IndexedNoteBuilder` |
| `VaultWatching` | `changes() -> AsyncStream<VaultChange>` | `FSEventsVaultWatcher` |
| `AttachmentStore` | M2: `fileNames()`, `write(Data, named:)` and `copy(URL, named:)` (both fail when the name exists), `size(of:)`, `externalSize(URL)`, `url(for:)`. Naming and links are `AttachmentPolicy`; the use cases pick the name. M5 adds `moveToTrash(file)` | `FileAttachmentStore` |
| `TrashRepository` | `trash(VaultPath, at: Date) -> TrashItem`, `restore(TrashItem) -> VaultPath`, `items()`, `delete(TrashItem)` (M5: to the macOS Trash with `FileManager.trashItem`; the use case picks the items) | `FileTrashRepository` |
| `TemplateRepository` | `body(for: String) -> String` (type name; a missing file falls back to `BuiltInTemplates`), `ensureDefaults()` | `FileTemplateRepository` |
| `VaultConfigRepository` | S5 adds `agentPermissions()` and `saveAgentPermissions(_:)` (`.slate/agents.json`). M1: `spaces() -> SpacesConfig` (folders on disk merged with `spaces.json`), `saveSpaces(SpacesConfig)`, `types() -> [NoteType]` (built-ins plus `.slate/types/`), `ensureDefaults()` (writes `spaces.json` when missing and moves quick notes to `Drafts` once, ADR 0030). M4 adds `linkPatterns()`, `views()`, `actions()` and tracker settings for the defaults | `FileVaultConfigRepository` |
| `JournalStore` | `save(JournalEntry)`, `entry(for:)`, `clear(_:)`; one JSON file per note in `<support>/journal/` | `FileJournalStore` |
| `ScreenCapturing` | `capture(CaptureMode, to: URL)`; success is a file larger than zero bytes, checked by `AttachScreenshotUseCase` | `ScreencaptureTool` |
| `HistoryRepository` | `isAvailable()`, `ensureRepository()`, `snapshot(message:) -> Bool`, `history(of:) -> [Snapshot]`, `contents(of:at:) -> Data` (raw bytes), `push(to:)` (with `--force` once after a clear; stores the pushed commit), `lastSnapshot()`, `renameLastSnapshot(to:)`, `lastPushedHash()`, `changes(in: FolderPath?, limit:) -> [SnapshotChange]`, `clear(FolderPath?)` (ADR 0015) | `GitHistoryRepository` (an actor, `<support>/history.git`) |
| `CloudStatusProviding` | `status(of: VaultPath) -> CloudStatus`, `startDownload(VaultPath)`, `conflictVersions(VaultPath) -> [ConflictVersion]`, `keep(version:, for:)`, `isCloudFolder(URL) -> Bool` | `UbiquityStatusProvider` |
| `LinkTitleFetching` | `title(for: URL) -> String?` (2 s timeout) | `URLSessionLinkTitleFetcher` |
| `IssueTrackerClient` | `issue(_:) -> IssueDetails`, `currentUser()` | `JiraIssueClient` (REST v3, basic auth, 5 s) with `JiraIssueParser` |
| `SecretStore` | `secret(for:)`, `setSecret(_:for:)`, `removeSecret(for:)` | `KeychainSecretStore` (generic password, service `local.slate.app`) |
| `KeyValueStore` | `string/bool/int/data(forKey:)`, setters | `UserDefaultsKeyValueStore` |
| `Clock` | `now() -> Date`, `timeZone` | `SystemClock` |
| `ActionRunning` | `run(command, environment:, workingDirectory:) -> ActionResult`; `/bin/zsh -c`, 60 s limit | `ShellActionRunner` |
| `NoteExporting` | `html(title:body:)`, `pdf(title:body:)`, `saveToDownloads(_:fileName:)`, `copyToDownloads(_:)`, `temporaryFile(_:fileName:)` (a copy for Quick Look of an old version) | `NoteExporter` (System, AppKit for the PDF) over `HTMLExporter` (Export, swift-markdown) |
| `WorkspaceOpening` | `open(URL)`, `reveal(URL)`, `quickLook(URL)` | `WorkspaceOpener` |
| `CommandRecording` | `record(CommandRecord)` | `ActivityLog` conformance in Presentation |
| `AgentChangeLog` | `record(AgentChange)`, `changes(after: Date)`; written by `slate mcp`, read by the app for the Activity line "Changed by an agent" (S5) | `FileAgentChangeLog` (an actor, `<support>/agent-changes.jsonl`, the last 200 lines) |
| `AppliedPlanLog` | `record(AppliedPlan)`, `plans()` (oldest first), `remove(id)`: the applied plans with their reverse steps (ADR 0033 C6). `AppliedPlan.kept` is 20 | `FileAppliedPlanLog` (an actor, `<support>/applied-plans.json`; the steps in the format of `VaultEditPlanCodec`, any icon symbol allowed) |
| `AssistantRunning` | `ask(String) -> String`: one question to Claude with no tools (ADR 0027) | `ClaudeAssistant` (`Assistant/`, `claude -p` through `ShellRunner.runCancellable`, the message on standard input) |
| `RepositoryInspecting` | `inspect(URL) -> RepositoryInfo?`: the checkout root, the main checkout (for a git worktree), the `origin` remote and the current branch (S9, ADR 0014) | `GitRepositoryInspector` (`git rev-parse`, `remote get-url`, `branch --show-current` through `ShellRunner`) |

`Ports` (Domain `Assembly/Ports.swift`) is a struct with one property per port. `Ports.live(root:keyValues:)` in Data (later milestones add the Application Support folder, the shell and the recorder), `Ports.mock()` in Mocks, `Ports.spies(keyValues:)` in TestSupport (the key-value store defaults to `SpyKeyValueStore`).

The code has twenty-five ports: `keyValues`, `files`, `index`, `builder`, `watcher`, `trash`, `templates`, `config`, `clock`, `attachments`, `capture`, `workspace`, `loginItem` (M4), `system` (M4, the Doctor checks), `history`, `journal` (M5), `actions`, `exporter` (M6), `secrets`, `tracker` (M7), `agentChanges` (S5), `repositories` (S9), `updater` (ADR 0023), `assistant` (ADR 0027) and `appliedPlans` (ADR 0033). `Ports.live(root:support:keyValues:recorder:)` throws when the index cannot open, builds one `ShellRunner` with the recorder, and opens `index.sqlite` in the support folder (`VaultSupportFolder.url(for:)`, `~/Library/Application Support/Slate/<vault-id>/`). The spies are in-memory fakes that also record their calls, so use case and store tests run without a disk.

### 4.4 Policies (pure, `enum XPolicy { static func … }`)

| Policy | Does |
|---|---|
| `StemPolicy` | `stem(forTitle:)`, `unique(_, among:)` per `STORAGE-FORMAT.md` 3.1 |
| `SlugPolicy` | branch slug, `renderBranch(pattern:, ticket:, title:)` |
| `TitlePolicy` | `titlePattern` rendering, split `ABC-123 Title` into ticket and title using the tracker regex |
| `WikilinkPolicy` | `targets(in:)`, `parse(_:)`, `rewrite(_:from:to:)`, `resolve(_:candidates:from:)` |
| `MarkdownText` | prose lines of a body (fences skipped, line numbers kept, inline code ranges) for the line-based policies |
| `TagPolicy`, `CompletionPolicy`, `SearchMatchPolicy`, `SearchHighlightPolicy`, `IndexFactsPolicy`, `VaultIdentityPolicy`, `AppBuildPolicy` | inline and merged tags; note name and tag completion; in-memory matching and ranking for the spy, the mock and the CLI fallback; match ranges and the title score; the index facts of a note without swift-markdown; the vault id; which build is the installed app (ADR 0031 point 13) |
| `TodoLinePolicy` | `parse(line) -> TodoItem?`, `toggle(line) -> String`, `cycle(line) -> String` |
| `SectionAppendPolicy` | `append(text, toSection:, in body:) -> String` per `STORAGE-FORMAT.md` 4 |
| `DailyPolicy` | `stem(for date)`, `logLine(time, text)`, `carryOver(from previousBody) -> [String]` |
| `TemplateRenderer` | placeholders, `{{cursor}}` offset |
| `SearchQueryParser` | text → `SearchQuery` |
| `ConflictPolicy` | `decide(loadedHash, diskHash, isDirty, ownWrites) -> .ignore | .reload | .conflict` |
| `AttachmentPolicy` | attachment file names, unique names, relative links, Markdown for an image or a file, link → vault path |
| `NoteLinkRewritePolicy` | ADR 0033 C5, `STORAGE-FORMAT.md` 3.5: `rewrite(text, at:, now:, moves:)` gives relative Markdown links to `.md` files and `[[Space/Stem]]` links the new path, in the moved note and in the notes that link to it, outside code; a link that still points right is left as written. `relativePath(from:to:)` |
| `LinkPatternPolicy` | `matches(body, patterns, excluding code ranges) -> [Link]`, `shortForm(for url, patterns)` |
| `PreviewPolicy` | the plain text of a note body (ADR 0032): blocks without Markdown marks; the preview (no code, joined by ` · `, first 200 characters) and the search text for `notes_fts.body` (one block per line) |
| `TrashRetentionPolicy` | which items are due for purge |
| `HeaderDefaultsPolicy` | header defaults per type and space |
| `SlackFormatPolicy` | Markdown → Slack text (F6) |
| `AgentPathPolicy` | S5: a path or folder from an agent → `VaultPath` or `FolderPath`; rejects `..`, paths outside the vault, `.` and `_` folders |
| `AgentGuide` | S5: the text of the `CLAUDE.md` / `AGENTS.md` block, its markers and the registration line |
| `ImageTypePolicy` | S5: PNG, JPEG, GIF, WebP or HEIC from the first bytes |
| `NoteLinkPolicy` | S5: `slate://open?id=<id>` for Copy Link and `open_in_slate` |
| `VaultEditPlanner` | ADR 0033: `preview(plan, tree:)` checks each step on the tree in memory, so a later step sees an earlier one; it resolves names without regard to case, keeps the rules of the app (the default folder, projects, protected folders, free names) and gives a refusal sentence (`VaultEditError`, `VaultError`) or the result per step. It is the dry run. Each step also gets its `reverse` steps and a `warning` when undo cannot help (`VaultEditPlanner+Reverse`); `preview(plan, tree:, undoing: true)` is the undo mode: any icon symbol, a folder delete only when the folder is empty, a missing folder made before a move back. With `noteTexts` in the tree, a move, a rename or a delete runs `NoteLinkRewritePolicy` on those texts and lists the changed notes in `linksChanged` (`VaultEditPlanner+Links`) |
| `SpaceOrderPolicy` | ADR 0033: the place of a top-level folder inside its group (folders or projects): `reordered(_:moving:to:)`, the neighbour for a move by one (`place(of:by:in:)`), the position shown in a list |

Every policy has a test file with fixtures.

### 4.5 Use cases (`struct XUseCase: Sendable`, ports as `let`, one entry point)

| Use case | Ports | Does |
|---|---|---|
| `CreateNoteUseCase` | config, templates, files, index, builder, clock | type defaults, title and ticket split, unique stem, template render, write, index, returns the document and the caret offset |
| `SaveNoteUseCase` | files, index, builder, journal, clock | encode, `updated` only when changed, coordinated write with expected hash, index upsert, journal clear; returns `.saved(hash)` or `.conflict(diskHash)` |
| `RenameNoteUseCase` | files, index, builder, save, snapshot | per `STORAGE-FORMAT.md` 3.3, returns `RenameReport` (the save result, rewritten files, failures). A wikilink is rewritten only when it resolves to the renamed note (`WikilinkPolicy.resolve`); Markdown links to the old file follow through `NoteLinkRewritePolicy`. A version is kept before the first linking note changes |
| `MoveNoteUseCase` | files, index, builder, links | move into a folder or sub-folder, unique stem, links follow (`RewriteNoteLinksUseCase`), index update of the note and of the notes whose links changed. `executeWithLinks` also returns the `LinkRewriteReport` |
| `RewriteNoteLinksUseCase` | files, index, snapshot | ADR 0033 C5: `notes(in:)` and `linkingNotes(to:)` run before a move (the index per stem; more than 300 stems read every note); `execute(moves, linking:)` after it reads those notes, rewrites links into `_attachments/` (`AttachmentPolicy`) and between notes (`NoteLinkRewritePolicy`), keeps a version when a note changes, writes with the expected hash and returns a `LinkRewriteReport` |
| `DeleteSpaceUseCase` | files, config, move | refuses the quick note folder; moves every note of the folder to the quick note folder, removes the folder and its entry; returns a `SpaceDeletion` for Undo |
| `RestoreSpaceUseCase` | files, config, move | Undo of a deletion: the folder and its entry come back at the same place, notes that are still where the deletion put them move back (through `MoveNoteUseCase`, so image links follow) |
| `CreateFolderUseCase` | files | a sub-folder inside a folder; the name follows `SpaceNamePolicy`, unique among its siblings (ADR 0011) |
| `RenameFolderUseCase` | files, reindex, links | renames a sub-folder (not a top-level folder), even by case only, links follow, then reindexes |
| `RenameSpaceUseCase`, `MoveFolderUseCase` | files, config, reindex, links | rename a top-level folder; move a folder into another one or to the top level (with `undo`). Both keep `spaces.json` in step, let links follow and reindex. `executeWithLinks` also returns the `LinkRewriteReport` |
| `DeleteFolderUseCase` | files, move | moves every note in the sub-folder and below to its parent, removes the folder; returns a `FolderDeletion` for Undo |
| `RestoreFolderUseCase` | files, move | Undo: makes the folders again and moves the notes back to their old paths |
| `SetProjectUseCase` | config | ADR 0014: sets or removes the `project` object of a top-level folder, switches between the plain folder icon and `shippingbox.fill`, makes a new project writable for agents |
| `CreateProjectUseCase` | createSpace, setProject | A new top-level folder that is a project from the start |
| `StartTaskUseCase` | files, config, create, keyValues | ADR 0014: in a project only; splits the ticket from the title, makes the task folder (a taken name gets a number) and an active task note with ticket and branch; ADR 0019: an optional sub-folder of the project to make the task folder in, a folder outside the project is refused |
| `SetTaskStatusUseCase` | files, updateHeader | Sets `status` of a task note; refuses a note without `type: task` |
| `ImportFolderUseCase` | files, config, createProject, setProject, reindex | ADR 0014: copies a folder from outside into a new project (a hidden folder such as `<repo>/.slate` is named after its parent), links the git repository that holds it, reads the index again; the source does not change |
| `LinkRepositoryUseCase` | config, repositories, setProject | Stores the main checkout of a repository (first in the list) and its remote in the project |
| `FindProjectUseCase` | config, repositories | The project of a directory: a linked path that holds it, the main checkout of its worktree, or the same remote (`ProjectLookupPolicy`); or a project by name |
| `ProjectTasksUseCase` | files, index | The task notes of a project at any depth below its root (ADR 0019), with status, ticket and branch, newest first |
| `FindTaskUseCase` | config, projectTasks | A task by note id, note path, folder, ticket or title, across all projects |
| `LogProgressUseCase` | append, clock | A `- **yyyy-MM-dd HH:mm** text` entry under `## Log` of a task note (`TaskLogPolicy`) |
| `ClearHistoryUseCase` | history | ADR 0015: clears the history of a folder or of everything; refuses without git |
| `RestoreFileVersionUseCase` | history, files | Takes a version of the current file, then writes the old bytes of any file back |
| `OpenTargetUseCase` | index, create | `slate://open` by id, title or ticket; `.found`, `.created` (a ticket without a note) or `.missing` |
| `TrashNoteUseCase`, `RestoreNoteUseCase`, `PurgeTrashUseCase` | trash, index, clock | |
| `QuickCaptureUseCase` | create, append (as nested use cases) | capture input → new note or Today line |
| `EnsureDailyNoteUseCase` | index, files, create, clock | today's note, carry-over block |
| `AppendToNoteUseCase` | index, files, builder, ensureDaily, clock | target by `today`, `ticket`, `id` or `path`; creates a task note for an unknown ticket; section append |
| `AttachScreenshotUseCase` | capture, attachments, clock | temp file → attachment → Markdown to insert, `nil` when cancelled |
| `ImportAttachmentUseCase` | attachments | data or file → Markdown |
| `ReindexVaultUseCase` | files, index, builder, cloud | full or paths; compare `(mtime, size)` then hash; then the other files of the folders (ADR 0020): compare `(mtime, size)`, read 16 at a time, text by `FileIndexPolicy` and the builder; reports progress through an `AsyncStream<IndexProgress>` |
| `ToggleTodoUseCase` | files, index, builder | edit one line in a file by number, coordinated |
| `SnapshotHistoryUseCase` | history, clock, kv | throttle, snapshot when dirty, optional push, an optional message (`agent: <tool> <title>`) |
| `SaveVersionUseCase` | history, kv, snapshot | ADR 0015: a snapshot with `version: <name>`; with nothing new, renames the last agent version that is not pushed yet |
| `AgentGuideWriter` | files | S5: writes the agent block into `CLAUDE.md` and `AGENTS.md`, keeps the text outside the markers, writes only on a change |
| `RestoreVersionUseCase` | history, save | write the old content through `SaveNoteUseCase` |
| `RunActionUseCase` | actions, files, index | environment from the note, output routing |
| `CleanAttachmentsUseCase` | index, attachments | unreferenced files to trash |
| `ReadVaultTreeUseCase` | files, config, trash, links | ADR 0033: reads the `VaultTree`; `execute(for: plan)` also reads `noteTexts` for the notes the plan moves and the notes that link to them |
| `ApplyVaultEditsUseCase` | readTree, `VaultEditSteps`, snapshot | ADR 0033: `preview(plan)` and `execute(plan, dryRun:, message:)`. A refused step or a dry run writes nothing. Else it keeps a version, runs each step through the use cases of the app (`VaultEditSteps`: `CreateSpace`, `CreateFolder`, `RenameSpace`, `RenameFolder`, `MoveFolder`, `DeleteSpace`, `DeleteFolder`, `SetSpaceLook`, `ReorderSpace`, `MoveNote`, `RenameNote`, `TrashNote`, `RestoreNote`, `UpdateHeader`, `MoveFile`, `trashFile`), stops at the first step that fails on disk, and keeps a version with the message. The reverse steps of the steps that ran go into `AppliedPlanLog` under an id from the clock, returned as `undo`. Used by the CLI and `slate mcp` |
| `UndoPlanUseCase` | appliedPlans, readTree, applyEdits, snapshot | ADR 0033 C6: `plan(id?)` (the last or the named plan), `preview(plan)` in undo mode, `execute(id?, dryRun:)`: a refused step is `skipped`, the others run as steps of `ApplyVaultEditsUseCase`, a version before and after; the plan leaves the log unless a step failed on disk |
| `SetSpaceLookUseCase`, `ReorderSpaceUseCase` | config | ADR 0033: read `spaces.json` fresh, change the colour, the icon or the place of one top-level folder, save. `VaultStore` uses them too, so the app keeps a change made by a command a moment before |
| `MoveFileUseCase` | files | ADR 0033: moves or renames a file that is not a note (`FileNamePolicy.renamed` keeps the extension); refuses a taken name without regard to case and a name ending in `.md`. `FolderFilesStore.commitRename` uses it |
| `ResolveConflictVersionUseCase` | cloud, files, index | keep current, keep other, keep both |

A one-step action (search, list, load) is not a use case: the store calls the port. Use cases never log, toast or touch UI state.

### 4.6 The guide (ADR 0033)

`SlateGuide` in `SlateDomain/Guide/` is the guide for the owner: 17 topics (`start`, `folders`, `look`, `notes`, `editor`, `search`, `keys`, `quick-note`, `files`, `projects`, `versions`, `agents`, `cli`, `format`, `settings`, `updates`, `limits`). `SlateGuide.swift` holds the list, the index and the lookup (`topic(_:)`, which throws `GuideError.unknownTopic` with the list of topics); each topic is one `SlateGuide+<Topic>.swift` file with an id, a title, a one-line summary and the Markdown text. The text is Swift code, so it is inside the `slate` binary and always has the version of the installed Slate. `slate docs [topic]` (`DocsCommand`, `--json`) and the MCP tool `slate_guide` (`MCPToolRunner+GuideTools`) print it; `slate docs` needs no notes folder.

The guide describes the app as it is on `main`, in plain English. Tests keep it equal to the code: `SlateGuideTests` (every topic has text, the ids, every reference to another topic names one that exists, `look` names every `SpaceColor` and `SpaceIcon`, `format` names every `NoteHeader.knownKeys`, no topic names a parked screen of `SPEC.md` 0.9), `DocsCommandTests` (the topic `cli` names every visible command of `SlateCommand`, the topic `agents` names every tool of `MCPToolCatalog`, the index and `--json`), `MCPGuideToolTests`, and `GuideKeysTests` (every key of the built main menu, and the keys the window handles, are in the topic `keys`). A change the owner can see updates its topic in the same commit (`update-docs`).

---

## 5. Data

- A live implementation is named by its technology: `FileVaultStore`, `GRDBSearchIndex`, `FSEventsVaultWatcher`, `GitHistoryRepository`, `ScreencaptureTool`, `UbiquityStatusProvider`, `KeychainSecretStore`, `URLSessionLinkTitleFetcher`, `JiraIssueClient`.
- Every implementation takes what it needs in `init`: the vault URL, the Application Support folder, `ShellRunner`, a `KeyValueStore`. No implementation builds another. No `.shared`.
- `NSFileCoordinator` only in `Files/`. `Process` only in `ShellRunner.swift`. `UserDefaults` only in `UserDefaultsKeyValueStore.swift`. `NSWorkspace` and AppKit only in `System/`. GRDB only in `Index/`. `Markdown` (swift-markdown) only in `Index/IndexedNoteBuilder.swift` and `Export/`.
- Parsers are pure, in their own files, with private DTOs: `FrontmatterParser` lives in Domain (`Codec/`) because the CLI and the app both need it and it has no dependency; `GitLogParser`, Jira DTOs live in Data.
- `ShellRunner` is DevHub's: an `actor`, `/usr/bin/env` launch, reads on a dedicated queue, streaming with cancellation, every run reported to `CommandRecording`. Copy it (`PLAYBOOK.md` section 7).
- The watcher's own-writes filter: `FileVaultStore` records `(path, hash, date)` of each write in a small shared `OwnWrites` object; `FSEventsVaultWatcher` drops an event whose path has an own write within two seconds and the same hash on disk.

---

## 6. The editor module (revision 2, ADR 0008)

### 6.1 Contract

```swift
package struct RichTextEditorView: NSViewRepresentable {
    package init(
        markdown: Binding<String>,              // the note body; the editor reads it and writes it back
        configuration: EditorConfiguration,     // text size (base 15), colours, image height limit
        commands: EditorCommands,               // shared with the format bar
        focus: EditorFocusRequest? = nil,       // token, at the start or at the first of some words
        insertion: EditorInsertion? = nil,      // token and Markdown blocks to insert at the caret
        handlers: EditorHandlers = EditorHandlers()
    )
}

package enum MarkdownReader { static func read(_ markdown: String) -> NSMutableAttributedString }
package enum MarkdownWriter { static func write(_ text: NSAttributedString) -> String }

package struct EditorHandlers {
    var didEndEditing: () -> Void
    var resolveImage: (String) -> URL?             // relative link → file URL
    var openLink: (EditorLink) -> Void              // .url(String) or .wiki(String)
    var attachment: (String, AttachmentAction) -> Void   // Quick Look, open, reveal, copy image
    var pasteImage: (Data, String) -> Void          // bytes, extension; the host inserts the link
    var pasteFiles: ([URL]) -> Void
    var requestScreenshot: (ScreenshotKind) -> Void
}

@Observable package final class EditorCommands {
    package internal(set) var state: EditorStyleState   // paragraph kind, inline flags, link, canFormatText
    package func perform(_ command: EditorCommand)       // style, list, quote, inline, link, image, divider, screenshot, indent
    package func flush()                                  // writes pending Markdown into the binding now
    package func focus()
}
```

`EditorMenuActions` holds the selectors of the Format menu; `RichTextView` answers them.

### 6.2 Rules

- TextKit 2 only; never read `textView.layoutManager`. Rich text mode (`isRichText = true`), no font panel, no automatic substitutions, undo on.
- The model: one paragraph per block, separated by `\n`. A line break inside a block (a soft break, a line of code or of a raw block) is U+2028. Images, file cards and dividers are one U+FFFC character with an attachment. The `slate.*` attributes are the single truth: `slate.block`, `slate.indent`, `slate.done`, `slate.language`, `slate.imagePath`, `slate.imageAlt`, `slate.filePath` and `slate.fileName` (a file card, ADR 0026), `slate.group` (which list or quote a paragraph belongs to), `slate.quoted` (a list item or a list image inside a quote; it shares the group and the `slate.callout` of the quote, ADR 0025), `slate.firstNumber` (the start of a top-level numbered list when it is not 1), `slate.inline` (bold, italic, strikethrough, code as bits), `slate.href` (`wiki:` prefix for a wikilink), `slate.hardBreak`, `slate.listNumber`.
- `SlateEditor/Markdown/Export/` turns Markdown into Jira wiki markup (`JiraMarkup`) and Slack text (`SlackMarkup`, `SlackHTML`) for Copy for Jira and Copy for Slack; `RichTextController+CopyExport` writes the result to the pasteboard.
- `SlateEditor/Markdown/` holds the reader and the writer, both pure. The reader uses swift-markdown with `.disableSmartOpts`; anything outside `STORAGE-FORMAT.md` section 11 becomes a raw block sliced from the source. `write(read(x)) == x` for files Slate wrote; the tests run a fixture set and random documents.
- The storage holds the real fonts. `RichTextStyler` derives fonts, paragraph styles and attachments from the `slate.*` attributes; after an edit the controller restyles the edited paragraphs and the list around them (numbers in one pass).
- Commands go through `replace(_:with:selection:)`: `shouldChangeText`, `replaceCharacters`, `didChangeText`, so undo works. The editor has its own `UndoManager`.
- `RichLayoutFragment` draws the bullet, the number, the round checkbox, the quote bar and the code and raw backgrounds. A list item inside a quote has a second decoration, `quoteFrame` (the quote bar or the callout tint), drawn under its marker. A click on a checkbox toggles `slate.done`. A callout band leaves half of the 6 pt gap above its title line and below its last line and rounds those corners (`Styling/CalloutBand`, a pure rule). The fragment learns that it is the last line of its callout when it is made (`isCalloutEnd`, from the next paragraph through `ParagraphDecoration.continuesCallout`). TextKit keeps the fragment of an unchanged paragraph after an edit below it, so `textStorage(_:didProcessEditing:…)` checks the paragraph before the edit and updates and re-lays it when its callout now ends or goes on.
- Look (ADR 0031 point 7): `SlateEditor` cannot import `SlateUI`, so `EditorMetrics` holds the token values the editor's own AppKit controls use (spacing, radii, control sizes, the fonts of controls as cached `NSFont` and symbol configurations, the floating shadow, the 120 ms motion). `EditorColors` adds the page colour and the hover, press, selection, warning, overlay and handle fills of the tokens, with defaults, so Presentation passes `.system` as before. `SlatePresentationTests/Shared/EditorMetricsTests` checks that the numbers equal the tokens. `Core/EditorFloatingStyle` is the one floating look of the link bar (with its link card) and the `[[` list: the page colour, the panel radius, a 0.5 pt outline and the floating shadow with a fixed `shadowPath`. The editor's small overlay buttons are `TextBlockButton` (Quick Look and Save of a diagram), `CodeCopyButton`, `ImageSaveButton` and `ImageResizeHandle`; the name `Block…` belongs to the shared blocks of `SlateUI`.
- Mermaid diagrams (ADR 0024): a code block with the language `mermaid` gets its picture from `DiagramCache`, drawn by `MermaidRenderer` in a hidden web view. The styler puts the picture and its height in `slate.diagram` and `slate.diagramArea`, adds the height to `paragraphSpacingBefore`, and hides the code (`slate.diagramHidden`) unless the caret is in the block. While a diagram is not drawn yet, its area has the last height the styler drew for the same source in this session (`DiagramLayout.areaHeight(of:…lastHeight:)`), or 40 pt the first time, so a diagram drawn again does not move the text. `RichLayoutFragment` draws the picture, the error or "Drawing diagram…" in that space. `RichTextController+DiagramActions` finds a diagram under the mouse (`diagramHit`), gives its menu (`DiagramMenu`), shows Quick Look and Save buttons left of Copy Code on hover, and opens Quick Look on a double-click. Each action takes the light picture of the source (from the cache or drawn once), makes a `DiagramExport` (the PDF of the renderer and a PNG at 2x on white) and passes it to `EditorHandlers.diagram`; `EditorStore+Diagrams` writes the PDF to a temporary file for Quick Look and Open, and the PNG to Downloads.
- `publish()` writes the whole document. Up to 12,000 characters it writes at once; above that it waits 250 ms after the last edit. `flush()` (called when editing ends and before the store saves or switches notes) writes at once.
- Performance: the 5,000-line fixture types at about 1.4 ms per key in a debug test build (`RichTextPerformanceTests`, limit 16 ms). It opens in 280 to 350 ms (measured 2026-12-05; it was about 120 ms when the editor was built). The open time and the other known numbers are in ADR 0031 point 12.

### 6.3 Tables (S6, ADR 0009)

- A table is one paragraph that holds one U+FFFC with `slate.block = table` and `slate.table`, a `TableBlock` (`TableModel` plus the source lines as read). `MarkdownWriter` writes the source back when the model still equals what the source parses to, and `TableMarkdown.render` otherwise.
- `SlateEditor/Tables/`: `TableModel`, `TableColumn`, `TableCell` (inline Markdown of the cell), `TableCellIndex` (row 0 is the header), `TableMarkdown` (parse and render with `\|`), `TableLayout` (column widths from the content, at least 60 pt, shrink to the text width; row heights from wrapped text), `TableStyle`, `TableAttachment`, `TableViewProvider`, `TableBlockView`, `TableCellEditor`, `TableMenu`, `TableHost`, `TableSeparatedText`. `Markdown/TableCellText` turns cell Markdown into `slate.inline` text and back.
- Image size (ADR 0013): `Model/ImageSize` reads and writes the `|width` suffix of an alt text. The reader and the writer keep the alt text as it is; `ImageAttachment` and `CellImageAttachment` take the width when they are made, the image menus and `ImageResizeHandle` (a drag grip in the text) change it through the alt text, so every size change is one undo step.
- `SlateEditor/PlainText/`: `PlainTextEditorView` and `PlainTextView`, a TextKit 2 `NSTextView` for plain text files (ADR 0020): one monospaced font, no rich text, the system find bar, undo cleared when the text is replaced from outside.
- `SlateEditor/Find/`: the editor has its own `NSTextFinder` (the text view's `usesFindBar` is off). `NoteFindClient` gives the finder the note as pieces: the text between tables and one piece per non-empty cell, each piece ends with a search boundary (`FindSegments`). The finder reads the pieces on a background queue, so the client keeps a copy under a `Mutex`, rebuilt on the main actor after each edit while the find bar is open and before each find action. `TextSegmentRects` gives the match rectangles: TextKit 2 segments of the text view, or of a cell's text laid out in the cell's text rectangle.
- The styler gives each table paragraph a `TableAttachment`. TextKit 2 hosts its `TableBlockView` through `TableViewProvider`, registered for the file type of tab-separated text. The view draws the grid and the cells; a click puts a `TableCellEditor` (a small TextKit 2 text view) over the cell.
- The model lives in the storage attribute. While a cell is being typed the attachment keeps a live model; a commit (moving to another cell, leaving, a structure change, `flush()`, or 2 s after the last key) replaces the attachment character through `replace`, so each commit is one step of the document's undo. ⌘Z inside a cell first undoes the typing in the cell, then the document.
- Images in cells (S7): `InlineReader` reads an inline image and a `<br>` line break (ADR 0012) only when asked (`inCell`, used by `TableCellText`) as one U+FFFC with `slate.imagePath` and `slate.imageAlt`; `InlineWriter` writes it back as `![alt](path)`. `TableAttachment.display` puts a `CellImageAttachment` thumbnail (80 pt high) on that character. An import for a cell (Image button, screenshot, paste, drop) sets `RichTextController.imageTarget`; the next `EditorInsertion` goes into that cell instead of the text (`insertIntoCell`).
- A table wider than the text scrolls inside its view (`TableBlockView+Scroll`). `scroll(to:)` also places two `TableEdgeFade` views (a gradient from clear to the page colour, 24 pt, no hit testing) on the visible edges that have more content, and clips a cut table to its frame, so nothing is drawn past the fade; a table that fits gets none.
- `RichTextController+Tables` is the `TableHost`: commit, re-layout of the attachment range, leaving the table, delete, the active table for `flush()` and for the format commands (bold, italic, strikethrough and link go to the cell).

## 7. Presentation

### 7.1 Stores (`@Observable final class <Name>Store`, MainActor)

| Store | Owns | Gets in `init` |
|---|---|---|
| `VaultStore` | The folders: create, inline rename, delete with inline confirmation and Undo, reorder, colour and icon (S2); sub-folders: the list from disk, the open state of the tree (saved), create inside, rename, delete with Undo (ADR 0011). `reveal(_:)` opens the parents of a folder and shows it through `Navigator.reveal`, which counts the request so the sidebar and the list scroll to it. Holds the editing and confirmation state of the sidebar and its rows as stored models, `folderRows` and `projectRows` (`FolderTreeRow`, rebuilt only when the folders, the sub-folders or the open state change) | config, files, the space and folder use cases, `KeyValueStore`, `Navigator`, `Toaster`, `ActivityLog`, `AppEvents` |
| `NoteListStore` | summaries, trash items, filter text, the trash confirmation; create, pin, move with Undo, duplicate, trash with Undo, restore. The list source (all, a space, the Trash) and the selection live in `Navigator`. Ready models (ADR 0031): `visibleNotes`, `sections` (the groups of `NoteListGroupMapper`) and `orderVersion` come from one stored `NoteListing`, built again only when its `NoteListKey` changes (summaries, source, sort, filter text, the day); `visibleTrash` is set when the trash items or the filter change; `count(in:)` and `taskNote(in:)` read a `NoteListFolderTable` built once per change of the summaries (direct counts per folder). Rows call it by id (`togglePin(id:)`, `confirmTrash(id:)`, `restoreItem(at:)`, …) | index, trash, use cases (create, updateHeader, move, archive, duplicate, trash, restore), `Navigator`, `Toaster`, `ActivityLog`, `AppEvents`, `KeyValueStore` |
| `FolderFilesStore` | ADR 0014: the files of the open folder that are not notes, the file being renamed; select a file (ADR 0020), Quick Look, Open, Show in Finder, Save to Downloads, Copy Path, import from Finder, rename that keeps the extension and the selection, Move to Trash with Undo | `VaultFileStore`, `WorkspaceOpening`, `NoteExporting`, `Navigator`, `Toaster`, `ActivityLog`, `AppEvents` |
| `SearchStore` files | ADR 0020: `fileResults` from `searchFiles` with the same query and scope as the notes; `open(.file(path))` selects the file | `SearchIndex`, `Navigator` |
| `FileViewerStore` | ADR 0020: the selected file in the right column, as text (`FileKindPolicy`) or as a preview; saves text 0.6 s after the last key with the hash of the last read, reloads on a change on disk, Keep mine and Take theirs on a conflict, flush on quit | `VaultFileStore`, `ActivityLog`, `AppEvents` |
| `VersionsStore` | ADR 0015: the preview of a chosen version (text and diff against now), the versions of a file, the changes of a folder, the clear confirmation; Save Version, Quick Look and Restore of a file version, Clear History of a folder or of everything | `HistoryRepository`, `VaultFileStore`, `NoteExporting`, `WorkspaceOpening`, use cases (snapshot, restoreFileVersion, clearHistory), `Toaster`, `ActivityLog`, `AppEvents` |
| `EditorStore` | open document, `text`, `title`, dirty flag, autosave (500 ms) and title commit (Enter, focus loss, 1.5 s), the title that follows the first body line for a new untitled note, focus requests, conflict state with Keep mine and Take theirs, `pendingSave()` for quit, the place of each note (`+Place`: saved through `NotePlaces` when another note opens, the window hides or Slate quits; restored through `EditorPlaceLink` unless a search, a heading link, a new note or a `slate://` link picks the target). M2 and later: selection, attachment import, link resolution, journal | files, index, use cases (save, rename), `Navigator`, `Clock`, `AppEvents`, `ActivityLog`, `SectionFolds`, `WideNotes`, `NotePlaces`, `EditorCalm` |
| `SearchStore` | M3, `P7`: query text, parsed query, results (title matches at once, the index after 80 ms) in the order shown, one `SearchResultSet` (groups by folder path, files, count, limit line, walk order) built when the hits change, the scope (`listed` or `all`, a property of the search that never changes `Navigator`), the highlighted result (↑ ↓ from the field, Enter opens it). A save of a note in the results updates that row from `SearchIndex.summary(id:)`; it does not run the search again | index, `NoteLookup` (the `NoteListStore`), `Navigator`, `Clock`, `ActivityLog`, `AppEvents` |
| `AssistantStore` | ADR 0027: the built-in and own prompts, the run (asking, answered, failed), Stop, Copy; closes when another note opens. The editor view inserts the answer through `EditorStore.insert` | `AskAssistantUseCase`, config (`assistantPrompts`), `Toaster`, `ActivityLog` |
| `CaptureStore` | draft text, target folder, saving, the notice in the panel (`CaptureNotice`: saved to a folder, failed, draft kept); Services → Add to Slate | `QuickCaptureUseCase`, `Navigator`, `Toaster`, `ActivityLog`, `AppEvents` |
| `HistoryStore` | M5: the history settings, the snapshot loop (every N minutes), the daily Trash purge, the versions of the open note, restore, the quit job, the last snapshot time and the push state; S4: the "Back up to" address (`setRemote`) and "Back up now" (`backUpNow`) | history, `SnapshotHistoryUseCase`, `RestoreVersionUseCase`, `PurgeTrashUseCase`, `KeyValueStore`, `ActivityLog`, `Toaster`, `AppEvents` |
| `SettingsStore` | text size, appearance, Trash days, the login item, the Check-up and Rebuild search | `KeyValueStore`, config, the login item and system ports, index, `ReindexVaultUseCase`, history |

Rules as DevHub: a store never holds another feature's concrete store (lookup protocols in `Shared/`), never imports SwiftUI, never reads `UserDefaults`, never runs a command. `RefreshTask` for refreshes (latest wins). Every failure goes to `ActivityLog`. One `EditorStore` per editor surface (panel, each window, each floating note); two surfaces on the same note stay consistent through `noteSaved` events and the own-writes filter. In v1 the panel and the window share one `EditorStore` (only one of them is open at a time); note windows left with ADR 0007.

### 7.2 Events

`AppEvent` since M1: `indexUpdated`, `spacesChanged`, `vaultChanged(Set<VaultPath>)` (an external edit, a header edit from the list, or links rewritten by a rename), `vaultRescanned`, `noteCreated(NoteID, caret:)`, `noteSaved(NoteID)`, `noteMoved(from:to:)` (move and rename), `noteTrashed(VaultPath)`. M3: `searchOpened(NoteID, words:)` (the editor puts the caret on the first match). Planned: `configChanged(ConfigKind)`, `settingsChanged`, `captureSaved(NoteID)`, `snapshotTaken`. Subscribe in `init`, keep the `SubscriptionToken`. A store ignores the echo of its own post. Add a case only when a second store needs to react.

`VaultChangeFeed` (Shared) is the one consumer of `VaultWatching.changes()`: it runs a full scan when it starts, then the incremental reindex through `ReindexVaultUseCase` for each change, and posts `vaultChanged` and `indexUpdated` (for `.rescan`: `indexUpdated`, `spacesChanged`, `vaultRescanned`). `EditorStore` answers `vaultChanged` and `vaultRescanned` with `ConflictPolicy.decide`: ignore, reload, adopt a header-only change, or conflict. On a rescan a missing file is looked up again by its id, so a rename in Finder keeps the note open.

### 7.3 Rows, mappers, views

`<Row>Model` is a plain `Equatable` struct with display strings, `Tint`, `TagModel`, icon names, flags and ids, plus `static let preview`; `<Row>Mapper` is a pure `static func model(for:)`; the store keeps the ready rows and rebuilds them only when their inputs change; one view per file; a row takes a model and ids and calls the store by id, with no closure made in the parent `body` (ADR 0031 point 12); every row and screen has a `#Preview`.

### 7.4 Windows

`AppWindows` owns: the status item, the one main window (`MainWindow`, an `NSWindow` with the autosave frame name `SlateMainWindow`; the close button hides it, ADR 0016), the capture panel (non-activating `NSPanel`, `PLAYBOOK.md` section 2) and the Settings window. The main window hosts `RootView().inject(assembly)`.

The frame of the main window (ADR 0031, phase `P2`):

- `MainWindow` has an empty `NSToolbar` with the style `.unifiedCompact` and a transparent title bar, so the window buttons sit in the top line of the content. `RootView` ignores the safe area: the content starts at the top edge of the window.
- `RootView` reads only `WindowLayout`. It is split into small views that each read one store: `ShellColumns` (the columns), `ShellShortcuts` and `ShellSpaceShortcuts` (the hidden key buttons), `ShellObservers` (the `onChange` handlers that open a note or a file), `ShellHints`, and `ShellToast` (reads `Toaster`, bottom centre of the page column).
- `ShellColumns` places the sidebar, the list and the page in a `ZStack` by offset (`ShellColumnGeometry`). A column shows and hides with `TokenMotion.layout`; the page keeps its old width during the motion and gets its new width once, when the motion ends, so the note text wraps once. The list stays in the view tree when hidden (the search field and its keys live in it); the sidebar leaves the tree with a move transition.
- `PanelToggles` is the window controls: the folders button and the list button at two fixed places after the window buttons (`TokenLayout.windowButtons`). The toolbar of the first visible column leaves room for them through the environment value `shellToolbarInset` (`ShellColumnGeometry.toolbarInset(at:)`).
- Every column starts with a 44 pt `BlockToolbar`: the sidebar (`SidebarView.topBar`), the list (`NoteListColumn`) and the page (`ShellPageToolbar`: Back and Forward in `ShellHistoryButtons`, the path in `NoteLocationBar`, a centre slot after the path where `EditorView` shows the folded title, and a slot on the right that `EditorView` and `FileViewerView` fill). A double click on a toolbar zooms the window (`zoomsWindowOnDoubleClick()`).
- `ColumnResizer` shows a thin line on hover, sets the cursor with `pointerStyle(.columnResize)` and calls `WindowLayout.resize(_:to:)` per drag step and `finishResize(_:)` at the end, which is the only write to the settings.
- `WindowLayout` keeps the user's choice for the sidebar (`prefersSidebar`, saved) apart from the narrow rule (`isNarrow`, not saved): under `TokenLayout.narrowWindow` (900 pt) the sidebar hides by itself. `showsSidebar` is the visible state; setting it records the user's choice.
- Esc in the main window calls `PresentationAssembly.cancelInWindow()`: it clears an active search and does nothing else.
- Keys (phase `P10`, decision 240): `ShellKeys` (a zero-size view in `RootView`) installs one local key monitor for the window. Tab, ⇧Tab and `⌃Tab` walk the visible columns; with no text input focused, the arrows and Return of the sidebar and the list run `SidebarKeyMove` and `ListKeyMove` and call the store actions of a click. `ShellFocus` keeps the column with the keys and whether the ring shows; rows read it only when they are selected. The page's title and text get the keys through `ShellResponders` (by their place in the window), so the editor views know nothing of it.
- Rows take their click as `BlockRow(action:doubleAction:)`, not as a tap gesture around the row: the block owns the tap, the button trait and the accessibility press. The press look reads `BlockPress`, one local mouse monitor from `PresentationAssembly`, injected as `\.blockPress`.

### 7.5 Tokens

The tokens in `SlateUI/Tokens/` name every size, radius, font, colour, fill, shadow and motion (ADR 0031 point 7; the tables are in `UX.md` section 3). The three planes are fixed greys, not system colours: `TokenColor.planeSidebar` (white 0.935 light, 0.115 dark), `planeList` (0.955, 0.135) and `page` (1.0, 0.19), made with `TokenColor.dynamic(light:dark:)`, an `NSColor` that picks its value from the appearance. Fills are black or white at a small alpha; the selection and drop fills are the system accent (`NSColor.controlAccentColor`) at an alpha per appearance. Text, separator and accent are system colours. `TokenMotion` gives the animations as values (`MotionSpec`) through pure functions, so Reduce Motion is a parameter and has a test.

The old `Theme` names and the old blocks are gone (ADR 0031, phase `P15`). Views use the tokens and the shared blocks of `SlateUI/Blocks/` only. No hex values outside `TokenColor`. Both appearances are checked in previews with `.preferredColorScheme`. `Scripts/check-layers.sh` keeps it so (section 13).

---

## 8. Composition

| Piece | Module | Does |
|---|---|---|
| `Ports` | Domain | struct of every port |
| `Ports.live(root:keyValues:)` | Data | builds every live implementation once, with one shared `OwnWrites` for the file store and the watcher |
| `Ports.mock()` | Mocks | in-memory everything, `MockVault` sample |
| `UseCases(ports:)` | Domain | builds every use case |
| `PresentationAssembly(ports:useCases:kv:…)` | Presentation | builds shared objects and stores in dependency order |
| `PresentationAssembly.preview()` | Presentation | mocks for previews |
| `AppWindows(assembly:)` | Presentation | the main window, Settings, the Quick note panel and the menu bar icon |
| `AppContainer` (app delegate) | Composition | `applicationDidFinishLaunching` launches; `application(_:open:)` takes URLs (queued until the windows exist); `applicationWillTerminate` runs the quit job. M1: reads `vault.path` from `UserDefaults`; without it shows `FirstLaunchWindow` (default `~/Documents/Slate`, or `~/Slate Debug` for a build that is not the installed app; Choose…, Start). Then runs `VaultBootstrap`, builds `Ports.live`, `UseCases`, `PresentationAssembly`, `AppWindows`, writes the default config and templates, and starts the change feed. On `willTerminate` (a selector observer, so it runs on the main actor) it runs `pendingSave()` off the main actor and waits up to 3 s. Later: `ShellRunner`, hotkeys (`KeyboardShortcuts`), `ServicesProvider`, `LoginItem`, `handle(urls:)` |
| `AppBuildPolicy` | Domain (ADR 0031 point 13) | a build is the installed app only with the bundle id `local.slate.app`. `AppContainer` asks it once (`Bundle.main.bundleIdentifier`). Every other build (Debug `local.slate.app.debug`, the picture copy `local.slate.app.shots`): its own support folder `~/Library/Application Support/Slate Debug/<vault-id>/` (`VaultSupportFolder.url(for:build:)`), no `ServicesProvider`, no update check and no default global shortcuts (`PresentationAssembly.start(build:)`), and `~/Slate Debug` as the proposed notes folder. `commandURL(_:)` turns the build's own scheme (`slate-debug://`) into `slate://` before `URLCommandParser` |
| `URLCommandParser` | Domain (M6: pure, shared with the CLI and tested in `SlateDomainTests`) | `URL` → `URLCommand` enum (`new`, `open`, `append`, `capture`, `search`); rejects anything else, and folder names with `/`, a leading `.` or `_` |
| URL handling | Composition, Presentation | `AppContainer.application(_:open:)` parses and passes the command to `AppWindows.handle(_:)`, which shows the panel and calls `NoteListStore.create/open/append`, `SearchStore` or the capture panel |
| `ServicesProvider` | Composition | `@objc addToSlate(_:userData:error:)` → `AppWindows.addFromService` → `CaptureStore.addFromService` → `QuickCaptureUseCase` |
| `CLIContainer` | SlateCLI | `Ports.live` with a `NoopRecorder` and `UseCases`; the folder comes from `--vault`, `SLATE_VAULT` or the app's `vault.path` (`UserDefaultsKeyValueStore(suite:)`). Commands that read the index run an unchanged-files scan first. Opens the app through `open "slate://…"` |

---

## 9. Data flows

### 9.1 Show the window
Status item click, Dock icon or `⌥⌘N` → `AppWindows.showWindow()` (or `toggleWindow()`) → `MainWindow` with `moveToActiveSpace`, `makeKeyAndOrderFront`; the close button calls `windowShouldClose`, which hides the window instead (ADR 0016) → `RootView` `.task(id: openCount)` → `NoteListStore.refresh()` reads `SearchIndex.summaries` (fast, no file reads) → `EditorStore` keeps the last note.

### 9.2 Create a note
`⌘N` → `NoteListStore.createNote(type:)` → `CreateNoteUseCase` (config defaults, template, unique stem, `VaultFileStore.write`, `SearchIndex.upsert`) → event `noteCreated` → `Navigator.select(id)` → `EditorStore.open(id)` reads the file, keeps `loadedHash`, places the caret.

### 9.3 Type and save
Editor `didChange` → `EditorStore.text` changed → journal write (throttled 1 s) → autosave task 500 ms → `SaveNoteUseCase.run(document, expected: loadedHash)` → `.saved(hash)`: `loadedHash = hash`, `noteSaved` → `NoteListStore` updates the row from the index. `.conflict`: `conflictState = .diskChanged`, banner.

### 9.4 External change
FSEvents → `ChangeCoalescer` (300 ms) → `VaultChangeFeed` → own-writes filter → `ReindexVaultUseCase.run(paths)` → `indexUpdated`, `vaultChanged(paths)` → `EditorStore` for an open path: `ConflictPolicy.decide` → reload (not dirty) or banner (dirty). `NoteListStore` refreshes.

### 9.5 Rename
Title commit → `RenameNoteUseCase` → move file, rewrite linking files, index → `noteRenamed` → every `EditorStore` on a rewritten file reloads when not dirty, else banner.

### 9.6 Quick capture
Hotkey → capture panel (non-activating) → Enter → `CaptureStore.save()` → `QuickCaptureUseCase` → the panel shows "Saved to <folder>" for 400 ms and fades; a failed save shows a warning banner in the panel, which stays open with the text.

### 9.7 Search
Keystroke → `SearchStore` → title matches from the in-memory summaries at once → debounce 80 ms → `SearchIndex.search(query)` and `searchFiles(query)` (the space filter of a listed scope; a sub-folder filters the hits after) → `SearchResultMapper` groups the hits by folder path and builds the row models once → `SearchResultsView` shows them lazily; `SearchMatchText` marks the words only in rows on screen. The scope chips run the query again; ↑ ↓ move `highlighted`; Enter opens it. `.noteSaved` updates one row, `.indexUpdated` runs the query again.

### 9.8 CLI append
`slate append --ticket ABC-123 --section Findings "…"` → `CLIContainer` → `AppendToNoteUseCase` → writes the file and upserts the index (SQLite WAL allows the app to read at the same time) → the app's watcher sees the change → `EditorStore` reloads when not dirty.

---

## 10. Extension points

| To add | Touch |
|---|---|
| A note type | a `.slate/types/<type>.json` and `_templates/<type>.md` in the vault. No code |
| A link pattern | `.slate/links.json`. No code |
| A smart view | `.slate/views.json`. No code |
| An action | `.slate/actions/<name>.json` plus a script. No code |
| A template placeholder | `TemplateRenderer` and its test |
| A search filter | `SearchQueryParser`, the `WHERE` builder in `GRDBSearchIndex`, tests |
| A header field | `NoteHeader`, `FrontmatterParser` and `Writer` known keys (order list), the index column and `IndexedNoteBuilder`, `NoteHeaderView`, a schema version bump, an ADR when it changes the on-disk contract |
| A paste kind | `PasteKindPolicy`, `PasteHandler`, a handler closure |
| A code language | one file in `SlateEditor/Highlighting/languages/` and a fixture test |
| A new source of data (another tracker, a web clipper) | a port in Domain, a live type in Data, a mock, a spy, a use case when two ports meet, a store or an action |
| A CLI command | one file in `SlateCLI` and a line in the `CommandGroups+<Area>` list, reuse a use case; never new file logic in the CLI; a line in the guide topic `cli` |
| An MCP tool | a schema in `MCPToolCatalog` or its `+<Area>` list, a case in the area's `MCPToolRunner+<Area>Tools` function or a method in `MCPToolRunner+Read`, `+Write` or `+Files` (files that are not notes, ADR 0020); every write checks `AgentPermissions`, goes through a use case, and ends with `afterWrite` (an `AgentChange` and a snapshot `agent: <tool> <title>`); a test in `MCPToolTests` over a temporary notes folder |
| A URL route | `URLCommandParser`, `URLCommandHandler`, tests |
| A screen | `/add-feature` skill (copied from DevHub): store, models, views, assembly line, tests |

---

## 11. Concurrency

- Domain, Data, Mocks, TestSupport, CLI are nonisolated by module default. UI, Editor, Presentation, Composition are MainActor by default.
- File and index work runs in `async` port methods off the main actor; `GRDBSearchIndex` uses a `DatabasePool` with WAL; reads and writes go through GRDB's own queues.
- `ShellRunner` is an `actor`. Git snapshots, `screencapture` and actions run there and never block typing.
- Every `Task` started by a store is stored and cancelled when the store's surface closes. No fire-and-forget tasks in stores except `ActivityLog` writes.
- No `DispatchQueue` outside `ShellRunner` (pipe reads) and `ChangeCoalescer` (FSEvents callback queue). No `nonisolated(unsafe)`.

---

## 12. Tests

Swift Testing in five test targets. `Scripts/test.sh` runs `swift test -q` on the package and prints one summary line.

Must exist by the end of the milestone that introduces the type (`ROADMAP.md`):

- Domain: `FrontmatterParserTests` (round trip, unknown keys kept, opaque header, quoting rules), `NoteCodecTests`, `StemPolicyTests`, `SlugPolicyTests`, `TitlePolicyTests`, `WikilinkPolicyTests`, `TodoLinePolicyTests`, `SectionAppendPolicyTests`, `DailyPolicyTests`, `TemplateRendererTests`, `SearchQueryParserTests`, `ConflictPolicyTests`, `PasteKindPolicyTests`, `LinkPatternPolicyTests`, `PreviewPolicyTests`, `SlackFormatPolicyTests`, one test per use case over spies.
- Data: `FileVaultStoreTests` (temp folder; atomic write, expected hash conflict, move), `GRDBSearchIndexTests` (in-memory database; upsert, search, filters, rank, snippet), `FTSMatchBuilderTests` (quotes, dashes, colons never reach FTS raw), `IndexedNoteBuilderTests`, `FileTrashRepositoryTests`, `FileTemplateRepositoryTests`, `FileVaultConfigRepositoryTests`, `ChangeCoalescerTests`, `GitLogParserTests`, `GitHistoryRepositoryIntegrationTests` (real `git`, tagged `.integration`), `ScreencaptureToolTests` (argument building only).
- Editor: `MarkdownRoundTripTests` (fixtures in `Fixtures/RoundTrip` and `Fixtures/Foreign`, random documents), `MarkdownWriterTests`, `RichTextControllerTests` (commands, list keys, undo, images, copy, over `EditorHarness` in a window), `KeyboardMapTests`, `RichTextPerformanceTests` (the 5,000-line fixture types under 16 ms per key).
- Presentation: mapper tests (`FolderRowMapper`, `NoteRowMapper`, `FormatBarMapper`, …), store tests over spies (`VaultStore`, `NoteListStore`, `EditorStore` autosave and conflict paths, `SearchStore` merge, `CaptureStore`, `HistoryStore`), `URLCommandParserTests` lives in a Composition test file inside `SlatePresentationTests` only if Composition gets no own target; prefer a sixth target `SlateCompositionTests` when it has more than two suites.
- Conventions: `@Suite struct <Type>Tests`, folders mirror `Sources/`, `@testable import`, fixtures in `Fixtures/`, files only through `TemporaryDirectory`, no `Task.sleep`, `waitUntil` for background work, never assert on locale or clock text.

---

## 13. Scripts and lint

| Script | Does |
|---|---|
| `Scripts/build.sh [Debug\|Release]` | `check-layers.sh`, then `xcodebuild -quiet` into `DerivedData/`; prints `layers: ok` and the `.app` path |
| `Scripts/test.sh [--skip integration] [--filter Suite]` | `swift test -q` in the package |
| `Scripts/run.sh` | Debug build (`local.slate.app.debug`), `quit.sh`, then starts the binary directly (not `open`, `PLAYBOOK.md` section 14); refuses a build with another bundle id |
| `Scripts/install.sh` | Release build (in `DerivedData/Install` and `DerivedData/InstallCLI`) to `/Applications/Slate.app`, the `slate` CLI to `~/.local/bin/slate` |
| `Scripts/quit.sh [app]` | finds the Debug build by the path of its binary, checks its bundle id, asks it to quit so it saves the open note, `kill` after 10 seconds. Never the installed Slate |
| `Scripts/update.sh` | started detached by the app (`GitAppUpdater.start`): one at a time (`update.lock` with its pid), fetches and resets the build clone to `origin/main`, runs `install.sh` from it; `update-status.sh` writes `status.json` (phase, start time, commit, message) for the app (ADR 0023) |
| `Scripts/generate-vault.sh <folder> <count>` | writes `<count>` sample notes with headers, tags, todos, code and images for performance checks |
| `Scripts/ui-vault.sh <folder>` | writes the sample notes folder of the UI pictures: about 60 notes with fixed ids, dates set back from now, sub-folders, a project with tasks in every status, tables, a diagram, pictures, files, every callout kind, the Trash |
| `Scripts/ui-shots.sh <out> [scene…]` | builds the picture copy (`local.slate.app.shots`, `DerivedData/shots`), runs each scene of `Scripts/ui-scenes/` over a fresh sample folder with its own home folder, and writes the pictures of `docs/ui-redesign-plan.md` appendix D; `ok` or `FAIL` per picture (`PLAYBOOK.md` section 15) |
| `Scripts/ui-drive.swift` | the helper of `ui-shots.sh`: Accessibility presses, window lists, ScreenCaptureKit captures, grey bars over a path |
| `Scripts/check-layers.sh` | the rules below |

`check-layers.sh` checks what the compiler cannot:

- `SlateDomain` imports only `Foundation` (and `CryptoKit` for the hash).
- `SlateData`: no `SwiftUI`; `AppKit` only under `System/`; `Process` only in `Shell/ShellRunner.swift`; `NSFileCoordinator` only under `Files/`; `UserDefaults` only in `Persistence/UserDefaultsKeyValueStore.swift`; `import GRDB` only under `Index/`; `import Markdown` only under `Index/` and `Export/`.
- `SlateEditor`: no import of any package module; `import Markdown` only under `Markdown/`; `NSPasteboard` only under `Paste/`; no `layoutManager` token anywhere.
- `SlatePresentation`: no `GRDB`, no `FileManager` writes, no `Process`, no `NSPasteboard` outside `Shared/PasteboardWriter.swift` and `Shared/PasteboardReader.swift`; `import SlateMocks` only in `PresentationAssembly+Preview.swift`.
- The look of `SlatePresentation` (ADR 0031): no radius, fractional opacity, font size or animation (a duration, or a named curve in `.animation(` and `withAnimation(`) typed as a number; no shadow outside `TokenShadow`; no `.help(`; no `DateFormatter()`, `RelativeDateTimeFormatter()`, `NumberFormatter()` or another formatter made outside `SlateUI/Formatters/`, and there only in a `static let`; in `Views/` and `Shell/` no `summaries.filter`, `summaries.sorted`, `summaries.first` and no `.visibleNotes.contains`. A real exception is a line `rule <key> <path>  # reason` in `layer-exceptions.txt`. Each run also tests these rules on samples in a temporary folder (`look_self_test`), so a broken pattern fails the build.
- Everywhere: no `.shared` except Apple singletons listed in `layer-exceptions.txt`, no comment lines (`//` not followed by `MARK`), one top-level type per file, no hex colours outside `TokenColor`.

---

## 14. Dependencies

| Package | Used for | Where |
|---|---|---|
| `GRDB.swift` | SQLite, FTS5, WAL pool | `SlateData/Index/` |
| `swift-markdown` | parsing bodies for the index, outline, export | `SlateData/Index/`, `SlateData/Export/` |
| `KeyboardShortcuts` | global hotkeys with a recorder view in Settings, no Accessibility permission | `SlatePresentation` (recorder view), `SlateComposition` (registration) |
| `swift-argument-parser` | the CLI | `SlateCLI` |
| `swift-sdk` (`modelcontextprotocol`, 0.9) | the MCP server `slate mcp`: JSON-RPC over stdio, tool and resource types (ADR 0010) | `SlateCLI` only |

Not used, on purpose: SwiftData and Core Data (files are the store), CloudKit (needs a developer account), `highlight.js` or any JavaScript engine (start time), `STTextView` (dual licence, and `NSTextView` on TextKit 2 is enough), a YAML library (the header is a flat subset).
