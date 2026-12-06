import Foundation

package struct VaultEditPreview: Hashable, Sendable {
    package struct Step: Hashable, Sendable {
        package let edit: VaultEdit
        package var refusal: String?
        package var from: String
        package var to: String?
        package var notes: Int?
        package var files: Int?
        package var linksChanged: [VaultPath]

        package init(edit: VaultEdit, refusal: String? = nil, from: String, to: String? = nil, notes: Int? = nil, files: Int? = nil, linksChanged: [VaultPath] = []) {
            self.edit = edit
            self.refusal = refusal
            self.from = from
            self.to = to
            self.notes = notes
            self.files = files
            self.linksChanged = linksChanged
        }

        package var canRun: Bool {
            refusal == nil
        }
    }

    package var steps: [Step]
    package var tree: VaultTree

    package init(steps: [Step], tree: VaultTree) {
        self.steps = steps
        self.tree = tree
    }

    package var canRun: Bool {
        steps.allSatisfy(\.canRun)
    }
}
