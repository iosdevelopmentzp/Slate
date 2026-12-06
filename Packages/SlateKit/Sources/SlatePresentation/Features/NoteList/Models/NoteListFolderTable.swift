import Foundation
import SlateDomain

struct NoteListFolderTable {
    private var direct: [String: Int] = [:]
    private var spaces: [SpaceName: Int] = [:]
    private var tasks: [String: NoteSummary] = [:]

    init(_ summaries: [NoteSummary]) {
        var taskCandidates: [String: [NoteSummary]] = [:]
        for summary in summaries {
            guard let space = summary.space else { continue }
            spaces[space, default: 0] += 1
            let folder = summary.path.folder
            direct[folder, default: 0] += 1
            if summary.type == NoteType.task.name {
                taskCandidates[folder, default: []].append(summary)
            }
        }
        for (folder, candidates) in taskCandidates {
            tasks[folder] = TaskStatusMapper.taskNote(in: FolderPath(rawValue: folder), among: candidates)
        }
    }

    func count(in folder: FolderPath) -> Int {
        direct[folder.rawValue] ?? 0
    }

    func count(inSpace space: SpaceName) -> Int {
        spaces[space] ?? 0
    }

    func taskNote(in folder: FolderPath) -> NoteSummary? {
        tasks[folder.rawValue]
    }
}
