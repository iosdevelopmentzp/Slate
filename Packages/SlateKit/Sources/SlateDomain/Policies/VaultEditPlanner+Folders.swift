import Foundation

extension VaultEditPlanner {
    static func newFolder(_ folder: FolderPath, in tree: inout VaultTree) throws -> Step {
        if let found = tree.folder(matching: folder) { throw VaultEditError.folderExists(found.rawValue) }
        let before = tree.folders
        let created = try ensureFolders(folder, in: &tree)
        return Step(edit: .folderNew(created), from: created.rawValue, reverse: [.folderDelete(topCreated(before: before, after: tree) ?? created)])
    }

    static func renameFolder(_ folder: FolderPath, to name: String, in tree: inout VaultTree) throws -> Step {
        let found = try existing(folder, in: tree)
        let valid = try folderName(name)
        let target = found.parent?.appending(valid) ?? FolderPath(rawValue: valid)
        guard target != found else { throw VaultEditError.alreadyThere(found.rawValue) }
        let taken = tree.children(of: found.parent).filter { $0 != found }
        guard taken.contains(where: { StemPolicy.isSame($0.name, valid) }) == false else {
            throw VaultEditError.nameTaken(valid, in: place(found.parent))
        }
        var step = Step(edit: .folderRename(found, name: valid), from: found.rawValue, to: target.rawValue, notes: tree.noteCount(in: found), files: tree.fileCount(in: found))
        step.reverse = [.folderRename(target, name: found.name)]
        let before = tree.notes
        relocate(found, to: target, in: &tree)
        step.linksChanged = followLinks(moves(from: before, to: tree.notes), in: &tree)
        return step
    }

    static func moveFolder(_ folder: FolderPath, into parent: FolderPath?, in tree: inout VaultTree) throws -> Step {
        let found = try existing(folder, in: tree)
        let into = try parent.map { try existing($0, in: tree) }
        if let into, into == found || found.contains(into) { throw VaultEditError.intoItself(found.rawValue) }
        guard let target = FolderMovePolicy.target(of: found, into: into) else { throw VaultEditError.alreadyThere(found.rawValue) }
        if let space = tree.space(found) {
            guard space.folder != tree.defaultFolder else { throw VaultError.defaultFolderMove(space.folder.rawValue) }
            guard space.isProject == false else { throw VaultError.projectMove(space.folder.rawValue) }
        }
        if target.isSpace {
            _ = try folderName(target.name)
        }
        guard tree.children(of: into).contains(where: { StemPolicy.isSame($0.name, target.name) }) == false else {
            throw VaultEditError.nameTaken(target.name, in: place(into))
        }
        var step = Step(edit: .folderMove(found, into: into), from: found.rawValue, to: target.rawValue, notes: tree.noteCount(in: found), files: tree.fileCount(in: found))
        step.reverse = [.folderMove(target, into: found.parent)]
        if let space = tree.space(found), target.isSpace == false {
            step.reverse += lookBack(space, in: tree)
        }
        let before = tree.notes
        relocate(found, to: target, in: &tree)
        step.linksChanged = followLinks(moves(from: before, to: tree.notes), in: &tree)
        return step
    }

    static func deleteFolder(_ folder: FolderPath, in tree: inout VaultTree) throws -> Step {
        let found = try existing(folder, in: tree)
        let target: FolderPath
        if let space = tree.space(found) {
            guard space.folder != tree.defaultFolder else { throw VaultError.defaultFolder(space.folder.rawValue) }
            target = FolderPath(space: tree.defaultFolder)
        } else if let parent = found.parent {
            target = parent
        } else {
            throw VaultEditError.noFolder(found.rawValue)
        }
        let notes = tree.notes.filter { found.contains($0) }.sorted { $0.rawValue < $1.rawValue }
        var step = Step(edit: .folderDelete(found), from: found.rawValue, to: target.rawValue, notes: notes.count, files: tree.fileCount(in: found))
        step.reverse = [.folderNew(found)] + tree.subfolders.filter { found.contains($0) }.sorted(by: shallowFirst).map { .folderNew($0) }
        if let space = tree.space(found) {
            step.reverse += lookBack(space, in: tree)
        }
        step.warning = deleteWarning(files: tree.fileCount(in: found), project: tree.space(found)?.isProject == true)
        var moved: [NoteMoveMap.Move] = []
        for note in notes {
            let stem = StemPolicy.unique(note.stem, among: tree.stems(in: target))
            let destination = VaultPath(folder: target, stem: stem)
            tree.notes.removeAll { $0 == note }
            tree.notes.append(destination)
            moved.append(NoteMoveMap.Move(old: note, new: destination))
        }
        step.linksChanged = followLinks(NoteMoveMap(moved), in: &tree)
        step.reverse += moved.compactMap { move in move.old.folderPath.map { .noteMove(move.new, to: $0) } }
        tree.files.removeAll { found.contains($0) }
        tree.subfolders.removeAll { $0 == found || found.contains($0) }
        if found.isSpace {
            tree.spaces.spaces.removeAll { $0.folder == found.space }
            if tree.spaces.archiveSpace == found.space { tree.spaces.archiveSpace = tree.spaces.captureSpace }
        }
        return step
    }

    static func look(_ folder: FolderPath, color: SpaceColor?, icon: String?, anyIcon: Bool = false, in tree: inout VaultTree) throws -> Step {
        let space = try existingSpace(folder, in: tree)
        guard color != nil || icon != nil else { throw VaultEditError.nothingToLook }
        if let icon, SpaceIcon(rawValue: icon) == nil, anyIcon == false || icon.isEmpty { throw VaultEditError.unknownIcon(icon) }
        guard let index = tree.spaces.spaces.firstIndex(where: { $0.folder == space.folder }) else { throw VaultEditError.noFolder(folder.rawValue) }
        if let color { tree.spaces.spaces[index].color = color }
        if let icon { tree.spaces.spaces[index].icon = icon }
        let change = [color.map { "colour \($0.rawValue)" }, icon.map { "icon \($0)" }].compactMap { $0 }.joined(separator: ", ")
        let path = FolderPath(space: space.folder)
        let oldColor = color == nil ? nil : space.color
        let oldIcon = icon == nil ? nil : space.icon
        let reverse: [VaultEdit] = oldColor == nil && oldIcon == nil ? [] : [.folderLook(path, color: oldColor, icon: oldIcon)]
        return Step(edit: .folderLook(path, color: color, icon: icon), from: space.folder.rawValue, to: change, reverse: reverse)
    }

    static func order(_ folder: FolderPath, place wanted: SpacePlace, in tree: inout VaultTree) throws -> Step {
        let space = try existingSpace(folder, in: tree)
        let resolved: SpacePlace
        switch wanted {
        case .before(let other): resolved = .before(try existingSpace(FolderPath(space: other), in: tree).folder)
        case .after(let other): resolved = .after(try existingSpace(FolderPath(space: other), in: tree).folder)
        case .first, .last: resolved = wanted
        }
        let back = placeBack(space.folder, in: tree.spaces.spaces)
        tree.spaces.spaces = try SpaceOrderPolicy.reordered(tree.spaces.spaces, moving: space.folder, to: resolved)
        let position = SpaceOrderPolicy.position(of: space.folder, in: tree.spaces.spaces) ?? 0
        let path = FolderPath(space: space.folder)
        return Step(edit: .folderOrder(path, place: resolved), from: space.folder.rawValue, to: "place \(position)", reverse: [.folderOrder(path, place: back)])
    }

    static func relocate(_ folder: FolderPath, to target: FolderPath, in tree: inout VaultTree) {
        let moved: (VaultPath) -> VaultPath = { path in
            guard folder.contains(path) else { return path }
            return VaultPath(rawValue: target.rawValue + path.rawValue.dropFirst(folder.rawValue.count))
        }
        tree.notes = tree.notes.map(moved)
        tree.files = tree.files.map(moved)
        tree.subfolders = tree.subfolders.filter { $0 != folder }.map { $0.moved(from: folder, to: target) }
        var spaces = tree.spaces
        if folder.isSpace, target.isSpace {
            spaces.spaces = spaces.spaces.map { $0.folder == folder.space ? $0.renamed(to: target.space) : $0 }
            if spaces.captureSpace == folder.space { spaces.captureSpace = target.space }
            if spaces.archiveSpace == folder.space { spaces.archiveSpace = target.space }
            if spaces.dailySpace == folder.space { spaces.dailySpace = target.space }
        } else if folder.isSpace {
            spaces.spaces.removeAll { $0.folder == folder.space }
            if spaces.archiveSpace == folder.space { spaces.archiveSpace = spaces.captureSpace }
            tree.subfolders.append(target)
        } else if target.isSpace {
            spaces.spaces.append(Space(folder: target.space, icon: SpaceIcon.folder.symbol, defaultType: NoteType.defaultName))
        } else {
            tree.subfolders.append(target)
        }
        tree.spaces = spaces
    }
}
