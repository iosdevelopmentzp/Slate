import Foundation

package struct VaultEditPlan: Hashable, Sendable {
    package var steps: [VaultEdit]

    package init(steps: [VaultEdit]) {
        self.steps = steps
    }

    package init(_ step: VaultEdit) {
        steps = [step]
    }
}
