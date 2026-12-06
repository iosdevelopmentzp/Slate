import Foundation
import SlateDomain

struct SidebarKeyItem: Equatable {
    let source: ListSource
    let folder: FolderPath?
    let disclosure: FolderDisclosure
}
