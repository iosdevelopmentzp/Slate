import Foundation

struct SearchResultSet: Equatable {
    var groups: [SearchResultGroup] = []
    var files: [FileSearchRowModel] = []
    var countText = ""
    var limitText: String?
    var order: [SearchResultID] = []

    var isEmpty: Bool {
        order.isEmpty
    }

    static let empty = SearchResultSet()
}
