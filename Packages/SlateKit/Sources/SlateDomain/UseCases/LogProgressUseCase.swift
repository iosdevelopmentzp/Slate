import Foundation

package struct LogProgressUseCase: Sendable {
    let append: AppendToNoteUseCase
    let archive: ArchiveTaskLogUseCase
    let clock: any Clock

    package func execute(_ text: String, to path: VaultPath) async throws -> LoggedProgress {
        let entry = TaskLogPolicy.entry(text, at: clock.now(), timeZone: clock.timeZone)
        let document = try await append.execute(entry, to: .path(path), section: TaskLogPolicy.heading)
        guard let archived = try await archive.execute(path) else {
            return LoggedProgress(document: document, entry: entry)
        }
        return LoggedProgress(document: archived.document, entry: entry, archive: archived.archive, archivedEntries: archived.count)
    }
}
