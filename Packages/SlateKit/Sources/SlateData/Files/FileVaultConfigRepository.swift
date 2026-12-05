import Foundation
import SlateDomain

actor FileVaultConfigRepository: VaultConfigRepository {
    static let folderName = ".slate"
    static let spacesVersion = 2

    let root: URL

    init(root: URL) {
        self.root = root
    }

    private var configFolder: URL {
        root.appendingPathComponent(Self.folderName, isDirectory: true)
    }

    private var spacesURL: URL {
        configFolder.appendingPathComponent("spaces.json")
    }

    private var linksURL: URL {
        configFolder.appendingPathComponent("links.json")
    }

    private var viewsURL: URL {
        configFolder.appendingPathComponent("views.json")
    }

    private var agentsURL: URL {
        configFolder.appendingPathComponent(AgentPermissions.fileName)
    }

    private var promptsFolder: URL {
        configFolder.appendingPathComponent("prompts", isDirectory: true)
    }

    private var actionsFolder: URL {
        configFolder.appendingPathComponent("actions", isDirectory: true)
    }

    private var typesFolder: URL {
        configFolder.appendingPathComponent("types", isDirectory: true)
    }

    func spaces() async throws -> SpacesConfig {
        let folders = try VaultFolder(root: root).spaceFolders()
        let stored = try JSONFile.object(at: spacesURL)
        let entries = (stored?["spaces"] as? [[String: Any]] ?? []).compactMap(Self.space)
        let configured = entries.isEmpty && stored == nil ? SpacesConfig.defaults.spaces : entries
        let present = Set(folders)
        var spaces = configured.filter { present.contains($0.folder) }
        let listed = Set(spaces.map(\.folder))
        spaces += folders.filter { listed.contains($0) == false }.map { Space(folder: $0, icon: "folder.fill", defaultType: NoteType.defaultName) }
        return SpacesConfig(
            spaces: spaces,
            captureSpace: (stored?["captureSpace"] as? String).map(SpaceName.init(rawValue:)) ?? SpacesConfig.legacyDefaultSpace,
            archiveSpace: (stored?["archiveSpace"] as? String).map(SpaceName.init(rawValue:)) ?? SpacesConfig.legacyDefaultSpace,
            dailySpace: (stored?["dailySpace"] as? String).map(SpaceName.init(rawValue:)) ?? SpacesConfig.defaultDailySpace
        )
    }

    func saveSpaces(_ config: SpacesConfig) async throws {
        var object = try JSONFile.object(at: spacesURL) ?? [:]
        if object["version"] == nil {
            object["version"] = 1
        }
        try JSONFile.write(Self.spacesObject(config, over: object), to: spacesURL)
    }

    static func spacesObject(_ config: SpacesConfig, over stored: [String: Any]) -> [String: Any] {
        var object = stored
        let previous = (object["spaces"] as? [[String: Any]] ?? []).reduce(into: [String: [String: Any]]()) { result, entry in
            if let folder = entry["folder"] as? String {
                result[folder] = entry
            }
        }
        object["spaces"] = config.spaces.map { space -> [String: Any] in
            var entry = previous[space.folder.rawValue] ?? [:]
            entry["folder"] = space.folder.rawValue
            entry["icon"] = space.icon ?? "folder.fill"
            entry["color"] = space.color.rawValue
            entry["defaultType"] = space.defaultType ?? NoteType.defaultName
            entry["project"] = space.project.map { Self.object(for: $0, previous: entry["project"] as? [String: Any]) }
            return entry
        }
        object["captureSpace"] = config.captureSpace.rawValue
        object["archiveSpace"] = config.archiveSpace.rawValue
        object["dailySpace"] = config.dailySpace.rawValue
        return object
    }

    func types() async throws -> [NoteType] {
        var types = NoteType.builtIn
        guard FileManager.default.fileExists(atPath: typesFolder.path) else { return types }
        let files = try FileManager.default.contentsOfDirectory(at: typesFolder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        for file in files {
            guard let object = try? JSONFile.object(at: file), let type = Self.type(from: object) else { continue }
            if let index = types.firstIndex(where: { $0.name == type.name }) {
                types[index] = type
            } else {
                types.append(type)
            }
        }
        return types
    }

    func ensureDefaults() async throws {
        let stored = try JSONFile.object(at: spacesURL)
        guard (stored?["version"] as? Int ?? 0) < Self.spacesVersion else { return }
        let current = try await spaces()
        var object = stored ?? Self.spacesObject(current, over: [:])
        if let migrated = DraftsMigrationPolicy.migrated(current) {
            try FileManager.default.createDirectory(at: root.appendingPathComponent(SpacesConfig.defaultSpace.rawValue, isDirectory: true), withIntermediateDirectories: true)
            try await keepLegacyAgentPermissions()
            object = Self.spacesObject(migrated, over: object)
        }
        object["version"] = Self.spacesVersion
        try JSONFile.write(object, to: spacesURL)
    }

    private func keepLegacyAgentPermissions() async throws {
        guard FileManager.default.fileExists(atPath: agentsURL.path) == false else { return }
        try await saveAgentPermissions(AgentPermissions(writableFolders: [SpacesConfig.legacyDefaultSpace.rawValue]))
    }

    func linkPatterns() async throws -> [LinkPattern] {
        guard let object = try JSONFile.object(at: linksURL) else { return [] }
        return (object["patterns"] as? [[String: Any]] ?? []).compactMap(Self.pattern)
    }

    func saveLinkPatterns(_ patterns: [LinkPattern]) async throws {
        var object = try JSONFile.object(at: linksURL) ?? [:]
        let previous = (object["patterns"] as? [[String: Any]] ?? []).reduce(into: [String: [String: Any]]()) { result, entry in
            if let id = entry["id"] as? String { result[id] = entry }
        }
        object["version"] = 1
        object["patterns"] = patterns.map { pattern -> [String: Any] in
            var entry = previous[pattern.id] ?? [:]
            entry["id"] = pattern.id
            entry["regex"] = pattern.regex
            entry["url"] = pattern.url
            entry["label"] = pattern.label
            entry["icon"] = pattern.icon
            return entry
        }
        try JSONFile.write(object, to: linksURL)
    }

    func views() async throws -> [SmartView] {
        guard let object = try JSONFile.object(at: viewsURL) else { return SmartView.defaults }
        return (object["views"] as? [[String: Any]] ?? []).compactMap { entry in
            guard let id = entry["id"] as? String, let title = entry["title"] as? String, let query = entry["query"] as? String else { return nil }
            return SmartView(id: id, title: title, icon: entry["icon"] as? String ?? "magnifyingglass", query: query)
        }
    }

    func actions() async throws -> [ActionDefinition] {
        guard FileManager.default.fileExists(atPath: actionsFolder.path) else { return [] }
        let files = try FileManager.default.contentsOfDirectory(at: actionsFolder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        return files.compactMap { file in
            guard let object = try? JSONFile.object(at: file), let title = object["title"] as? String, let command = object["command"] as? String else { return nil }
            return ActionDefinition(
                id: file.deletingPathExtension().lastPathComponent,
                title: title,
                icon: object["icon"] as? String,
                command: command,
                condition: (object["when"] as? String).flatMap(ActionDefinition.Condition.init(rawValue:)) ?? .always,
                output: (object["output"] as? String).flatMap(ActionDefinition.Output.init(rawValue:)) ?? .activity
            )
        }
    }

    func assistantPrompts() async throws -> [AssistantPrompt] {
        guard FileManager.default.fileExists(atPath: promptsFolder.path) else { return [] }
        let files = try FileManager.default.contentsOfDirectory(at: promptsFolder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == VaultPath.noteExtension }
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
        return files.compactMap { file in
            guard let data = try? FileCoordination.readCoordinated(file) else { return nil }
            return AssistantPromptPolicy.prompt(fileName: file.lastPathComponent, text: String(decoding: data, as: UTF8.self))
        }
    }

    func agentPermissions() async throws -> AgentPermissions {
        guard FileManager.default.fileExists(atPath: agentsURL.path) else { return AgentPermissions() }
        let data = try FileCoordination.readCoordinated(agentsURL)
        return (try? JSONDecoder().decode(AgentPermissions.self, from: data)) ?? AgentPermissions()
    }

    func saveAgentPermissions(_ permissions: AgentPermissions) async throws {
        var object = try JSONFile.object(at: agentsURL) ?? [:]
        object["version"] = permissions.version
        object["writableFolders"] = permissions.writableFolders
        object["allowCreate"] = permissions.allowCreate
        object["allowTrash"] = permissions.allowTrash
        try JSONFile.write(object, to: agentsURL)
    }

    private static func pattern(from entry: [String: Any]) -> LinkPattern? {
        guard let id = entry["id"] as? String, let regex = entry["regex"] as? String, let url = entry["url"] as? String else { return nil }
        return LinkPattern(id: id, regex: regex, url: url, label: entry["label"] as? String ?? "$0", icon: entry["icon"] as? String)
    }

    private static func space(from entry: [String: Any]) -> Space? {
        guard let folder = entry["folder"] as? String, folder.isEmpty == false else { return nil }
        let color = (entry["color"] as? String).flatMap(SpaceColor.init(rawValue:)) ?? .blue
        let project = (entry["project"] as? [String: Any]).flatMap(Self.project)
        return Space(folder: SpaceName(rawValue: folder), icon: entry["icon"] as? String, color: color, defaultType: entry["defaultType"] as? String, project: project)
    }

    private static func project(from entry: [String: Any]) -> ProjectInfo? {
        guard let id = entry["id"] as? String, id.isEmpty == false else { return nil }
        return ProjectInfo(id: id, repositories: entry["repositories"] as? [String] ?? [], remote: entry["remote"] as? String)
    }

    private static func object(for project: ProjectInfo, previous: [String: Any]?) -> [String: Any] {
        var entry = previous ?? [:]
        entry["id"] = project.id
        entry["repositories"] = project.repositories
        entry["remote"] = project.remote
        return entry
    }

    private static func type(from object: [String: Any]) -> NoteType? {
        guard let name = object["type"] as? String, name.isEmpty == false else { return nil }
        return NoteType(
            name: name,
            title: object["title"] as? String ?? name.capitalized,
            icon: object["icon"] as? String ?? "note.text",
            defaultSpace: (object["defaultSpace"] as? String).map(SpaceName.init(rawValue:)),
            fields: object["fields"] as? [String] ?? [],
            titlePattern: object["titlePattern"] as? String,
            branchPattern: object["branchPattern"] as? String,
            statuses: object["statuses"] as? [String] ?? [],
            doneStatuses: object["doneStatuses"] as? [String] ?? []
        )
    }
}
