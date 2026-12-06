import Foundation
import SlateDomain

struct VersionChangeFile: Identifiable, Equatable {
    let path: VaultPath
    let name: String
    let systemImage: String
    let isRemoved: Bool

    var id: VaultPath {
        path
    }
}
