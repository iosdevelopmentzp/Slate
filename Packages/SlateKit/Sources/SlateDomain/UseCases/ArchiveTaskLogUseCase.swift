import Foundation

package struct ArchiveTaskLogUseCase: Sendable {
    let files: any VaultFileStore
    let save: SaveNoteUseCase
    let create: CreateNoteUseCase

    package func execute(_ path: VaultPath, keeping count: Int = TaskLogArchivePolicy.keptEntries) async throws -> ArchivedLog? {
        for _ in 0..<3 {
            let document = try NoteCodec.decode(try await files.read(path))
            guard let folder = path.folderPath,
                  let section = NoteSectionPolicy.text(of: TaskLogPolicy.heading, in: document.body)
            else { return nil }
            let title = TaskLogArchivePolicy.title(forTask: document.title, ticket: document.header.ticket)
            guard let split = TaskLogArchivePolicy.split(section, archive: title, keeping: count) else { return nil }
            let archive = try await append(split.archived, toArchive: title, in: folder)
            let body = NoteSectionPolicy.replacing(TaskLogPolicy.heading, with: split.section, in: document.body)
            if let saved = try await save.execute(document, header: document.header, body: body).document {
                return ArchivedLog(document: saved, archive: archive, count: split.archived.count)
            }
        }
        throw VaultError.alreadyExists(path.rawValue)
    }

    private func append(_ entries: [String], toArchive title: String, in folder: FolderPath) async throws -> NoteDocument {
        let path = VaultPath(folder: folder, stem: StemPolicy.stem(forTitle: title))
        guard try await files.meta(path) != nil else {
            return try await create.execute(NoteDraft(title: title, type: NoteType.defaultName, body: entries.joined(separator: "\n") + "\n", folder: folder)).document
        }
        for _ in 0..<3 {
            let archive = try NoteCodec.decode(try await files.read(path))
            let missing = TaskLogArchivePolicy.missing(entries, in: archive.body)
            guard missing.isEmpty == false else { return archive }
            let base = SectionAppendPolicy.trimmedEnd(archive.body)
            let body = base + (base.isEmpty ? "" : "\n") + missing.joined(separator: "\n") + "\n"
            if let saved = try await save.execute(archive, header: archive.header, body: body).document {
                return saved
            }
        }
        throw VaultError.alreadyExists(path.rawValue)
    }
}
