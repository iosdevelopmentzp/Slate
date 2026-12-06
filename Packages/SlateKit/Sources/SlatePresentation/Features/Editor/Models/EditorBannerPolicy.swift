import Foundation

enum EditorBannerPolicy {
    static func banner(saveState: SaveState, hasConflict: Bool, recoveredAt: Date?, agentChangedAt: Date?) -> EditorBanner? {
        if case .failed = saveState { return .saveFailed }
        if hasConflict { return .changedOnDisk }
        if let recoveredAt { return .recovered(savedAt: recoveredAt) }
        if let agentChangedAt { return .agentChanged(at: agentChangedAt) }
        return nil
    }
}
