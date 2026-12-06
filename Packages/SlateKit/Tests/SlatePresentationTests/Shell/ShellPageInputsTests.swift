import CoreGraphics
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ShellPageInputsTests {
    private let title = ShellPageInput(frame: CGRect(x: 560, y: 700, width: 600, height: 34), isTextView: false)
    private let text = ShellPageInput(frame: CGRect(x: 560, y: 0, width: 700, height: 640), isTextView: true)
    private let find = ShellPageInput(frame: CGRect(x: 560, y: 650, width: 300, height: 22), isTextView: false)
    private let cell = ShellPageInput(frame: CGRect(x: 600, y: 300, width: 120, height: 20), isTextView: true)

    @Test func theTextIsTheLargestTextView() {
        #expect(ShellPageInputs.text(in: [title, cell, text]) == 2)
    }

    @Test func theTitleIsTheHighestInputAboveTheText() {
        #expect(ShellPageInputs.title(in: [text, find, title, cell]) == 2)
    }

    @Test func aPageWithoutAnInputAboveTheTextHasNoTitle() {
        #expect(ShellPageInputs.title(in: [text, cell]) == nil)
    }

    @Test func withoutATextTheHighestInputIsTheTitle() {
        #expect(ShellPageInputs.title(in: [find, title]) == 1)
        #expect(ShellPageInputs.text(in: [find, title]) == nil)
    }
}
