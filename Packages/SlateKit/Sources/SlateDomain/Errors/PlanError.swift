import Foundation

package enum PlanError: LocalizedError, Hashable, Sendable {
    case notJSON
    case version(Int)
    case noSteps
    case notAnObject(Int)
    case unknownStep(Int, String)
    case missingKey(Int, String, String)
    case unknownKey(Int, String, String, accepted: [String])
    case badValue(Int, String, String)
    case nothingToUndo
    case noPlan(String, kept: [String])

    package var errorDescription: String? {
        switch self {
        case .notJSON:
            "The plan is not JSON. A plan is an object like {\"version\": 1, \"steps\": [{\"do\": \"folder.new\", \"path\": \"Work/Archive\"}]}."
        case .version(let version):
            "The plan has version \(version). Slate reads plans of version 1."
        case .noSteps:
            "The plan has no steps. Put them in a list named steps."
        case .notAnObject(let number):
            "Step \(number) is not an object with a do key."
        case .unknownStep(let number, let kind):
            "Step \(number): \(kind) is not a step of Slate. Steps: \(VaultEditPlanCodec.kinds.joined(separator: ", "))."
        case .missingKey(let number, let kind, let key):
            "Step \(number) (\(kind)) needs \(key)."
        case .unknownKey(let number, let kind, let key, let accepted):
            "Step \(number) (\(kind)) does not take \(key). It takes: \(accepted.joined(separator: ", "))."
        case .badValue(let number, let kind, let reason):
            "Step \(number) (\(kind)): \(reason)"
        case .nothingToUndo:
            "There is no applied plan to put back."
        case .noPlan(let id, let kept):
            kept.isEmpty
                ? "No applied plan has the id \(id). There is no applied plan to put back."
                : "No applied plan has the id \(id). Slate keeps these: \(kept.joined(separator: ", "))."
        }
    }
}
