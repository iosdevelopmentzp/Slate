import Foundation

package enum GuideError: LocalizedError, Hashable, Sendable {
    case unknownTopic(String)

    package var errorDescription: String? {
        switch self {
        case .unknownTopic(let name):
            "There is no topic “\(name)”. The topics are: \(SlateGuide.topics.map(\.id).joined(separator: ", "))."
        }
    }
}
