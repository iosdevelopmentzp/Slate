import Foundation

package struct VaultTree: Hashable, Sendable {
    package var spaces: SpacesConfig
    package var subfolders: [FolderPath]
    package var notes: [VaultPath]
    package var files: [VaultPath]
    package var trashed: [VaultPath]
    package var noteTexts: [VaultPath: String]

    package init(spaces: SpacesConfig, subfolders: [FolderPath] = [], notes: [VaultPath] = [], files: [VaultPath] = [], trashed: [VaultPath] = [], noteTexts: [VaultPath: String] = [:]) {
        self.spaces = spaces
        self.subfolders = subfolders
        self.notes = notes
        self.files = files
        self.trashed = trashed
        self.noteTexts = noteTexts
    }

    package var folders: [FolderPath] {
        spaces.spaces.map { FolderPath(space: $0.folder) } + subfolders
    }

    package var defaultFolder: SpaceName {
        spaces.captureSpace
    }

    package func folder(matching folder: FolderPath) -> FolderPath? {
        folders.first { $0 == folder } ?? folders.first { StemPolicy.isSame($0.rawValue, folder.rawValue) }
    }

    package func note(matching path: VaultPath) -> VaultPath? {
        notes.first { $0 == path } ?? notes.first { StemPolicy.isSame($0.rawValue, path.rawValue) }
    }

    package func file(matching path: VaultPath) -> VaultPath? {
        files.first { $0 == path } ?? files.first { StemPolicy.isSame($0.rawValue, path.rawValue) }
    }

    package func space(_ folder: FolderPath) -> Space? {
        guard folder.isSpace else { return nil }
        return spaces.space(folder.space)
    }

    package func children(of parent: FolderPath?) -> [FolderPath] {
        guard let parent else { return spaces.spaces.map { FolderPath(space: $0.folder) } }
        return subfolders.filter { $0.parent == parent }
    }

    package func noteCount(in folder: FolderPath) -> Int {
        notes.filter { folder.contains($0) }.count
    }

    package func fileCount(in folder: FolderPath) -> Int {
        files.filter { folder.contains($0) }.count
    }

    package func names(in folder: FolderPath) -> [String] {
        (notes + files).filter { $0.folder == folder.rawValue }.map(\.fileName)
    }

    package func stems(in folder: FolderPath) -> [String] {
        notes.filter { $0.folder == folder.rawValue }.map(\.stem)
    }
}
