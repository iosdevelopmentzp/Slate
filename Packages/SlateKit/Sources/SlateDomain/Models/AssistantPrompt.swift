import Foundation

package struct AssistantPrompt: Identifiable, Hashable, Sendable {
    package let id: String
    package var title: String
    package var instruction: String

    package init(id: String, title: String, instruction: String) {
        self.id = id
        self.title = title
        self.instruction = instruction
    }
}
