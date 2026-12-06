import Foundation
import Observation
import SlateDomain

@MainActor
@Observable
final class SearchStore {
    static let debounce: Duration = .milliseconds(80)
    static let limit = 100

    var query = "" {
        didSet {
            guard query != oldValue else { return }
            if isActive == false {
                scope = .listed
            }
            run()
        }
    }
    private(set) var results: [SearchHit] = []
    private(set) var fileResults: [FileHit] = []
    private(set) var resultSet = SearchResultSet.empty
    private(set) var highlighted: SearchResultID?
    private(set) var isSearching = false
    private(set) var parsed = SearchQuery()
    private(set) var scope: SearchScope = .listed
    private(set) var scopeFolder: FolderPath?

    @ObservationIgnored private let index: any SearchIndex
    @ObservationIgnored private let notes: any NoteLookup
    @ObservationIgnored private let navigator: Navigator
    @ObservationIgnored private let clock: any Clock
    @ObservationIgnored private let activity: ActivityLog
    @ObservationIgnored private let events: AppEvents
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var rowTask: Task<Void, Never>?
    @ObservationIgnored private var subscription: SubscriptionToken?
    @ObservationIgnored private var notesLimited = false
    @ObservationIgnored private var filesLimited = false
    @ObservationIgnored private(set) var resultBuildCount = 0
    @ObservationIgnored var calendar = Calendar.current

    init(index: any SearchIndex, notes: any NoteLookup, navigator: Navigator, clock: any Clock, activity: ActivityLog, events: AppEvents) {
        self.index = index
        self.notes = notes
        self.navigator = navigator
        self.clock = clock
        self.activity = activity
        self.events = events
        subscription = events.subscribe { [weak self] event in
            guard let self else { return }
            handle(event)
        }
    }

    var isActive: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var words: [String] {
        parsed.words
    }

    var listedTitle: String? {
        navigator.source.folder?.name
    }

    var prompt: String {
        SearchFieldPrompt.text(for: navigator.source)
    }

    func clear() {
        query = ""
    }

    func setScope(_ scope: SearchScope) {
        guard scope != self.scope else { return }
        self.scope = scope
        guard isActive else { return }
        run()
    }

    func searchAllNotes() {
        setScope(.all)
    }

    func listedSourceChanged() {
        guard isActive, scope == .listed else { return }
        run()
    }

    func moveHighlight(by offset: Int) {
        let order = resultSet.order
        guard order.isEmpty == false else { return }
        guard let current = highlighted, let position = order.firstIndex(of: current) else {
            highlighted = order.first
            return
        }
        highlighted = order[min(max(position + offset, 0), order.count - 1)]
    }

    func openHighlighted() {
        guard let target = highlighted ?? resultSet.order.first else { return }
        open(target)
    }

    func open(_ id: SearchResultID) {
        highlighted = id
        switch id {
        case .note(let note):
            navigator.select(note)
            events.post(.searchOpened(note, words: words))
        case .file(let path):
            navigator.select(file: path)
        }
    }

    func waitForResults() async {
        await task?.value
        await rowTask?.value
    }

    private func run() {
        task?.cancel()
        guard isActive else {
            parsed = SearchQuery()
            scopeFolder = nil
            notesLimited = false
            filesLimited = false
            apply(notes: [], files: [])
            highlighted = nil
            isSearching = false
            return
        }
        var scoped = SearchQueryParser.parse(query, now: clock.now(), timeZone: clock.timeZone)
        let space = scope == .listed ? scopeSpace(for: scoped) : nil
        scopeFolder = space == nil ? nil : navigator.source.folder.flatMap { $0.isSpace ? nil : $0 }
        let folder = scopeFolder
        if let space {
            scoped.filters.append(.space(space.rawValue))
        }
        parsed = scoped
        notesLimited = false
        apply(notes: titleMatches(for: scoped, space: space, folder: folder), files: fileResults)
        isSearching = true
        let query = scoped
        task = Task { [weak self] in
            try? await Task.sleep(for: Self.debounce)
            guard Task.isCancelled == false, let self else { return }
            do {
                let hits = try await index.search(query, limit: Self.limit)
                let fileHits = try await index.searchFiles(query, limit: Self.limit)
                guard Task.isCancelled == false else { return }
                notesLimited = hits.count >= Self.limit
                filesLimited = fileHits.count >= Self.limit
                apply(
                    notes: folder.map { folder in hits.filter { folder.contains($0.summary.path) } } ?? hits,
                    files: folder.map { folder in fileHits.filter { folder.contains($0.path) } } ?? fileHits
                )
            } catch {
                activity.log("Search failed", detail: error.localizedDescription, outcome: .failure)
            }
            isSearching = false
        }
    }

    private func apply(notes hits: [SearchHit], files: [FileHit]) {
        let ordered = SearchResultMapper.grouped(hits)
        if ordered != results { results = ordered }
        if files != fileResults { fileResults = files }
        let set = SearchResultMapper.resultSet(
            notes: ordered,
            files: files,
            words: parsed.words,
            notesLimited: notesLimited,
            filesLimited: filesLimited,
            now: clock.now(),
            calendar: calendar
        )
        guard set != resultSet else { return }
        resultSet = set
        resultBuildCount += 1
        if let highlighted, set.order.contains(highlighted) == false {
            self.highlighted = nil
        }
    }

    private func refreshRow(_ id: NoteID) {
        rowTask = Task { [weak self] in
            guard let self else { return }
            do {
                guard let summary = try await index.summary(id: id), let position = results.firstIndex(where: { $0.id == id }) else { return }
                var updated = results
                updated[position].summary = summary
                apply(notes: updated, files: fileResults)
            } catch {
                activity.log("Search failed", detail: error.localizedDescription, outcome: .failure)
            }
        }
    }

    private func scopeSpace(for query: SearchQuery) -> SpaceName? {
        let hasSpace = query.filters.contains { if case .space = $0 { true } else { false } }
        return hasSpace ? nil : navigator.space
    }

    private func titleMatches(for query: SearchQuery, space: SpaceName?, folder: FolderPath?) -> [SearchHit] {
        guard query.hasText, query.filters.allSatisfy({ if case .space = $0 { true } else { false } }) else { return [] }
        let words = query.words.map { $0.lowercased() }
        let matching = notes.summaries.filter { summary in
            if let space, summary.space != space { return false }
            if let folder, folder.contains(summary.path) == false { return false }
            let title = summary.title.lowercased()
            return words.allSatisfy { title.contains($0) }
        }
        let hits = matching.map { SearchHit(summary: $0, excerpt: $0.preview, rank: 0) }
        return Array(SearchMatchPolicy.sorted(hits, words: query.words).prefix(Self.limit))
    }

    private func handle(_ event: AppEvent) {
        switch event {
        case .indexUpdated:
            if isActive { run() }
        case .noteSaved(let id):
            guard isActive, results.contains(where: { $0.id == id }) else { return }
            refreshRow(id)
        default:
            break
        }
    }
}
