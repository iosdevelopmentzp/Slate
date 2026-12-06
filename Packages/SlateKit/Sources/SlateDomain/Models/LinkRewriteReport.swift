import Foundation

package struct LinkRewriteReport: Hashable, Sendable {
    package var rewritten: [VaultPath]
    package var failed: [VaultPath]

    package init(rewritten: [VaultPath] = [], failed: [VaultPath] = []) {
        self.rewritten = rewritten
        self.failed = failed
    }
}
