import SwiftUI

package enum ToastRole: Equatable, CaseIterable, Sendable {
    case success
    case info
    case error

    package var systemImage: String {
        switch self {
        case .success: "checkmark.circle.fill"
        case .info: "info.circle.fill"
        case .error: "exclamationmark.triangle.fill"
        }
    }

    package var tint: Color {
        switch self {
        case .success: TokenColor.success
        case .info: TokenColor.info
        case .error: TokenColor.danger
        }
    }
}
