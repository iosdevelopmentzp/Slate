import Foundation

package struct VaultEditReport: Hashable, Sendable {
    package enum Result: String, Hashable, Sendable {
        case done
        case wouldRun = "would run"
        case refused
        case notRun = "not run"
    }

    package enum Versions: String, Hashable, Sendable {
        case kept
        case off
    }

    package struct Step: Hashable, Sendable {
        package let kind: String
        package var from: String
        package var to: String?
        package var result: Result
        package var reason: String?
        package var notes: Int?
        package var files: Int?
        package var linksChanged: [VaultPath]

        package init(kind: String, from: String, to: String? = nil, result: Result, reason: String? = nil, notes: Int? = nil, files: Int? = nil, linksChanged: [VaultPath] = []) {
            self.kind = kind
            self.from = from
            self.to = to
            self.result = result
            self.reason = reason
            self.notes = notes
            self.files = files
            self.linksChanged = linksChanged
        }

        package init(_ preview: VaultEditPreview.Step, result: Result, reason: String? = nil) {
            self.init(
                kind: preview.edit.kind,
                from: preview.from,
                to: preview.to,
                result: result,
                reason: reason ?? preview.refusal,
                notes: preview.notes,
                files: preview.files,
                linksChanged: preview.linksChanged
            )
        }
    }

    package var dryRun: Bool
    package var steps: [Step]
    package var versions: Versions?

    package init(dryRun: Bool, steps: [Step], versions: Versions? = nil) {
        self.dryRun = dryRun
        self.steps = steps
        self.versions = versions
    }

    package var ok: Bool {
        steps.allSatisfy { $0.result == .done || $0.result == .wouldRun }
    }

    package var reason: String? {
        steps.first { $0.reason != nil }?.reason
    }
}
