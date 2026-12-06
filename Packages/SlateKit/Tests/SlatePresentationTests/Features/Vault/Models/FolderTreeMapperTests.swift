import SlateDomain
import Testing
@testable import SlatePresentation

@Suite struct FolderTreeMapperTests {
    private let folders = [
        FolderPath(rawValue: "Work/clients"),
        FolderPath(rawValue: "Work/Archive"),
        FolderPath(rawValue: "Work/clients/2026"),
        FolderPath(rawValue: "Home/Garden"),
    ]

    @Test func childrenAreSortedByName() {
        #expect(FolderTreeMapper.children(of: FolderPath(rawValue: "Work"), in: folders).map(\.name) == ["Archive", "clients"])
    }

    @Test func onlyExpandedFoldersShowTheirChildren() {
        let closed = FolderTreeMapper.nodes(below: SpaceName(rawValue: "Work"), folders: folders, expanded: [])
        let open = FolderTreeMapper.nodes(below: SpaceName(rawValue: "Work"), folders: folders, expanded: [FolderPath(rawValue: "Work/clients")])

        #expect(closed.map(\.id.name) == ["Archive", "clients"])
        #expect(closed.map(\.hasChildren) == [false, true])
        #expect(open.map(\.id.name) == ["Archive", "clients", "2026"])
        #expect(open.map(\.level) == [1, 1, 2])
    }

    @Test func aBigTreeIsBuiltQuickly() {
        var many: [FolderPath] = []
        for top in 0..<50 {
            for middle in 0..<10 {
                for leaf in 0..<6 {
                    many.append(FolderPath(rawValue: "Big/a\(top)/b\(middle)/c\(leaf)"))
                }
                many.append(FolderPath(rawValue: "Big/a\(top)/b\(middle)"))
            }
            many.append(FolderPath(rawValue: "Big/a\(top)"))
        }
        let start = ContinuousClock.now

        let targets = FolderTreeMapper.moveTargets(spaces: [SpaceName(rawValue: "Big")], folders: many)

        #expect(targets.count == many.count + 1)
        #expect(ContinuousClock.now - start < .seconds(1))
    }

    @Test func rowsListEachFolderAndOnlyTheSubfoldersOfOpenFolders() {
        let tree = FolderTree(folders)
        let spaces = [Space(folder: SpaceName(rawValue: "Work")), Space(folder: SpaceName(rawValue: "Home"))]

        let closed = FolderTreeMapper.rows(for: spaces, tree: tree, expanded: [], defaultFolder: SpaceName(rawValue: "Home"))
        let open = FolderTreeMapper.rows(for: spaces, tree: tree, expanded: [FolderPath(rawValue: "Work")], defaultFolder: SpaceName(rawValue: "Home"))

        #expect(closed.map(\.title) == ["Work", "Home"])
        #expect(closed.map(\.disclosure) == [.collapsed, .collapsed])
        #expect(closed.map(\.canDelete) == [true, false])
        #expect(open.map(\.title) == ["Work", "Archive", "clients", "Home"])
        #expect(open.map(\.level) == [0, 1, 1, 0])
        #expect(open.map(\.disclosure) == [.expanded, .empty, .collapsed, .collapsed])
    }

    @Test func theDotSitsOnTheFolderOfTheOpenNoteWhenItIsVisible() {
        let open = FolderPath(rawValue: "Work/clients/2026")
        let expanded: Set = [FolderPath(rawValue: "Work"), FolderPath(rawValue: "Work/clients")]

        #expect(FolderTreeMapper.dotFolder(open: open, selected: nil, expanded: expanded) == open)
        #expect(FolderTreeMapper.dotFolder(open: FolderPath(rawValue: "Home"), selected: FolderPath(rawValue: "Work"), expanded: []) == FolderPath(rawValue: "Home"))
    }

    @Test func theDotMovesToTheNearestVisibleParentOfAClosedFolder() {
        let open = FolderPath(rawValue: "Work/clients/2026")

        #expect(FolderTreeMapper.dotFolder(open: open, selected: nil, expanded: [FolderPath(rawValue: "Work")]) == FolderPath(rawValue: "Work/clients"))
        #expect(FolderTreeMapper.dotFolder(open: open, selected: nil, expanded: []) == FolderPath(rawValue: "Work"))
        #expect(FolderTreeMapper.dotFolder(open: open, selected: nil, expanded: [FolderPath(rawValue: "Work/clients")]) == FolderPath(rawValue: "Work"))
    }

    @Test func theDotGivesWayToTheSelectedFolder() {
        let open = FolderPath(rawValue: "Work/clients/2026")

        #expect(FolderTreeMapper.dotFolder(open: open, selected: open, expanded: [FolderPath(rawValue: "Work"), FolderPath(rawValue: "Work/clients")]) == nil)
        #expect(FolderTreeMapper.dotFolder(open: open, selected: FolderPath(rawValue: "Work"), expanded: []) == nil)
        #expect(FolderTreeMapper.dotFolder(open: nil, selected: nil, expanded: []) == nil)
    }

    @Test func aNewSubfolderFieldGoesAfterTheLastVisibleRowOfItsParent() {
        let rows = FolderTreeMapper.rows(
            for: [Space(folder: SpaceName(rawValue: "Work")), Space(folder: SpaceName(rawValue: "Home"))],
            tree: FolderTree(folders),
            expanded: [FolderPath(rawValue: "Work"), FolderPath(rawValue: "Work/clients")],
            defaultFolder: SpaceName(rawValue: "Home")
        )

        #expect(FolderTreeMapper.fieldAnchor(for: .newInside(FolderPath(rawValue: "Work")), in: rows) == FolderPath(rawValue: "Work/clients/2026"))
        #expect(FolderTreeMapper.fieldAnchor(for: .newTask(SpaceName(rawValue: "Home")), in: rows) == FolderPath(rawValue: "Home"))
        #expect(FolderTreeMapper.fieldAnchor(for: .new, in: rows) == nil)
        #expect(FolderTreeMapper.fieldAnchor(for: nil, in: rows) == nil)
    }
}
