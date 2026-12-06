import Foundation
import SlateDomain

enum FolderLookArguments {
    static func color(_ text: String) throws -> SpaceColor {
        guard let color = SpaceColor(rawValue: text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) else { throw VaultEditError.unknownColor(text) }
        return color
    }

    static func icon(_ text: String) throws -> String {
        guard let icon = SpaceIcon.named(text) else { throw VaultEditError.unknownIcon(text) }
        return icon.symbol
    }
}
