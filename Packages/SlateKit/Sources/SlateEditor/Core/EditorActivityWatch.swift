import AppKit

final class EditorActivityWatch: NSObject {
    var onEdge: ((Bool) -> Void)?
    var onTyping: (() -> Void)?
    private(set) var isPast = false
    private var edge = ScrollEdge(threshold: 0)
    private weak var controller: RichTextController?
    private var findBar: NSKeyValueObservation?

    func attach(to controller: RichTextController) {
        guard self.controller !== controller else { return }
        self.controller = controller
        let clip = controller.scrollView.contentView
        clip.postsBoundsChangedNotifications = true
        NotificationCenter.default.addObserver(self, selector: #selector(boundsChanged), name: NSView.boundsDidChangeNotification, object: clip)
        NotificationCenter.default.addObserver(self, selector: #selector(textChanged), name: NSText.didChangeNotification, object: controller.textView)
        findBar = controller.scrollView.observe(\.isFindBarVisible) { [weak self] _, _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.check()
            }
        }
    }

    func update(edge: ScrollEdge) {
        guard self.edge != edge else { return }
        self.edge = edge
        check()
    }

    func check() {
        guard let controller else { return }
        let past = edge.isPast(offset: controller.scrollOffset, wasPast: isPast) && controller.scrollView.isFindBarVisible == false
        guard past != isPast else { return }
        isPast = past
        onEdge?(past)
    }

    @objc private func boundsChanged() {
        check()
    }

    @objc private func textChanged() {
        onTyping?()
    }
}
