import Foundation
import SlateDomain

struct FolderIcon: Hashable {
    let symbol: String
    let title: String

    init(_ icon: SpaceIcon, title: String) {
        symbol = icon.symbol
        self.title = title
    }

    static let all = [
        FolderIcon(.folder, title: "Folder"),
        FolderIcon(.star, title: "Star"),
        FolderIcon(.heart, title: "Heart"),
        FolderIcon(.idea, title: "Idea"),
        FolderIcon(.book, title: "Book"),
        FolderIcon(.work, title: "Work"),
        FolderIcon(.home, title: "Home"),
        FolderIcon(.shopping, title: "Shopping"),
        FolderIcon(.travel, title: "Travel"),
        FolderIcon(.school, title: "School"),
        FolderIcon(.nature, title: "Nature"),
        FolderIcon(.music, title: "Music"),
        FolderIcon(.photos, title: "Photos"),
        FolderIcon(.gifts, title: "Gifts"),
        FolderIcon(.tools, title: "Tools"),
        FolderIcon(.people, title: "People"),
    ]
}
