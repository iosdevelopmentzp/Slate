import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct ToasterTests {
    @Test func copyWritesTheValueAndShowsTheLabel() {
        var written: [String] = []
        let toaster = Toaster { written.append($0) }

        toaster.copy("ABC-123-fix-the-crash", label: "Branch")

        #expect(written == ["ABC-123-fix-the-crash"])
        #expect(toaster.text == "Branch copied")
        #expect(toaster.actionTitle == nil)
    }

    @Test func aNewMessageReplacesTheOldOne() {
        let toaster = Toaster { _ in }

        toaster.show("First", action: ToastAction(title: "Undo") {})
        toaster.show("Second")

        #expect(toaster.text == "Second")
        #expect(toaster.actionTitle == nil)
    }

    @Test func actionRunsOnceAndDismisses() {
        let toaster = Toaster { _ in }
        var runs = 0
        toaster.show("Moved to the Trash", action: ToastAction(title: "Undo") { runs += 1 })

        #expect(toaster.actionTitle == "Undo")
        toaster.performAction()
        toaster.performAction()

        #expect(runs == 1)
        #expect(toaster.text == nil)
    }

    @Test func aToastIsInformationUnlessItSaysOtherwise() {
        let toaster = Toaster { _ in }

        toaster.show("Slate found no such note")
        #expect(toaster.role == .info)

        toaster.show("The backup failed.", role: .error)
        #expect(toaster.role == .error)
    }

    @Test func aCopyIsASuccess() {
        let toaster = Toaster { _ in }

        toaster.copy("/tmp/Notes/A.md", label: "Path")

        #expect(toaster.role == .success)
    }

    @Test func onlyAToastWithUndoHasACountdown() {
        let toaster = Toaster { _ in }

        toaster.show("Link copied")
        #expect(toaster.countdown == nil)

        toaster.show("Moved to the Trash", action: ToastAction(title: "Undo") {})
        #expect(toaster.countdown == Toaster.undoDuration)

        toaster.dismiss()
        #expect(toaster.countdown == nil)
    }

    @Test func undoStaysForFiveSecondsAndOtherToastsForFour() {
        #expect(Toaster.lifetime(hasAction: true) == .seconds(5))
        #expect(Toaster.lifetime(hasAction: false) == .seconds(4))
    }

    @Test func everyToastGetsANewSerial() {
        let toaster = Toaster { _ in }

        toaster.show("First")
        let first = toaster.serial
        toaster.show("First")

        #expect(toaster.serial == first + 1)
    }
}
