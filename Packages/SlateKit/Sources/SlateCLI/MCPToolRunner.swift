import Foundation
import MCP
import SlateDomain

struct MCPToolRunner: Sendable {
    static let notePrefix = "slate://note/"

    let root: URL
    let ports: Ports
    let useCases: UseCases
    let open: @Sendable (URL) async throws -> Void
    var executable: ExecutableStamp?

    func call(_ name: String, arguments: [String: Value]?) async -> CallTool.Result {
        do {
            guard executable?.isReplaced != true else { throw AgentError.serverOutdated }
            guard let check = MCPArgumentCheck(named: name) else { throw AgentError.unknownTool(name) }
            try check.check(arguments ?? [:])
            _ = try await useCases.reindex.execute(.all)
            let answer = try await run(name, MCPArguments(arguments))
            return CallTool.Result(content: [.text(text: answer, annotations: nil, _meta: nil)])
        } catch {
            return CallTool.Result(content: [.text(text: error.localizedDescription, annotations: nil, _meta: nil)], isError: true)
        }
    }

    private func run(_ name: String, _ arguments: MCPArguments) async throws -> String {
        switch name {
        case "list_folders": try await listFolders()
        case "list_notes": try await listNotes(arguments)
        case "search_notes": try await searchNotes(arguments)
        case "read_note": try await readNote(arguments)
        case "create_note": try await createNote(arguments)
        case "append_to_note": try await appendToNote(arguments)
        case "update_note": try await updateNote(arguments)
        case "read_section": try await readSection(arguments)
        case "update_section": try await updateSection(arguments)
        case "replace_in_note": try await replaceInNote(arguments)
        case "list_backlinks": try await listBacklinks(arguments)
        case "batch_edit": try await batchEdit(arguments)
        case "set_plan_item": try await setPlanItem(arguments)
        case "list_questions": try await listQuestions(arguments)
        case "answer_question": try await answerQuestion(arguments)
        case "move_note": try await moveNote(arguments)
        case "rename_note": try await renameNote(arguments)
        case "trash_note": try await trashNote(arguments)
        case "list_trash": try await listTrash()
        case "restore_note": try await restoreNote(arguments)
        case "move_folder": try await moveFolder(arguments)
        case "attach_image": try await attachImage(arguments)
        case "open_in_slate": try await openInSlate(arguments)
        case "project_context": try await projectContext(arguments)
        case "start_task": try await startTask(arguments)
        case "set_task_status": try await setTaskStatus(arguments)
        case "log_progress": try await logProgress(arguments)
        case "add_file": try await addFile(arguments)
        case "list_files": try await listFiles(arguments)
        case "read_file": try await readFile(arguments)
        case "replace_in_file": try await replaceInFile(arguments)
        case "update_file": try await updateFile(arguments)
        case "trash_file": try await trashFile(arguments)
        case "save_version": try await saveVersion(arguments)
        default: try await runAreaTool(name, arguments)
        }
    }

    private func runAreaTool(_ name: String, _ arguments: MCPArguments) async throws -> String {
        if let answer = try await runFolderTool(name, arguments) { return answer }
        if let answer = try await runItemTool(name, arguments) { return answer }
        if let answer = try await runPlanTool(name, arguments) { return answer }
        if let answer = try await runGuideTool(name, arguments) { return answer }
        throw AgentError.unknownTool(name)
    }

    func resources() async throws -> [Resource] {
        _ = try await useCases.reindex.execute(.all)
        let summaries = try await ports.index.summaries(space: nil).sorted { $0.updated > $1.updated }
        return summaries.prefix(50).map { summary in
            Resource(name: summary.title, uri: Self.uri(for: summary.id), description: summary.path.rawValue, mimeType: "text/markdown")
        }
    }

    func readResource(_ uri: String) async throws -> String {
        guard uri.hasPrefix(Self.notePrefix), let id = String(uri.dropFirst(Self.notePrefix.count)).removingPercentEncoding else {
            throw AgentError.noteNotFound(uri)
        }
        _ = try await useCases.reindex.execute(.all)
        let path = try await notePath(id: id)
        return String(decoding: try await ports.files.read(path).data, as: UTF8.self)
    }

    static func uri(for id: NoteID) -> String {
        notePrefix + (id.rawValue.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))) ?? id.rawValue)
    }

    func permissions() async throws -> AgentPermissions {
        try await ports.config.agentPermissions()
    }

    func notePath(id raw: String) async throws -> VaultPath {
        let reference = Self.noteID(in: raw.trimmingCharacters(in: .whitespacesAndNewlines))
        if let summary = try await ports.index.summary(id: NoteID(rawValue: reference)) {
            return summary.path
        }
        if reference.lowercased().hasSuffix(".\(VaultPath.noteExtension)") {
            return try AgentPathPolicy.notePath(from: reference, root: root)
        }
        let titled = try await ports.index.summaries(space: nil).filter { $0.title.caseInsensitiveCompare(reference) == .orderedSame }
        guard titled.count == 1, let summary = titled.first else { throw AgentError.noteNotFound(raw) }
        return summary.path
    }

    static func noteID(in reference: String) -> String {
        if reference.hasPrefix(notePrefix) {
            return String(reference.dropFirst(notePrefix.count)).removingPercentEncoding ?? reference
        }
        if reference.hasPrefix("slate://"), let id = URLComponents(string: reference)?.queryItems?.first(where: { $0.name == "id" })?.value {
            return id
        }
        return reference
    }

    func notePath(_ arguments: MCPArguments) async throws -> VaultPath {
        if let id = arguments.string("id") {
            return try await notePath(id: id)
        }
        if let path = arguments.string("path") {
            return try AgentPathPolicy.notePath(from: path, root: root)
        }
        throw AgentError.missingArgument("id or path")
    }

    func folders() async throws -> [FolderPath] {
        let spaces = try await ports.config.spaces().spaces.map { FolderPath(space: $0.folder) }
        return (spaces + (try await ports.files.folders())).sorted { $0.rawValue.localizedStandardCompare($1.rawValue) == .orderedAscending }
    }

    func existingFolder(_ raw: String) async throws -> FolderPath {
        let folder = try AgentPathPolicy.folder(from: raw, root: root)
        guard let found = try await folders().first(where: { StemPolicy.isSame($0.rawValue, folder.rawValue) }) else {
            throw AgentError.noFolder(raw)
        }
        return found
    }

    func document(at path: VaultPath) async throws -> NoteDocument {
        try NoteCodec.decode(try await ports.files.read(path))
    }

    func beforeWrite() async {
        _ = try? await useCases.snapshot.execute(push: false)
    }

    func afterWrite(_ tool: String, title: String, path: VaultPath) async {
        await record(tool, title: title, path: path)
        await snapshot("agent: \(tool) \(title)")
    }

    func record(_ tool: String, title: String, path: VaultPath) async {
        try? await ports.agentChanges.record(AgentChange(date: ports.clock.now(), tool: tool, title: title, path: path))
    }

    func snapshot(_ message: String) async {
        _ = try? await useCases.snapshot.execute(push: false, message: message)
    }

    func json(_ object: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    func summaryObject(_ summary: NoteSummary) -> [String: Any] {
        var object: [String: Any] = [
            "id": summary.id.rawValue,
            "title": summary.title,
            "folder": summary.path.folder,
            "path": summary.path.rawValue,
            "updated": ISO8601DateFormatter().string(from: summary.updated),
            "pinned": summary.pinned,
            "preview": summary.preview,
        ]
        if summary.type != NoteType.defaultName {
            object["type"] = summary.type
        }
        if summary.id.isPathBased {
            object["plainFile"] = true
        }
        object["status"] = summary.status?.rawValue
        object["ticket"] = summary.ticket
        return object
    }
}
