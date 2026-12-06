import Foundation

package enum SpaceOrderPolicy {

    package static func reordered(_ spaces: [Space], moving name: SpaceName, to place: SpacePlace) throws -> [Space] {
        guard let index = spaces.firstIndex(where: { $0.folder == name }) else { throw VaultEditError.noFolder(name.rawValue) }
        let moving = spaces[index]
        var rest = spaces
        rest.remove(at: index)
        let group = rest.indices.filter { rest[$0].isProject == moving.isProject }
        let target: Int
        switch place {
        case .first:
            target = group.first ?? rest.count
        case .last:
            target = group.last.map { $0 + 1 } ?? rest.count
        case .before(let other), .after(let other):
            guard other != name else { throw VaultEditError.sameFolder(name.rawValue) }
            guard let otherIndex = rest.firstIndex(where: { $0.folder == other }) else { throw VaultEditError.noFolder(other.rawValue) }
            guard rest[otherIndex].isProject == moving.isProject else { throw VaultEditError.otherGroup(name.rawValue, other.rawValue) }
            if case .after = place {
                target = otherIndex + 1
            } else {
                target = otherIndex
            }
        }
        rest.insert(moving, at: target)
        return rest
    }

    package static func place(of name: SpaceName, by offset: Int, in spaces: [Space]) -> SpacePlace? {
        guard let index = spaces.firstIndex(where: { $0.folder == name }), offset != 0 else { return nil }
        let group = spaces[index].isProject
        let candidates = offset < 0 ? Array(spaces.indices.prefix(upTo: index).reversed()) : Array(spaces.indices.suffix(from: index + 1))
        guard let neighbor = candidates.first(where: { spaces[$0].isProject == group }) else { return nil }
        return offset < 0 ? .before(spaces[neighbor].folder) : .after(spaces[neighbor].folder)
    }

    package static func position(of name: SpaceName, in spaces: [Space]) -> Int? {
        guard let space = spaces.first(where: { $0.folder == name }) else { return nil }
        return spaces.filter { $0.isProject == space.isProject }.firstIndex { $0.folder == name }.map { $0 + 1 }
    }
}
