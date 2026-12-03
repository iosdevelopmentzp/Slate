import Foundation
import SlateDomain

struct LocationSegment: Identifiable, Equatable {
    let folder: FolderPath?
    let title: String
    let hint: String

    var id: String {
        folder?.rawValue ?? ""
    }
}
