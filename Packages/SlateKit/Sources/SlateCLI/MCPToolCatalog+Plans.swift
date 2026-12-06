import MCP
import SlateDomain

extension MCPToolCatalog {
    static let planTools: [Tool] = [
        tool("apply_plan", "Run many changes to folders, notes and files as one plan. Slate checks every step first, a later step sees the result of an earlier one, and when one step is refused nothing runs. Run it with dryRun true first and show the owner the result; apply it after the owner says yes. The answer has an undo id for undo_plan. Every step must be in folders agents may change.", [
            "plan": [
                "type": "object",
                "description": .string("The plan: {\"version\": 1, \"steps\": [...]}. Each step has do and its keys: folder.new (path), folder.rename (folder, name), folder.move (folder, into or top: true), folder.delete (folder), folder.look (folder, color, icon), folder.order (folder, before, after, first: true or last: true), note.move (note, to), note.rename (note, title), note.trash (note), note.restore (note: the path it had), note.pin (note, pinned), file.move (file, to), file.rename (file, name), file.trash (file). A note is its id, path, slate:// link or exact title."),
            ],
            "dryRun": flag("true checks the plan and changes nothing."),
        ], required: ["plan"], destructive: true),
        tool("undo_plan", "Put back the last applied plan, or the one with the id. A change by one tool, like move_folder, is a plan too. A step whose item moved since the plan is skipped and reported. Files that went to the macOS Trash do not come back.", [
            "id": text("The undo id from the answer of apply_plan or of another changing tool. Default: the last one."),
            "dryRun": flag("true shows what would be put back and changes nothing."),
        ], required: [], destructive: true),
    ]
}
