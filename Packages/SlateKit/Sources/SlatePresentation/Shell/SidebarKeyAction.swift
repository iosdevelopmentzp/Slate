import Foundation
import SlateDomain

enum SidebarKeyAction: Equatable {
    case expand(FolderPath)
    case collapse(FolderPath)
    case show(ListSource)
}
