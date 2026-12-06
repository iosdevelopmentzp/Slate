import Foundation

extension VaultEditPlanner {
    static func topCreated(before: [FolderPath], after tree: VaultTree) -> FolderPath? {
        let known = Set(before)
        return tree.folders.filter { known.contains($0) == false }.min(by: shallowFirst)
    }

    static func shallowFirst(_ first: FolderPath, _ second: FolderPath) -> Bool {
        (first.depth, first.rawValue) < (second.depth, second.rawValue)
    }

    static func lookBack(_ space: Space, in tree: VaultTree) -> [VaultEdit] {
        let folder = FolderPath(space: space.folder)
        return [
            .folderLook(folder, color: space.color, icon: space.icon),
            .folderOrder(folder, place: placeBack(space.folder, in: tree.spaces.spaces)),
        ]
    }

    static func placeBack(_ name: SpaceName, in spaces: [Space]) -> SpacePlace {
        guard let index = spaces.firstIndex(where: { $0.folder == name }) else { return .last }
        let group = spaces[index].isProject
        guard let next = spaces[(index + 1)...].first(where: { $0.isProject == group }) else { return .last }
        return .before(next.folder)
    }

    static func header(of note: VaultPath, in tree: VaultTree) -> NoteHeader? {
        tree.noteTexts[note].map { FrontmatterParser.parse($0).header }
    }

    static func deleteWarning(files: Int, project: Bool) -> String? {
        let parts = [
            files > 0 ? VaultEditError.trashedFilesStay(files).localizedDescription : nil,
            project ? VaultEditError.projectStays.localizedDescription : nil,
        ].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
}
