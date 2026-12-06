import Foundation
import SlateDomain

struct MockAppliedPlanLog: AppliedPlanLog {
    func record(_ plan: AppliedPlan) async throws {}

    func plans() async throws -> [AppliedPlan] {
        []
    }

    func remove(_ id: String) async throws {}
}
