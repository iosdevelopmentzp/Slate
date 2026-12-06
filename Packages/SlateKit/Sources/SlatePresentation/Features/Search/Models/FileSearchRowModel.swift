import Foundation
import SlateDomain

struct FileSearchRowModel: Identifiable, Hashable {
    let id: VaultPath
    let name: String
    let excerpt: String
    let isImage: Bool
    let words: [String]

    var resultID: SearchResultID {
        .file(id)
    }

    static let preview = FileSearchRowModel(
        id: VaultPath(rawValue: "MyApp/ABC-123 Fix login/crash.log"),
        name: "crash.log",
        excerpt: "…Fatal error: unexpectedly found nil while unwrapping…",
        isImage: false,
        words: ["fatal"]
    )
}
