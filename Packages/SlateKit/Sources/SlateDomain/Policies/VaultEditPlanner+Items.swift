import Foundation

extension VaultEditPlanner {
    static func existingNote(_ path: VaultPath, in tree: VaultTree) throws -> VaultPath {
        guard let found = tree.note(matching: path) else { throw VaultEditError.noNote(path.rawValue) }
        return found
    }

    static func existingFile(_ path: VaultPath, in tree: VaultTree) throws -> VaultPath {
        guard let found = tree.file(matching: path) else {
            if let note = tree.note(matching: path) { throw VaultEditError.notANote(note.rawValue) }
            throw VaultEditError.noFile(path.rawValue)
        }
        return found
    }

    static func moveNote(_ path: VaultPath, to folder: FolderPath, in tree: inout VaultTree) throws -> Step {
        let note = try existingNote(path, in: tree)
        let into = try existing(folder, in: tree)
        guard note.folder != into.rawValue else { throw VaultEditError.alreadyThere(note.rawValue) }
        let target = VaultPath(folder: into, stem: StemPolicy.unique(note.stem, among: tree.stems(in: into)))
        tree.notes = tree.notes.map { $0 == note ? target : $0 }
        let links = followLinks(NoteMoveMap(from: note, to: target), in: &tree)
        let back = note.folderPath.map { [VaultEdit.noteMove(target, to: $0)] } ?? []
        return Step(edit: .noteMove(note, to: into), from: note.rawValue, to: target.rawValue, linksChanged: links, reverse: back)
    }

    static func renameNote(_ path: VaultPath, title: String, in tree: inout VaultTree) throws -> Step {
        let note = try existingNote(path, in: tree)
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { throw VaultEditError.emptyTitle }
        let stem = StemPolicy.stem(forTitle: trimmed)
        var target = note
        if StemPolicy.isSame(stem, note.stem) == false, let folder = note.folderPath {
            let taken = tree.stems(in: folder).filter { $0 != note.stem }
            target = note.replacingStem(with: StemPolicy.unique(stem, among: taken))
        }
        let oldTitle = header(of: note, in: tree)?.title ?? note.stem
        tree.notes = tree.notes.map { $0 == note ? target : $0 }
        let move = NoteMoveMap.Move(old: note, new: target)
        let links = target == note ? [] : followLinks(NoteMoveMap([move]), renaming: move, in: &tree)
        return Step(edit: .noteRename(note, title: trimmed), from: note.rawValue, to: target.rawValue, linksChanged: links, reverse: [.noteRename(target, title: oldTitle)])
    }

    static func trashNote(_ path: VaultPath, in tree: inout VaultTree) throws -> Step {
        let note = try existingNote(path, in: tree)
        tree.notes.removeAll { $0 == note }
        tree.trashed.append(note)
        return Step(edit: .noteTrash(note), from: note.rawValue, to: "the Slate Trash", reverse: [.noteRestore(note)])
    }

    static func restoreNote(_ path: VaultPath, in tree: inout VaultTree) throws -> Step {
        guard let original = tree.trashed.last(where: { $0 == path }) ?? tree.trashed.last(where: { StemPolicy.isSame($0.rawValue, path.rawValue) }) else {
            throw VaultEditError.notInTrash(path.rawValue)
        }
        guard let folder = original.folderPath else { throw VaultEditError.notInTrash(path.rawValue) }
        let before = tree.folders
        let into = try ensureFolders(folder, in: &tree)
        let target = VaultPath(folder: into, stem: StemPolicy.unique(original.stem, among: tree.stems(in: into)))
        if let index = tree.trashed.lastIndex(of: original) { tree.trashed.remove(at: index) }
        tree.notes.append(target)
        let made = topCreated(before: before, after: tree).map { [VaultEdit.folderDelete($0)] } ?? []
        return Step(edit: .noteRestore(original), from: original.rawValue, to: target.rawValue, reverse: [.noteTrash(target)] + made)
    }

    static func pinNote(_ path: VaultPath, pinned: Bool, in tree: VaultTree) throws -> Step {
        let note = try existingNote(path, in: tree)
        let was = header(of: note, in: tree).map { $0.pinned ?? false } ?? (pinned == false)
        let back: [VaultEdit] = was == pinned ? [] : [.notePin(note, pinned: was)]
        return Step(edit: .notePin(note, pinned: pinned), from: note.rawValue, to: pinned ? "pinned" : "not pinned", reverse: back)
    }

    static func moveFile(_ path: VaultPath, to folder: FolderPath, in tree: inout VaultTree) throws -> Step {
        let file = try existingFile(path, in: tree)
        let into = try existing(folder, in: tree)
        guard file.folder != into.rawValue else { throw VaultEditError.alreadyThere(file.rawValue) }
        guard tree.names(in: into).contains(where: { StemPolicy.isSame($0, file.fileName) }) == false else {
            throw VaultEditError.nameTaken(file.fileName, in: into.rawValue)
        }
        let target = VaultPath(rawValue: "\(into.rawValue)/\(file.fileName)")
        tree.files = tree.files.map { $0 == file ? target : $0 }
        let back = file.folderPath.map { [VaultEdit.fileMove(target, to: $0)] } ?? []
        return Step(edit: .fileMove(file, to: into), from: file.rawValue, to: target.rawValue, reverse: back)
    }

    static func renameFile(_ path: VaultPath, to name: String, in tree: inout VaultTree) throws -> Step {
        let file = try existingFile(path, in: tree)
        guard let renamed = FileNamePolicy.renamed(name, keeping: file.fileName) else { throw VaultEditError.badFileName(name) }
        guard renamed.lowercased().hasSuffix(".\(VaultPath.noteExtension)") == false else { throw VaultEditError.fileIsNote(renamed) }
        guard renamed != file.fileName else { throw VaultEditError.alreadyThere(file.rawValue) }
        let taken = file.folderPath.map { tree.names(in: $0) } ?? []
        guard taken.filter({ $0 != file.fileName }).contains(where: { StemPolicy.isSame($0, renamed) }) == false else {
            throw VaultEditError.nameTaken(renamed, in: file.folder)
        }
        let target = VaultPath(rawValue: "\(file.folder)/\(renamed)")
        tree.files = tree.files.map { $0 == file ? target : $0 }
        return Step(edit: .fileRename(file, name: renamed), from: file.rawValue, to: target.rawValue, reverse: [.fileRename(target, name: file.fileName)])
    }

    static func trashFile(_ path: VaultPath, in tree: inout VaultTree) throws -> Step {
        let file = try existingFile(path, in: tree)
        tree.files.removeAll { $0 == file }
        return Step(edit: .fileTrash(file), from: file.rawValue, to: "the macOS Trash", warning: VaultEditError.trashedFileStays.localizedDescription)
    }
}
