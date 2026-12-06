import AppKit

extension RichTextController {
    var scrollOffset: CGFloat {
        scrollView.contentView.bounds.minY + scrollView.contentInsets.top
    }

    var visibleTop: CGFloat {
        textView.visibleRect.minY + scrollView.contentInsets.top
    }

    func apply(topInset: CGFloat) {
        guard scrollView.contentInsets.top != topInset else { return }
        scrollView.automaticallyAdjustsContentInsets = false
        scrollView.contentInsets = NSEdgeInsets(top: topInset, left: 0, bottom: 0, right: 0)
    }

    func scroll(toTop y: CGFloat) {
        textView.scroll(CGPoint(x: 0, y: max(y, 0) - scrollView.contentInsets.top))
    }

    func scroll(toTopOf y: () -> CGFloat?) {
        guard var target = y() else { return }
        scroll(toTop: target)
        guard scrollView.contentInsets.top > 0, let layout = textView.textLayoutManager else { return }
        for _ in 0..<Self.settleSteps {
            layout.textViewportLayoutController.layoutViewport()
            guard let moved = y(), abs(moved - target) > 0.5 else { return }
            target = moved
            scroll(toTop: target)
        }
    }

    private static let settleSteps = 3
}
