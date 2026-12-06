import Foundation

package struct MoveFileUseCase: Sendable {
    let files: any VaultFileStore

    package func execute(_ path: VaultPath, toFolder folder: FolderPath? = nil, name: String? = nil) async throws -> VaultPath {
        let into = folder?.rawValue ?? path.folder
        let fileName = try name.map { raw in
            guard let renamed = FileNamePolicy.renamed(raw, keeping: path.fileName) else { throw VaultEditError.badFileName(raw) }
            return renamed
        } ?? path.fileName
        guard fileName.lowercased().hasSuffix(".\(VaultPath.noteExtension)") == false else { throw VaultEditError.fileIsNote(fileName) }
        let target = VaultPath(rawValue: into.isEmpty ? fileName : "\(into)/\(fileName)")
        guard target != path else { return path }
        let caseOnly = into == path.folder && StemPolicy.isSame(fileName, path.fileName)
        let taken = try await files.fileNames(inFolder: into).filter { $0 != path.fileName || into != path.folder }
        guard caseOnly || taken.contains(where: { StemPolicy.isSame($0, fileName) }) == false else {
            throw VaultEditError.nameTaken(fileName, in: into)
        }
        try await files.move(from: path, to: target)
        return target
    }
}
