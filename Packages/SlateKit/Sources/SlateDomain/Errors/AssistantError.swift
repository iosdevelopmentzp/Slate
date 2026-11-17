import Foundation

package enum AssistantError: LocalizedError, Hashable, Sendable {
    case notInstalled
    case failed(String)
    case emptyAnswer

    package var errorDescription: String? {
        switch self {
        case .notInstalled:
            "Slate cannot find the claude command. Install Claude Code and sign in, then try again."
        case .failed(let message):
            "Claude could not answer: \(message)"
        case .emptyAnswer:
            "Claude gave an empty answer. Try again."
        }
    }
}
