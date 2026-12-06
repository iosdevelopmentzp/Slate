import Foundation
import SlateDomain

struct ListToolbarModel: Equatable {
    let title: String
    let count: String
    let canSort: Bool
    let changesFolder: FolderPath?
    let canCreate: Bool
}
