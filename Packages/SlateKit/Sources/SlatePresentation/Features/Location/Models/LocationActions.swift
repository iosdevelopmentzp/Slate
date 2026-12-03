import Foundation
import SlateDomain

struct LocationActions {
    let reveal: (FolderPath?) -> Void
    let showInFinder: (FolderPath?) -> Void
    let copyPath: (FolderPath?) -> Void
    let copyLink: (FolderPath) -> Void

    static let none = LocationActions(reveal: { _ in }, showInFinder: { _ in }, copyPath: { _ in }, copyLink: { _ in })
}
