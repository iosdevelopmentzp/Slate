import AppKit

extension RichTextController {
    static let diagramNotDrawn = "Fix the diagram first: it has an error."

    func diagramHit(at point: CGPoint) -> Int? {
        guard let layout = textView.textLayoutManager else { return nil }
        let origin = textView.textContainerOrigin
        let local = CGPoint(x: point.x - origin.x, y: point.y - origin.y)
        guard let fragment = layout.textLayoutFragment(for: local) as? RichLayoutFragment, fragment.diagram?.image != nil else { return nil }
        let frame = fragment.layoutFragmentFrame
        guard fragment.diagramRect.offsetBy(dx: frame.minX, dy: frame.minY).contains(local) else { return nil }
        let location = layout.offset(from: layout.documentRange.location, to: fragment.rangeInElement.location)
        guard location < storage.length, DiagramSource.isDiagram(block(at: location)) else { return nil }
        return location
    }

    func diagramMenu(at point: CGPoint) -> NSMenu? {
        guard let location = diagramHit(at: point) else { return nil }
        return DiagramMenu.menu(location: location, target: textView, action: #selector(RichTextView.slateDiagramAction(_:)))
    }

    func hoverDiagram(at point: CGPoint?, copyButtonX: CGFloat? = nil, top: CGFloat? = nil) {
        guard let point, let location = diagramHit(at: point), let copyButtonX, let top else {
            hideDiagramButtons()
            return
        }
        let zoomX = copyButtonX - CodeCopyButton.gap - TextBlockButton.side
        diagramZoomButton.show(location: location, at: CGPoint(x: zoomX, y: top), in: textView)
        diagramSaveButton.show(location: location, at: CGPoint(x: zoomX - CodeCopyButton.gap - TextBlockButton.side, y: top), in: textView)
    }

    func hideDiagramButtons() {
        diagramZoomButton.hide()
        diagramSaveButton.hide()
    }

    func performDiagramAction(_ action: AttachmentAction, at location: Int) {
        guard location < storage.length, DiagramSource.isDiagram(block(at: location)) else { return }
        let source = diagramSource(of: paragraphRange(at: location))
        Task { @MainActor [weak self] in
            guard let self else { return }
            guard let export = await exportedDiagram(source) else {
                handlers.notice(Self.diagramNotDrawn)
                return
            }
            handlers.diagram(export, action)
        }
    }

    func exportedDiagram(_ source: String) async -> DiagramExport? {
        let key = DiagramKey(source: source, dark: false)
        if let picture = diagrams.pictures[key] {
            return DiagramExport(picture)
        }
        await diagrams.task?.value
        if let picture = diagrams.pictures[key] {
            return DiagramExport(picture)
        }
        let picture = await diagrams.render(source, false)
        diagrams.store(picture, for: key)
        return DiagramExport(picture)
    }
}
