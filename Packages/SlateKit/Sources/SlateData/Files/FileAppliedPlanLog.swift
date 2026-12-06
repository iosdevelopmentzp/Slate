import Foundation
import SlateDomain

actor FileAppliedPlanLog: AppliedPlanLog {
    static let fileName = "applied-plans.json"

    let url: URL

    init(url: URL) {
        self.url = url
    }

    func record(_ plan: AppliedPlan) throws {
        try save(Array((try plans() + [plan]).suffix(AppliedPlan.kept)))
    }

    func plans() throws -> [AppliedPlan] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let root = try JSONSerialization.jsonObject(with: try Data(contentsOf: url)) as? [String: Any]
        return (root?["plans"] as? [[String: Any]] ?? []).compactMap(Self.plan)
    }

    func remove(_ id: String) throws {
        try save(try plans().filter { $0.id != id })
    }

    private func save(_ plans: [AppliedPlan]) throws {
        let object: [String: Any] = ["version": VaultEditPlanCodec.version, "plans": plans.map(Self.object)]
        let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try (data + Data("\n".utf8)).write(to: url, options: .atomic)
    }

    private static func object(_ plan: AppliedPlan) -> [String: Any] {
        [
            "id": plan.id,
            "date": ISO8601DateFormatter().string(from: plan.date),
            "done": plan.done.map(VaultEditPlanCodec.object),
            "reverse": plan.reverse.map(VaultEditPlanCodec.object),
        ]
    }

    private static func plan(_ object: [String: Any]) -> AppliedPlan? {
        guard let id = object["id"] as? String,
              let date = (object["date"] as? String).flatMap({ ISO8601DateFormatter().date(from: $0) }),
              let done = try? edits(object["done"]),
              let reverse = try? edits(object["reverse"])
        else { return nil }
        return AppliedPlan(id: id, date: date, done: done, reverse: reverse)
    }

    private static func edits(_ value: Any?) throws -> [VaultEdit] {
        try (value as? [Any] ?? []).enumerated().map { try VaultEditPlanCodec.edit($0.element, number: $0.offset + 1, anyIcon: true) }
    }
}
