import MCP

extension MCPToolCatalog {
    static let itemTools: [Tool] = [
        tool("move_file", "Move a file that is not a note to another folder, rename it, or both. A missing folder is made, when agents may write there. A name without an extension keeps the old extension. Agents may do this only in folders the owner allows.", [
            "path": text("The path of the file inside the notes folder, from list_files."),
            "folder": text("The folder to move the file to, like Notes/Resources."),
            "name": text("The new file name, without the path, like summary.pdf."),
        ], required: ["path"]),
    ]
}
