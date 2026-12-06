import AppKit
import Testing
@testable import SlateEditor

@MainActor
@Suite struct EditorActivityWatchTests {
    private let harness = EditorHarness(markdown: (1...300).map { "Paragraph number \($0)." }.joined(separator: "\n\n"))
    private let watch = EditorActivityWatch()
    private let edges = Recorder<Bool>()
    private let typing = Recorder<Void>()

    init() {
        watch.onEdge = { [edges] in edges.values.append($0) }
        watch.onTyping = { [typing] in typing.values.append(()) }
        watch.attach(to: harness.controller)
        harness.controller.apply(topInset: 100)
        watch.update(edge: ScrollEdge(threshold: 80))
    }

    private func scroll(to offset: CGFloat) {
        let clip = harness.controller.scrollView.contentView
        clip.scroll(to: NSPoint(x: 0, y: offset - 100))
        harness.controller.scrollView.reflectScrolledClipView(clip)
    }

    @Test func tellsOnlyWhenTheEdgeIsCrossed() {
        scroll(to: 40)
        scroll(to: 90)
        scroll(to: 300)
        scroll(to: 75)
        scroll(to: 20)
        scroll(to: 10)

        #expect(edges.values == [true, false])
    }

    @Test func aWiderBandOfScrollStepsTellsOnce() {
        for offset in stride(from: CGFloat(0), through: 600, by: 3) {
            scroll(to: offset)
        }

        #expect(edges.values == [true])
        #expect(watch.isPast)
    }

    @Test func aNewThresholdIsCheckedAtOnce() {
        scroll(to: 60)

        watch.update(edge: ScrollEdge(threshold: 50))

        #expect(edges.values == [true])
    }

    @Test func typingIsTold() {
        harness.textView.insertText("a", replacementRange: NSRange(location: 0, length: 0))
        harness.textView.insertText("b", replacementRange: NSRange(location: 1, length: 0))

        #expect(typing.values.count == 2)
        #expect(edges.values.isEmpty)
    }
}

private final class Recorder<Value> {
    var values: [Value] = []
}
