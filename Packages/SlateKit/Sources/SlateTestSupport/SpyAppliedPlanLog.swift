import Foundation
import SlateDomain

package final class SpyAppliedPlanLog: AppliedPlanLog, @unchecked Sendable {
    private let lock = NSLock()
    private var _plans: [AppliedPlan] = []

    package init() {}

    package var kept: [AppliedPlan] {
        lock.withLock { _plans }
    }

    package func record(_ plan: AppliedPlan) async throws {
        lock.withLock {
            _plans.append(plan)
            _plans = Array(_plans.suffix(AppliedPlan.kept))
        }
    }

    package func plans() async throws -> [AppliedPlan] {
        lock.withLock { _plans }
    }

    package func remove(_ id: String) async throws {
        lock.withLock { _plans.removeAll { $0.id == id } }
    }
}
