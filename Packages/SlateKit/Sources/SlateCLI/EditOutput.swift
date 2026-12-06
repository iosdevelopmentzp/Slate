import Foundation
import SlateDomain

enum EditOutput {
    static func object(_ report: VaultEditReport) -> [String: Any] {
        var object: [String: Any] = [
            "ok": report.ok,
            "dryRun": report.dryRun,
            "steps": report.steps.map(step),
        ]
        object["versions"] = report.versions?.rawValue
        object["undo"] = report.undo
        object["undone"] = report.undone
        return object
    }

    static func step(_ step: VaultEditReport.Step) -> [String: Any] {
        var object: [String: Any] = [
            "do": step.kind,
            "from": step.from,
            "result": step.result.rawValue,
            "linksChanged": step.linksChanged.map(\.rawValue),
        ]
        object["to"] = step.to
        object["reason"] = step.reason
        object["notes"] = step.notes
        object["files"] = step.files
        object["warning"] = step.warning
        return object
    }

    static func json(_ object: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    static func lines(_ report: VaultEditReport) -> [String] {
        var lines = report.steps.map(line)
        if report.dryRun {
            lines.append("Nothing was changed: this was a dry run.")
        } else if report.ok == false {
            lines.append(report.steps.contains { $0.result == .done } ? "The run stopped at the refused step." : "Nothing was changed.")
        }
        switch report.versions {
        case .kept: lines.append("Slate kept a version before and after the change.")
        case .off: lines.append("Versions are off in Settings, so no version was kept.")
        case nil: break
        }
        if let undo = report.undo {
            lines.append("To put it back: slate plan undo \(undo)")
        }
        if let undone = report.undone, report.dryRun == false {
            lines.append(report.ok ? "Put back the plan \(undone)." : "Some steps of the plan \(undone) did not run. Run slate plan undo \(undone) again to try them.")
        }
        return lines
    }

    static func line(_ step: VaultEditReport.Step) -> String {
        var text = "\(step.result.rawValue): \(step.kind) \(step.from)"
        if let to = step.to { text += " to \(to)" }
        let counts = [step.notes.map { $0 == 1 ? "1 note" : "\($0) notes" }, step.files.map { $0 == 1 ? "1 file" : "\($0) files" }].compactMap { $0 }
        if counts.isEmpty == false { text += " (\(counts.joined(separator: ", ")))" }
        if let reason = step.reason { text += ". \(reason)" }
        if let warning = step.warning { text += ". \(warning)" }
        return text
    }
}
