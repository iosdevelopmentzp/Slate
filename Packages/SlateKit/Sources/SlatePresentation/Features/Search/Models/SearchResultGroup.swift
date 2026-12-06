import Foundation

struct SearchResultGroup: Identifiable, Equatable {
    let id: String
    let title: String
    let rows: [SearchResultRowModel]
}
