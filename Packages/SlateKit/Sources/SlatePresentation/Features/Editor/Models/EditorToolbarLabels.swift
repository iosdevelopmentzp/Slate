import Foundation

enum EditorToolbarLabels {
    static let findInNote = "Find in Note (⌥⌘F)"
    static let headings = "Headings (⇧⌘O)"
    static let fullWidth = "Full Width (⇧⌘0)"
    static let versions = "Versions"
    static let export = "Export to Downloads"
    static let askClaude = "Ask Claude"
    static let more = "More"

    static func links(count: Int) -> String {
        guard count > 0 else { return "Links here" }
        return BacklinkRowMapper.hint(count: count)
    }

    static func fullWidthIcon(isWide: Bool) -> String {
        isWide ? "arrow.right.and.line.vertical.and.arrow.left" : "arrow.left.and.right"
    }
}
