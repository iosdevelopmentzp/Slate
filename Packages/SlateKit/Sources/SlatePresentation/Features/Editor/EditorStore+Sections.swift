import Foundation
import SlateDomain

extension EditorStore {
    static let taskLogSection = "1 \(TaskLogPolicy.heading)"

    var collapsedSections: [String] {
        sectionFolds.sections(for: document?.id, default: defaultCollapsedSections)
    }

    func setCollapsedSections(_ sections: [String]) {
        sectionFolds.set(sections, for: document?.id, default: defaultCollapsedSections)
    }

    private var defaultCollapsedSections: [String] {
        document?.header.type == NoteType.task.name ? [Self.taskLogSection] : []
    }
}
