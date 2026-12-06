import Foundation

enum EditorBanner: Equatable {
    case saveFailed
    case changedOnDisk
    case recovered(savedAt: Date)
    case agentChanged(at: Date)
}
