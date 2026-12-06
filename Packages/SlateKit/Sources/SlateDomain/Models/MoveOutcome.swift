import Foundation

package struct MoveOutcome<Value: Hashable & Sendable>: Hashable, Sendable {
    package let value: Value
    package let links: LinkRewriteReport

    package init(value: Value, links: LinkRewriteReport = LinkRewriteReport()) {
        self.value = value
        self.links = links
    }
}
