import Foundation
import Observation
import SlateDomain

@MainActor
@Observable
final class NoteListStore: NoteLookup {
    var summaries: [NoteSummary] = [] {
        didSet {
            summariesVersion += 1
            folderTable = NoteListFolderTable(summaries)
        }
    }
    var trashItems: [TrashItem] = [] {
        didSet { filterTrash() }
    }
    var filterText = "" {
        didSet { filterTrash() }
    }
    var sort: NoteSort {
        didSet {
            guard sort != oldValue else { return }
            store.set(sort.rawValue, forKey: Keys.sort)
        }
    }
    private(set) var visibleTrash: [TrashItem] = []
    private(set) var summariesVersion = 0
    private(set) var isLoading = true
    private(set) var indexing: IndexProgress?
    private(set) var failure: String?
    private(set) var confirmingTrash: NoteID?

    @ObservationIgnored private let index: any SearchIndex
    @ObservationIgnored private let trashRepository: any TrashRepository
    @ObservationIgnored private let create: CreateNoteUseCase
    @ObservationIgnored private let updateHeader: UpdateHeaderUseCase
    @ObservationIgnored private let move: MoveNoteUseCase
    @ObservationIgnored private let duplicate: DuplicateNoteUseCase
    @ObservationIgnored private let trashNote: TrashNoteUseCase
    @ObservationIgnored private let restore: RestoreNoteUseCase
    @ObservationIgnored private let appendUseCase: AppendToNoteUseCase
    @ObservationIgnored private let openTarget: OpenTargetUseCase
    @ObservationIgnored private let navigator: Navigator
    @ObservationIgnored private let toaster: Toaster
    @ObservationIgnored private let activity: ActivityLog
    @ObservationIgnored private let events: AppEvents
    @ObservationIgnored private let store: any KeyValueStore
    @ObservationIgnored private let vaultRoot: URL
    @ObservationIgnored private let refreshTask = RefreshTask()
    @ObservationIgnored private var subscription: SubscriptionToken?
    @ObservationIgnored private var confirmationTask: Task<Void, Never>?
    @ObservationIgnored private var folderTable = NoteListFolderTable([])
    @ObservationIgnored private var listing = NoteListing()
    @ObservationIgnored private(set) var listBuildCount = 0
    @ObservationIgnored var now: () -> Date = { .now }
    @ObservationIgnored var calendar = Calendar.current

    init(
        index: any SearchIndex,
        trash: any TrashRepository,
        create: CreateNoteUseCase,
        updateHeader: UpdateHeaderUseCase,
        move: MoveNoteUseCase,
        duplicate: DuplicateNoteUseCase,
        trashNote: TrashNoteUseCase,
        restore: RestoreNoteUseCase,
        append: AppendToNoteUseCase,
        openTarget: OpenTargetUseCase,
        navigator: Navigator,
        toaster: Toaster,
        activity: ActivityLog,
        events: AppEvents,
        store: any KeyValueStore,
        vaultRoot: URL
    ) {
        self.index = index
        trashRepository = trash
        self.create = create
        self.updateHeader = updateHeader
        self.move = move
        self.duplicate = duplicate
        self.trashNote = trashNote
        self.restore = restore
        appendUseCase = append
        self.openTarget = openTarget
        self.navigator = navigator
        self.toaster = toaster
        self.activity = activity
        self.events = events
        self.store = store
        self.vaultRoot = vaultRoot
        sort = store.string(forKey: Keys.sort).flatMap(NoteSort.init(rawValue:)) ?? .updated
        subscription = events.subscribe { [weak self] event in
            guard let self else { return }
            handle(event)
        }
    }

    func fileURL(for summary: NoteSummary) -> URL {
        fileURL(for: summary.path)
    }

    func open(_ path: VaultPath) {
        guard let summary = summaries.first(where: { $0.path == path }) else { return }
        if let folder = path.folderPath, source.shows(path) == false {
            navigator.show(.showing(folder))
        }
        navigator.select(summary.id)
    }

    func copyPath(_ summary: NoteSummary) {
        toaster.copy(fileURL(for: summary).path, label: "Path")
    }

    func copyPath(folder: FolderPath?) {
        let url = folder.map { vaultRoot.appendingPathComponent($0.rawValue, isDirectory: true) } ?? vaultRoot
        toaster.copy(url.path, label: "Path")
    }

    func copyLink(folder: FolderPath) {
        guard let link = NoteLinkPolicy.openLink(for: folder) else { return }
        toaster.copy(link.absoluteString, label: "Link")
    }

    func copyLink(_ summary: NoteSummary) {
        copyLink(note: summary.id)
    }

    func copyLink(note id: NoteID) {
        guard let link = NoteLinkPolicy.openLink(for: id) else { return }
        toaster.copy(link.absoluteString, label: "Link")
    }

    func copyPath(note path: VaultPath) {
        toaster.copy(fileURL(for: path).path, label: "Path")
    }

    func dragProvider(for summary: NoteSummary) -> NSItemProvider {
        dragProvider(id: summary.id, path: summary.path)
    }

    func dragProvider(id: NoteID, path: VaultPath) -> NSItemProvider {
        NoteDrag.provider(id: id, fileURL: fileURL(for: path))
    }

    private func fileURL(for path: VaultPath) -> URL {
        vaultRoot.appendingPathComponent(path.rawValue, isDirectory: false)
    }

    var source: ListSource {
        navigator.source
    }

    var visibleNotes: [NoteSummary] {
        currentListing().notes
    }

    var sections: [NoteListSection] {
        currentListing().sections
    }

    var orderVersion: Int {
        currentListing().orderVersion
    }

    func isListed(_ id: NoteID) -> Bool {
        visibleNotes.contains { $0.id == id }
    }

    func summary(_ id: NoteID) -> NoteSummary? {
        summaries.first { $0.id == id }
    }

    private func currentListing() -> NoteListing {
        let key = NoteListKey(
            summariesVersion: summariesVersion,
            source: source,
            sort: sort,
            filter: filterText.trimmingCharacters(in: .whitespacesAndNewlines),
            day: calendar.startOfDay(for: now())
        )
        guard listing.key != key else { return listing }
        listing = rebuiltListing(for: key)
        return listing
    }

    private func rebuiltListing(for key: NoteListKey) -> NoteListing {
        listBuildCount += 1
        let inSource = summaries.filter { key.source.shows($0.path) }
        let matching = key.filter.isEmpty ? inSource : inSource.filter { $0.title.localizedCaseInsensitiveContains(key.filter) }
        let notes = matching.sorted(by: order)
        let sections = NoteListGroupMapper.sections(for: notes, sort: key.sort, now: now(), calendar: calendar)
        let reordered = listing.key?.keepsPlace(of: key) == true && listing.notes.map(\.id) != notes.map(\.id)
        return NoteListing(key: key, notes: notes, sections: sections, orderVersion: listing.orderVersion + (reordered ? 1 : 0))
    }

    private func filterTrash() {
        let query = filterText.trimmingCharacters(in: .whitespacesAndNewlines)
        let items = query.isEmpty ? trashItems : trashItems.filter { $0.originalPath.stem.localizedCaseInsensitiveContains(query) }
        if items != visibleTrash { visibleTrash = items }
    }

    var selected: NoteSummary? {
        guard let id = navigator.selectedNote else { return nil }
        return summaries.first { $0.id == id }
    }

    func count(in space: SpaceName?) -> Int {
        guard let space else { return summaries.count }
        return folderTable.count(inSpace: space)
    }

    func count(in folder: FolderPath) -> Int {
        folderTable.count(in: folder)
    }

    func taskNote(in folder: FolderPath) -> NoteSummary? {
        folderTable.taskNote(in: folder)
    }

    func refresh() async {
        await refreshTask.run { [weak self] in
            guard let self else { return }
            do {
                let loaded = try await index.summaries(space: nil)
                if loaded != summaries { summaries = loaded }
                if source == .trash {
                    trashItems = try await trashRepository.items()
                }
                failure = nil
            } catch {
                failure = error.localizedDescription
                activity.log("Cannot read the notes", detail: error.localizedDescription, outcome: .failure)
            }
            isLoading = false
        }
    }

    func showParent() {
        guard case .folder(let folder) = source, let parent = folder.parent else { return }
        show(.showing(parent))
    }

    func show(_ source: ListSource) {
        navigator.show(source)
        cancelTrash()
        if source == .trash {
            Task { await refresh() }
            return
        }
        if let selected, source.shows(selected.path) {
            return
        }
        if let file = navigator.selectedFile, source.folder != nil, source.shows(file) {
            return
        }
        navigator.select(visibleNotes.first?.id)
    }

    func select(_ id: NoteID?) {
        navigator.select(id)
    }

    var canGoBack: Bool {
        navigator.history.canGoBack
    }

    var canGoForward: Bool {
        navigator.history.canGoForward
    }

    func goBack() {
        cancelTrash()
        navigator.goBack(where: isAvailable)
    }

    func goForward() {
        cancelTrash()
        navigator.goForward(where: isAvailable)
    }

    private func isAvailable(_ place: NavigationPlace) -> Bool {
        guard place.file == nil, let note = place.note else { return true }
        return summaries.contains { $0.id == note }
    }

    func createNote() async {
        do {
            let created = try await create.execute(NoteDraft(space: source.space, folder: source.folder))
            let id = created.document.id
            await refresh()
            if let space = created.document.path.space, source.shows(created.document.path) == false {
                navigator.show(.space(space))
            }
            events.post(.noteCreated(id, caret: created.caret))
            navigator.select(id)
        } catch {
            activity.log("Cannot create the note", detail: error.localizedDescription, outcome: .failure)
            toaster.show("The note was not created. See Activity in Settings.")
        }
    }

    func create(_ draft: NoteDraft) async {
        do {
            let created = try await create.execute(draft)
            await refresh()
            events.post(.noteCreated(created.document.id, caret: created.caret))
            if let space = created.document.path.space, source.shows(created.document.path) == false {
                navigator.show(.space(space))
            }
            navigator.select(created.document.id)
        } catch {
            activity.log("Cannot create the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func open(_ target: URLCommand.OpenTarget) async {
        do {
            switch try await openTarget.execute(target) {
            case .found(let id):
                showContaining(id)
            case .created(let created):
                await refresh()
                events.post(.noteCreated(created.document.id, caret: created.caret))
                showContaining(created.document.id)
            case .missing:
                toaster.show("Slate found no such note")
            }
        } catch {
            activity.log("Cannot open the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func append(_ text: String, to target: AppendTarget, section: String?) async {
        do {
            let document = try await appendUseCase.execute(text, to: target, section: section)
            events.post(.indexUpdated)
            events.post(.vaultChanged([document.path]))
            toaster.show("Added to \(document.title)")
        } catch {
            activity.log("Cannot add the text", detail: error.localizedDescription, outcome: .failure)
        }
    }

    private func showContaining(_ id: NoteID) {
        if let summary = summaries.first(where: { $0.id == id }), source.shows(summary.path) == false {
            navigator.show(summary.path.folderPath.map(ListSource.showing) ?? .all)
        }
        navigator.select(id)
    }

    func togglePin(_ summary: NoteSummary) async {
        let pinned = summary.pinned == false
        await run("Cannot change the pin", path: summary.path) { [updateHeader] in
            _ = try await updateHeader.execute(summary.path) { $0.pinned = pinned }
        }
    }

    func togglePin(id: NoteID) async {
        guard let summary = summary(id) else { return }
        await togglePin(summary)
    }

    func moveNote(_ summary: NoteSummary, to space: SpaceName) async {
        await moveNote(summary, toFolder: FolderPath(space: space))
    }

    func moveNote(_ summary: NoteSummary, toFolder folder: FolderPath) async {
        do {
            let target = try await move.execute(summary.path, toFolder: folder)
            await finishMove(summary, to: target)
            guard let origin = summary.path.folderPath else {
                toaster.show("Moved to \(folder.name)")
                return
            }
            toaster.show("Moved to \(folder.name)", action: ToastAction(title: "Undo") { [weak self] in
                guard let self else { return }
                Task { await self.moveBack(id: summary.id, from: target, to: origin) }
            })
        } catch {
            activity.log("Cannot move the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    private func moveBack(id: NoteID, from path: VaultPath, to folder: FolderPath) async {
        do {
            let target = try await move.execute(path, toFolder: folder)
            events.post(.noteMoved(from: path, to: target))
            await refresh()
            navigator.select(id)
        } catch {
            activity.log("Cannot move the note back", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func moveNote(id: NoteID, to space: SpaceName) async {
        await moveNote(id: id, toFolder: FolderPath(space: space))
    }

    func moveNote(id: NoteID, toFolder folder: FolderPath) async {
        guard let summary = summaries.first(where: { $0.id == id }), summary.path.folder != folder.rawValue else { return }
        await moveNote(summary, toFolder: folder)
    }

    func duplicateNote(_ summary: NoteSummary) async {
        do {
            let copy = try await duplicate.execute(summary.path)
            await refresh()
            events.post(.noteCreated(copy.id, caret: 0))
            navigator.select(copy.id)
        } catch {
            activity.log("Cannot duplicate the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func duplicateNote(id: NoteID) async {
        guard let summary = summary(id) else { return }
        await duplicateNote(summary)
    }

    func selectNeighbour(_ offset: Int, in notes: [NoteSummary]? = nil) {
        let list = notes ?? visibleNotes
        guard list.isEmpty == false else { return }
        guard let current = navigator.selectedNote, let index = list.firstIndex(where: { $0.id == current }) else {
            navigator.select(offset > 0 ? list.first?.id : list.last?.id)
            return
        }
        let target = min(max(index + offset, 0), list.count - 1)
        navigator.select(list[target].id)
    }

    func requestTrash(_ id: NoteID) {
        confirmingTrash = id
        confirmationTask?.cancel()
        confirmationTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(5))
            guard Task.isCancelled == false, let self else { return }
            cancelTrash()
        }
    }

    func cancelTrash() {
        confirmationTask?.cancel()
        confirmingTrash = nil
    }

    func confirmTrash(_ summary: NoteSummary) async {
        cancelTrash()
        let next = neighbour(of: summary.id)
        do {
            let item = try await trashNote.execute(summary.path)
            events.post(.noteTrashed(summary.path))
            if navigator.selectedNote == summary.id {
                navigator.select(next)
            }
            await refresh()
            toaster.show("Moved to the Trash", action: ToastAction(title: "Undo") { [weak self] in
                guard let self else { return }
                Task { await self.restoreItem(item) }
            })
        } catch {
            activity.log("Cannot move the note to the Trash", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func confirmTrash(id: NoteID) async {
        guard let summary = summary(id) else {
            cancelTrash()
            return
        }
        await confirmTrash(summary)
    }

    func restoreItem(at path: VaultPath) async {
        guard let item = trashItems.first(where: { $0.path == path }) else { return }
        await restoreItem(item)
    }

    func deleteNow(at path: VaultPath) async {
        guard let item = trashItems.first(where: { $0.path == path }) else { return }
        await deleteNow(item)
    }

    func restoreItem(_ item: TrashItem) async {
        do {
            let document = try await restore.execute(item)
            trashItems.removeAll { $0.path == item.path }
            await refresh()
            if source != .trash {
                navigator.select(document.id)
            }
            toaster.show("Restored to \(document.path.space?.rawValue ?? "the notes folder")")
        } catch {
            activity.log("Cannot restore the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    func deleteNow(_ item: TrashItem) async {
        do {
            try await trashRepository.delete(item)
            trashItems.removeAll { $0.path == item.path }
            toaster.show("Moved to the macOS Trash")
        } catch {
            activity.log("Cannot delete the note", detail: error.localizedDescription, outcome: .failure)
        }
    }

    private func finishMove(_ summary: NoteSummary, to target: VaultPath) async {
        events.post(.noteMoved(from: summary.path, to: target))
        await refresh()
        if source.shows(target) == false, navigator.selectedNote == summary.id {
            navigator.select(visibleNotes.first?.id)
        }
    }

    private func run(_ failureTitle: String, path: VaultPath, work: () async throws -> Void) async {
        do {
            try await work()
            events.post(.vaultChanged([path]))
            await refresh()
        } catch {
            activity.log(failureTitle, detail: error.localizedDescription, outcome: .failure)
        }
    }

    private func neighbour(of id: NoteID) -> NoteID? {
        let notes = visibleNotes
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return nil }
        if notes.indices.contains(index + 1) { return notes[index + 1].id }
        if index > 0 { return notes[index - 1].id }
        return nil
    }

    private func handle(_ event: AppEvent) {
        switch event {
        case .indexUpdated, .noteSaved:
            if event == .indexUpdated { indexing = nil }
            Task { [weak self] in
                guard let self else { return }
                await refresh()
            }
        case .indexProgress(let done, let total):
            indexing = IndexProgress(done: done, total: total)
            guard indexing != nil else { return }
            Task { [weak self] in
                guard let self else { return }
                await refresh()
            }
        default:
            break
        }
    }

    private func order(_ lhs: NoteSummary, _ rhs: NoteSummary) -> Bool {
        if lhs.pinned != rhs.pinned {
            return lhs.pinned
        }
        switch sort {
        case .updated:
            return lhs.updated > rhs.updated
        case .created:
            return lhs.created > rhs.created
        case .title:
            return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
    }

    private enum Keys {
        static let sort = "list.sort"
    }
}
