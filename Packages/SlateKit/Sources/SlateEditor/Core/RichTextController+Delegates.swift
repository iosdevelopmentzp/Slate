import AppKit

extension RichTextController: NSTextViewDelegate, NSTextStorageDelegate, NSTextLayoutManagerDelegate, NSTextContentStorageDelegate {

    func textDidChange(_ notification: Notification) {
        textChanged()
    }

    func textViewDidChangeSelection(_ notification: Notification) {
        guard isEditingInternally == false else { return }
        if multiCaret.isApplying == false { dropExtraCarets() }
        pendingInline = nil
        updateOpenDiagram()
        updateTypingAttributes()
        updateState()
        updateLinkBar()
        updateWikiCompletion()
    }

    func textDidEndEditing(_ notification: Notification) {
        linkBar.hide()
        hideWikiCompletion()
        updateOpenDiagram(focused: false)
        flush()
        handlers.didEndEditing()
    }

    func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        handle(commandSelector)
    }

    func textView(_ textView: NSTextView, willChangeSelectionFromCharacterRange oldSelectedCharRange: NSRange, toCharacterRange newSelectedCharRange: NSRange) -> NSRange {
        visibleSelection(from: oldSelectedCharRange, to: newSelectedCharRange)
    }

    func textView(_ textView: NSTextView, shouldChangeTextIn affectedCharRange: NSRange, replacementString: String?) -> Bool {
        unfoldSections(touching: affectedCharRange, replacement: replacementString)
        return shouldChange(affectedCharRange, replacement: replacementString)
    }

    func undoManager(for view: NSTextView) -> UndoManager? {
        undoManager
    }

    func textView(_ view: NSTextView, menu: NSMenu, for event: NSEvent, at charIndex: Int) -> NSMenu? {
        if let diagram = diagramMenu(at: view.convert(event.locationInWindow, from: nil)) { return diagram }
        if let image = imageMenu(at: charIndex) { return image }
        if let file = fileMenu(at: charIndex) { return file }
        if commands?.state.canFormatInline == true { ColorMenu.prepend(to: menu) }
        addExportItems(to: menu)
        return linkMenu(at: charIndex, adding: menu) ?? menu
    }

    func textStorage(_ textStorage: NSTextStorage, willProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) {
        guard editedMask.contains(.editedCharacters) else { return }
        finder.noteClientStringWillChange()
    }

    func textStorage(_ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) {
        imageButton.hide()
        imageHandle.hide()
        refreshCalloutEnd(before: editedRange.location)
        if editedMask.contains(.editedCharacters) {
            findClient.storageChanged()
            clearMatchHighlights()
            shiftFolds(editedRange: editedRange, delta: delta)
        }
        storageEdited(editedMask, range: editedRange, delta: delta)
    }

    func textLayoutManager(_ textLayoutManager: NSTextLayoutManager, textLayoutFragmentFor location: any NSTextLocation, in textElement: NSTextElement) -> NSTextLayoutFragment {
        guard let paragraph = textElement as? NSTextParagraph, paragraph.attributedString.length > 0 else {
            return NSTextLayoutFragment(textElement: textElement, range: textElement.elementRange)
        }
        let attributes = paragraph.attributedString.attributes(at: 0, effectiveRange: nil)
        let decoration = ParagraphDecoration.of(attributes)
        let quoteFrame = ParagraphDecoration.quoteFrame(of: attributes)
        let isHeading = BlockAttributes(attributes).kind.headingLevel != nil
        guard decoration != .none || quoteFrame != .none || isHeading else {
            return NSTextLayoutFragment(textElement: textElement, range: textElement.elementRange)
        }
        let fragment = RichLayoutFragment(textElement: textElement, range: textElement.elementRange)
        fragment.decoration = decoration
        fragment.quoteFrame = quoteFrame
        if isHeading {
            fragment.fold = foldMark(at: textLayoutManager.offset(from: textLayoutManager.documentRange.location, to: location))
        }
        fragment.colors = styler.configuration.colors
        if fragment.hasCalloutBand, let end = textElement.elementRange?.endLocation {
            fragment.isCalloutEnd = calloutEnds(at: textLayoutManager.offset(from: textLayoutManager.documentRange.location, to: end))
        }
        fragment.fontSize = (attributes[.font] as? NSFont)?.pointSize ?? styler.size(for: .body)
        if case .callout(let marker, true) = decoration, paragraph.attributedString.string.trimmingCharacters(in: .newlines).isEmpty {
            fragment.calloutPlaceholder = CalloutKind.label(for: marker)
        }
        if decoration == .block(raw: false) {
            fragment.languageLabel = CodeLanguage.label(for: attributes[.slateLanguage] as? String)
        }
        if let area = attributes[.slateDiagramArea] as? CGFloat {
            fragment.isDiagram = true
            fragment.diagramArea = area
            fragment.diagram = attributes[.slateDiagram] as? DiagramPicture
            fragment.diagramScale = styler.configuration.scale
            fragment.hidesCode = attributes[.slateDiagramHidden] as? Bool == true
        }
        return fragment
    }

    private func calloutEnds(at next: Int) -> Bool {
        next >= storage.length || ParagraphDecoration.continuesCallout(storage.attributes(at: next, effectiveRange: nil)) == false
    }

    private func refreshCalloutEnd(before location: Int) {
        guard location > 0, location <= storage.length else { return }
        let previous = paragraphRange(at: location - 1).location
        let attributes = storage.attributes(at: previous, effectiveRange: nil)
        guard ParagraphDecoration.of(attributes).calloutMarker ?? ParagraphDecoration.quoteFrame(of: attributes).calloutMarker != nil,
              let layout = textView.textLayoutManager, let content = layout.textContentManager,
              let start = content.location(content.documentRange.location, offsetBy: previous),
              let fragment = layout.textLayoutFragment(for: start) as? RichLayoutFragment, fragment.hasCalloutBand,
              let range = fragment.textElement?.elementRange
        else { return }
        let ends = calloutEnds(at: content.offset(from: content.documentRange.location, to: range.endLocation))
        guard fragment.isCalloutEnd != ends else { return }
        fragment.isCalloutEnd = ends
        layout.invalidateLayout(for: range)
    }

    func textContentManager(_ textContentManager: NSTextContentManager, shouldEnumerate textElement: NSTextElement, options: NSTextContentManager.EnumerationOptions) -> Bool {
        guard hiddenSections.isEmpty == false, let start = textElement.elementRange?.location else { return true }
        return isHidden(textContentManager.offset(from: textContentManager.documentRange.location, to: start)) == false
    }
}
