import CoreGraphics

enum SettingsPage: String, CaseIterable, Identifiable {
    case general
    case shortcuts

    static let windowSize = CGSize(width: 600, height: 640)
    static let minimumSize = CGSize(width: 520, height: 360)

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .general: "General"
        case .shortcuts: "Shortcuts"
        }
    }

    var icon: String {
        switch self {
        case .general: "gearshape"
        case .shortcuts: "keyboard"
        }
    }
}
