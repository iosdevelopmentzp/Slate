import Foundation

package protocol AppliedPlanLog: Sendable {
    func record(_ plan: AppliedPlan) async throws
    func plans() async throws -> [AppliedPlan]
    func remove(_ id: String) async throws
}
