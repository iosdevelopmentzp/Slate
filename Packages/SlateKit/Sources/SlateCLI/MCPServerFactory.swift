import Foundation
import MCP
import SlateDomain

enum MCPServerFactory {
    static let instructions = "Slate notes: Markdown files in folders. Read CLAUDE.md in the notes folder for the rules. Find a note with list_notes or search_notes, read it with read_note, read one part with read_section. Change a few lines with replace_in_note or update_section, add text with append_to_note, make several changes in one call with batch_edit, and replace the whole body with update_note only when most of it changes. A note id argument also takes the note path, its slate:// link or its exact title. A folder argument also takes the absolute path of the folder or its slate://folder link. Move or rename a folder with move_folder; bring back a trashed note with list_trash and restore_note. Files that are not notes: list_files, read_file, replace_in_file, update_file, trash_file. The owner asks agents questions with > [!QUESTION] callouts in notes: find them with list_questions and answer with answer_question."

    static func instructions(for match: ProjectMatch?, root: URL) -> String {
        guard let match else {
            return instructions + " When you work in a code repository, call project_context with its path to find its Slate project and keep the task documentation there."
        }
        let folder = root.appendingPathComponent(match.space.folder.rawValue, isDirectory: true).path
        return instructions + " This working directory belongs to the Slate project \(match.space.folder.rawValue) (\(folder)). At the start of a session call project_context. " + MCPToolRunner.projectRules
    }

    static func server(runner: MCPToolRunner, instructions: String = instructions) async -> Server {
        let server = Server(
            name: "slate",
            version: VersionCommand.version,
            instructions: instructions,
            capabilities: Server.Capabilities(resources: .init(subscribe: false, listChanged: false), tools: .init(listChanged: true))
        )
        await server.withMethodHandler(ListTools.self) { _ in
            ListTools.Result(tools: MCPToolCatalog.tools)
        }
        await server.withMethodHandler(CallTool.self) { parameters in
            await runner.call(parameters.name, arguments: parameters.arguments)
        }
        await server.withMethodHandler(ListResources.self) { _ in
            ListResources.Result(resources: try await runner.resources())
        }
        await server.withMethodHandler(ListResourceTemplates.self) { _ in
            ListResourceTemplates.Result(templates: [
                Resource.Template(uriTemplate: MCPToolRunner.notePrefix + "{id}", name: "note", description: "The text of a Slate note, by its id.", mimeType: "text/markdown"),
            ])
        }
        await server.withMethodHandler(ReadResource.self) { parameters in
            ReadResource.Result(contents: [.text(try await runner.readResource(parameters.uri), uri: parameters.uri, mimeType: "text/markdown")])
        }
        return server
    }
}
