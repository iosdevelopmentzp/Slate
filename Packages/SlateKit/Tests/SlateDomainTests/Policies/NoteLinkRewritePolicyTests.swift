import Foundation
import Testing
@testable import SlateDomain

@Suite struct NoteLinkRewritePolicyTests {
    private let moved = NoteMoveMap(from: VaultPath(rawValue: "Work/Plan.md"), to: VaultPath(rawValue: "Archive/Old/Plan.md"))
    private let reader = VaultPath(rawValue: "Home/Index.md")

    private func rewrite(_ text: String, at path: VaultPath? = nil, now: VaultPath? = nil, moves: NoteMoveMap? = nil) -> String {
        let at = path ?? reader
        return NoteLinkRewritePolicy.rewrite(text, at: at, now: now ?? at, moves: moves ?? moved)
    }

    @Test func aRelativeLinkToAMovedNoteGetsTheNewPath() {
        #expect(rewrite("See [the plan](../Work/Plan.md) now.") == "See [the plan](../Archive/Old/Plan.md) now.")
    }

    @Test func theHeadingPartAndTheTitleStay() {
        #expect(rewrite(#"[a](../Work/Plan.md#Goals "Goals")"#) == #"[a](../Archive/Old/Plan.md#Goals "Goals")"#)
    }

    @Test func aPercentEncodedLinkIsFoundAndWrittenWithEncodedSpaces() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Work/My Plan.md"), to: VaultPath(rawValue: "Work/Clients/My Plan.md"))
        #expect(rewrite("[a](../Work/My%20Plan.md)", moves: moves) == "[a](../Work/Clients/My%20Plan.md)")
    }

    @Test func anAngleLinkStaysAnAngleLink() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Work/My Plan.md"), to: VaultPath(rawValue: "Home/My Plan.md"))
        #expect(rewrite("[a](<../Work/My Plan.md>)", moves: moves) == "[a](<My Plan.md>)")
    }

    @Test func aSpaceWikilinkFollowsTheNoteToItsNewFolder() {
        #expect(rewrite("[[Work/Plan]] and [[work/plan#Goals|the plan]]") == "[[Archive/Plan]] and [[Archive/Plan#Goals|the plan]]")
    }

    @Test func aPlainWikilinkStays() {
        #expect(rewrite("[[Plan]]") == "[[Plan]]")
    }

    @Test func aWikilinkInTheSameSpaceStays() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Work/Plan.md"), to: VaultPath(rawValue: "Work/Clients/Plan.md"))
        #expect(rewrite("[[Work/Plan]]", moves: moves) == "[[Work/Plan]]")
    }

    @Test func aNewStemGoesIntoTheWikilink() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Work/Plan.md"), to: VaultPath(rawValue: "Home/Plan 2.md"))
        #expect(rewrite("[[Work/Plan]]", moves: moves) == "[[Home/Plan 2]]")
    }

    @Test func aLinkToANoteOfTheSameNameInAnotherFolderStays() {
        let text = "[a](../Home/Plan.md) [[Home/Plan]] [b](Plan.md)"
        #expect(rewrite(text) == text)
    }

    @Test func linksInCodeStay() {
        let text = "`[a](../Work/Plan.md)`\n```\n[[Work/Plan]]\n[b](../Work/Plan.md)\n```\n"
        #expect(rewrite(text) == text)
    }

    @Test func imagesAndWebLinksStay() {
        let text = "![a](../Work/Plan.md) [b](https://example.com/Work/Plan.md) [c](mailto:Plan.md)"
        #expect(rewrite(text) == text)
    }

    @Test func aMovedNoteKeepsItsLinksToNotesThatStayed() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Work/A.md"), to: VaultPath(rawValue: "Work/Clients/A.md"))
        let text = "[b](B.md) [c](../Home/C.md)"
        let rewritten = rewrite(text, at: VaultPath(rawValue: "Work/A.md"), now: VaultPath(rawValue: "Work/Clients/A.md"), moves: moves)
        #expect(rewritten == "[b](../B.md) [c](../../Home/C.md)")
    }

    @Test func twoNotesMovedTogetherKeepTheirShortLink() {
        let moves = NoteMoveMap(
            notes: [VaultPath(rawValue: "Old/A.md"), VaultPath(rawValue: "Old/B.md")],
            movedFrom: FolderPath(rawValue: "Old"),
            to: FolderPath(rawValue: "Work/Old")
        )
        let text = "[b](B.md) [[Old/B]]"
        let rewritten = rewrite(text, at: VaultPath(rawValue: "Old/A.md"), now: VaultPath(rawValue: "Work/Old/A.md"), moves: moves)
        #expect(rewritten == "[b](B.md) [[Work/B]]")
    }

    @Test func aRenamedFileGetsTheNewNameInMarkdownLinks() {
        let moves = NoteMoveMap(from: VaultPath(rawValue: "Home/Old Name.md"), to: VaultPath(rawValue: "Home/New Name.md"))
        #expect(rewrite("[x](Old%20Name.md) [y](./Old%20Name.md)", moves: moves) == "[x](New%20Name.md) [y](New%20Name.md)")
    }

    @Test func aTextWithoutLinksComesBackAsItWas() {
        let text = "Plain text\r\nwith lines"
        #expect(rewrite(text) == text)
    }

    @Test func relativePathsGoUpAndDown() {
        #expect(NoteLinkRewritePolicy.relativePath(from: VaultPath(rawValue: "A/B/N.md"), to: VaultPath(rawValue: "A/C/T.md")) == "../C/T.md")
        #expect(NoteLinkRewritePolicy.relativePath(from: VaultPath(rawValue: "A/N.md"), to: VaultPath(rawValue: "A/T.md")) == "T.md")
        #expect(NoteLinkRewritePolicy.relativePath(from: VaultPath(rawValue: "A/N.md"), to: VaultPath(rawValue: "A/B/T.md")) == "B/T.md")
    }
}
