import Foundation

package struct EditorPlace: Equatable, Sendable, Codable {
    package static let start = EditorPlace(caret: 0, top: 0)

    package let caret: Int
    package let top: Int

    package init(caret: Int, top: Int) {
        self.caret = caret
        self.top = top
    }
}
