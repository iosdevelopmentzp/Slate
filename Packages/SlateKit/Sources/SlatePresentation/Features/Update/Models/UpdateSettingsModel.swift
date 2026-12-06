import Foundation

struct UpdateSettingsModel: Equatable {
    let version: String
    let status: String
    let canCheck: Bool
    let canUpdate: Bool

    static let preview = UpdateSettingsModel(version: "Version a1b2c3d", status: "Slate is up to date.", canCheck: true, canUpdate: false)
}
