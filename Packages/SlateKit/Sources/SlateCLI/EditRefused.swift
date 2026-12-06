import Foundation

struct EditRefused: LocalizedError {
    let reason: String

    var errorDescription: String? {
        "\(reason) Nothing was changed."
    }
}
