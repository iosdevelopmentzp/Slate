import Foundation

package struct EditorHandlers {
    package var didEndEditing: () -> Void
    package var resolveImage: (String) -> URL?
    package var openLink: (EditorLink) -> Void
    package var attachment: (String, AttachmentAction) -> Void
    package var diagram: (DiagramExport, AttachmentAction) -> Void
    package var pasteImage: (Data, String) -> Void
    package var pasteFiles: ([URL]) -> Void
    package var requestScreenshot: (ScreenshotKind) -> Void
    package var notice: (String) -> Void
    package var noteNames: () async -> [String]
    package var collapsedSections: ([String]) -> Void

    package init(
        didEndEditing: @escaping () -> Void = {},
        resolveImage: @escaping (String) -> URL? = { _ in nil },
        openLink: @escaping (EditorLink) -> Void = { _ in },
        attachment: @escaping (String, AttachmentAction) -> Void = { _, _ in },
        diagram: @escaping (DiagramExport, AttachmentAction) -> Void = { _, _ in },
        pasteImage: @escaping (Data, String) -> Void = { _, _ in },
        pasteFiles: @escaping ([URL]) -> Void = { _ in },
        requestScreenshot: @escaping (ScreenshotKind) -> Void = { _ in },
        notice: @escaping (String) -> Void = { _ in },
        noteNames: @escaping () async -> [String] = { [] },
        collapsedSections: @escaping ([String]) -> Void = { _ in }
    ) {
        self.didEndEditing = didEndEditing
        self.resolveImage = resolveImage
        self.openLink = openLink
        self.attachment = attachment
        self.diagram = diagram
        self.pasteImage = pasteImage
        self.pasteFiles = pasteFiles
        self.requestScreenshot = requestScreenshot
        self.notice = notice
        self.noteNames = noteNames
        self.collapsedSections = collapsedSections
    }
}
