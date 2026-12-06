import MCP

extension MCPToolCatalog {
    static let guideTools: [Tool] = [
        tool("slate_guide", "Read the guide to Slate, the app of the owner: what it can do, its folders and notes, keys, folder colours and icons, projects, versions, the notes folder on disk, the slate command and these tools. Without topic: the list of topics. Answer questions about Slate from this text, not from memory.", [
            "topic": text("One topic from the list, like keys, folders or look."),
        ], required: [], readOnly: true),
    ]
}
