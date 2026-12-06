import Foundation

package struct NoteMoveMap: Hashable, Sendable {
    package struct Move: Hashable, Sendable {
        package let old: VaultPath
        package let new: VaultPath

        package init(old: VaultPath, new: VaultPath) {
            self.old = old
            self.new = new
        }
    }

    package let moves: [Move]
    private let byPath: [String: Int]
    private let bySpaceAndStem: [String: Int]

    package init(_ moves: [Move]) {
        let real = moves.filter { $0.old != $0.new }
        self.moves = real
        var byPath: [String: Int] = [:]
        var bySpaceAndStem: [String: Int] = [:]
        for (index, move) in real.enumerated() {
            byPath[move.old.rawValue.lowercased()] = byPath[move.old.rawValue.lowercased()] ?? index
            if let space = move.old.space {
                let key = Self.key(space: space.rawValue, stem: move.old.stem)
                bySpaceAndStem[key] = bySpaceAndStem[key] ?? index
            }
        }
        self.byPath = byPath
        self.bySpaceAndStem = bySpaceAndStem
    }

    package init(from old: VaultPath, to new: VaultPath) {
        self.init([Move(old: old, new: new)])
    }

    package init(notes: [VaultPath], movedFrom folder: FolderPath, to target: FolderPath) {
        self.init(notes.map { Move(old: $0, new: VaultPath(rawValue: target.rawValue + $0.rawValue.dropFirst(folder.rawValue.count))) })
    }

    package var isEmpty: Bool {
        moves.isEmpty
    }

    package func target(of path: VaultPath) -> VaultPath? {
        byPath[path.rawValue.lowercased()].map { moves[$0].new }
    }

    package func move(space: String, stem: String) -> Move? {
        bySpaceAndStem[Self.key(space: space, stem: stem)].map { moves[$0] }
    }

    private static func key(space: String, stem: String) -> String {
        space.lowercased() + "/" + stem.lowercased()
    }
}
