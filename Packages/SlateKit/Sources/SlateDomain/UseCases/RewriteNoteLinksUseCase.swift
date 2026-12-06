import Foundation

package struct RewriteNoteLinksUseCase: Sendable {
    static let indexLookupLimit = 300

    let files: any VaultFileStore
    let index: any SearchIndex
    let snapshot: SnapshotHistoryUseCase

    @concurrent
    package func notes(in folder: FolderPath) async throws -> [VaultPath] {
        try await files.enumerate().map(\.path).filter { $0.isNote && folder.contains($0) }
    }

    @concurrent
    package func linkingNotes(to moved: [VaultPath]) async throws -> [VaultPath] {
        var stems: [String: String] = [:]
        for path in moved { stems[path.stem.lowercased()] = path.stem }
        guard stems.isEmpty == false else { return [] }
        let found: [VaultPath]
        if stems.count > Self.indexLookupLimit {
            found = try await files.enumerate().map(\.path).filter(\.isNote)
        } else {
            var paths: [VaultPath] = []
            for stem in stems.values.sorted() {
                paths += try await index.notesLinking(to: stem).map(\.path)
            }
            found = paths
        }
        var seen = Set(moved.map { $0.rawValue.lowercased() })
        return found.filter { seen.insert($0.rawValue.lowercased()).inserted }
    }

    @concurrent
    package func execute(_ moves: NoteMoveMap, linking: [VaultPath]) async -> LinkRewriteReport {
        var report = LinkRewriteReport()
        var pending: [(path: VaultPath, hash: ContentHash, text: String)] = []
        for old in moves.moves.map(\.old) + linking {
            let now = moves.target(of: old) ?? old
            do {
                let contents = try await files.read(now)
                let text = String(decoding: contents.data, as: UTF8.self)
                let attachments = AttachmentPolicy.rewriteLinks(in: text, from: old, to: now)
                let rewritten = NoteLinkRewritePolicy.rewrite(attachments, at: old, now: now, moves: moves)
                guard rewritten != text else { continue }
                pending.append((now, contents.hash, rewritten))
            } catch {
                report.failed.append(now)
            }
        }
        guard pending.isEmpty == false else { return report }
        _ = try? await snapshot.execute(push: false)
        for item in pending {
            do {
                switch try await files.write(item.path, data: Data(item.text.utf8), expected: item.hash) {
                case .written:
                    report.rewritten.append(item.path)
                case .conflict:
                    report.failed.append(item.path)
                }
            } catch {
                report.failed.append(item.path)
            }
        }
        return report
    }
}
