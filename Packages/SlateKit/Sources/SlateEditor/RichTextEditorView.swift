import AppKit
import SwiftUI

package struct RichTextEditorView: NSViewRepresentable {
    package static let sideMargin: CGFloat = 16
    static let topMargin: CGFloat = 8
    static let bottomMargin: CGFloat = 96

    @Binding private var markdown: String
    private let configuration: EditorConfiguration
    private let commands: EditorCommands
    private let focus: EditorFocusRequest?
    private let insertion: EditorInsertion?
    private let handlers: EditorHandlers
    private let collapsedSections: [String]
    private let imageRevision: Int

    package init(
        markdown: Binding<String>,
        configuration: EditorConfiguration,
        commands: EditorCommands,
        focus: EditorFocusRequest? = nil,
        insertion: EditorInsertion? = nil,
        handlers: EditorHandlers = EditorHandlers(),
        collapsedSections: [String] = [],
        imageRevision: Int = 0
    ) {
        _markdown = markdown
        self.configuration = configuration
        self.commands = commands
        self.focus = focus
        self.insertion = insertion
        self.handlers = handlers
        self.collapsedSections = collapsedSections
        self.imageRevision = imageRevision
    }

    package func makeCoordinator() -> Coordinator {
        Coordinator(controller: RichTextController(configuration: configuration))
    }

    package func makeNSView(context: Context) -> NSScrollView {
        let controller = context.coordinator.controller
        controller.handlers = handlers
        controller.commands = commands
        controller.onMarkdownChange = { [weak coordinator = context.coordinator] value in
            guard let coordinator else { return }
            coordinator.markdown?.wrappedValue = value
        }
        context.coordinator.markdown = $markdown
        controller.setMarkdown(markdown)
        if let insertion { controller.handleInsertion(token: insertion.token) }
        controller.apply(collapsedSections: collapsedSections)
        link(controller, context: context)
        return controller.scrollView
    }

    package func updateNSView(_ view: NSScrollView, context: Context) {
        let controller = context.coordinator.controller
        context.coordinator.markdown = $markdown
        controller.handlers = handlers
        if controller.commands !== commands { controller.commands = commands }
        controller.apply(configuration: configuration)
        controller.setMarkdown(markdown)
        controller.apply(collapsedSections: collapsedSections)
        controller.apply(insertion: insertion)
        controller.apply(focus: focus)
        link(controller, context: context)
        if context.coordinator.imageRevision != imageRevision {
            context.coordinator.imageRevision = imageRevision
            controller.reloadImages()
        }
    }

    private func link(_ controller: RichTextController, context: Context) {
        guard let link = context.environment.editorPlaceLink else { return }
        link.controller = controller
        guard link.pendingPlace != nil else { return }
        controller.takePlace(from: link)
    }

    package final class Coordinator {
        let controller: RichTextController
        var markdown: Binding<String>?
        var imageRevision = 0

        init(controller: RichTextController) {
            self.controller = controller
        }
    }
}
