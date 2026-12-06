import MCP
import SlateDomain

extension MCPToolCatalog {
    static let folderTools: [Tool] = [
        tool("create_folder", "Make a folder. A missing parent folder is made too. Agents may do this only in folders the owner allows.", [
            "folder": text("The path of the new folder, like Notes/Archive."),
        ], required: ["folder"]),
        tool("delete_folder", "Delete a folder, as in Slate: its notes move to the parent folder, or to the default folder for a top-level folder, and its other files go to the macOS Trash. Needs the owner's permission to move notes to the Trash. Ask the owner first.", [
            "folder": text("The folder to delete, like Notes/Old."),
        ], required: ["folder"], destructive: true),
        tool("set_folder_look", "Set the colour, the icon or both of a top-level folder. Sub-folders have no colour and no icon.", [
            "folder": text("The top-level folder, like Notes."),
            "color": text("One of \(SpaceColor.allCases.map(\.rawValue).joined(separator: ", "))."),
            "icon": text("One of \(SpaceIcon.allCases.map(\.name).joined(separator: ", ")), or its symbol, like star.fill."),
        ], required: ["folder"]),
    ]
}
