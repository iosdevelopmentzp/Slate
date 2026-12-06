import AppKit

extension RichTextController {
    var place: EditorPlace {
        EditorPlace(caret: textView.selectedRange().location, top: topLine())
    }

    func takePlace(from link: EditorPlaceLink) {
        guard let place = link.take(for: markdown) else { return }
        restore(place)
    }

    func restore(_ place: EditorPlace) {
        let length = storage.length
        let top = min(max(place.top, 0), length)
        let caret = min(max(place.caret, 0), length)
        let shown = isHidden(caret) ? top : caret
        textView.setSelectedRange(NSRange(location: isHidden(shown) ? 0 : shown, length: 0))
        guard top > 0 else { return }
        let shownMarkdown = markdown
        Task { @MainActor [weak self] in
            for _ in 0..<Self.placeWaitSteps {
                guard let self else { return }
                if isReadyToScroll { break }
                try? await Task.sleep(for: .milliseconds(16))
            }
            guard let self, markdown == shownMarkdown else { return }
            scroll(toLine: top)
        }
    }

    private static let placeWaitSteps = 20

    private var isReadyToScroll: Bool {
        textView.window != nil && scrollView.contentView.bounds.height > 0
    }

    func scroll(toLine location: Int) {
        guard location > 0, location <= storage.length else { return }
        scroll { [self] in lineTop(at: location) }
    }

    private func lineTop(at location: Int) -> CGFloat? {
        guard let layout = textView.textLayoutManager,
              let start = layout.location(layout.documentRange.location, offsetBy: location)
        else { return nil }
        layout.ensureLayout(for: NSTextRange(location: start))
        guard let fragment = layout.textLayoutFragment(for: start) else { return nil }
        let offset = location - layout.offset(from: layout.documentRange.location, to: fragment.rangeInElement.location)
        let line = fragment.textLineFragments.last { $0.characterRange.location <= offset }
        return fragment.layoutFragmentFrame.minY + (line?.typographicBounds.minY ?? 0) + textView.textContainerOrigin.y
    }

    private func topLine() -> Int {
        guard let layout = textView.textLayoutManager else { return 0 }
        let y = visibleTop - textView.textContainerOrigin.y + Self.lineProbeSlack
        guard y > 0, let fragment = layout.textLayoutFragment(for: CGPoint(x: 0, y: y)) else { return 0 }
        let start = layout.offset(from: layout.documentRange.location, to: fragment.rangeInElement.location)
        let inside = y - fragment.layoutFragmentFrame.minY
        let line = fragment.textLineFragments.first { $0.typographicBounds.maxY > inside }
        return start + (line?.characterRange.location ?? 0)
    }

    private static let lineProbeSlack: CGFloat = 1
}
