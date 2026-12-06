import SwiftUI

package enum BlockBannerRole: Equatable, CaseIterable {
    case info
    case warning
    case danger
    case agent
    case update

    package var tint: Color {
        switch self {
        case .info: TokenColor.info
        case .warning: TokenColor.warning
        case .danger: TokenColor.danger
        case .agent: TokenColor.agent
        case .update: TokenColor.accent
        }
    }
}
