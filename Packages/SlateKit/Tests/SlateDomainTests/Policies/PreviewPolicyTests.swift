import Testing
@testable import SlateDomain

@Suite struct PreviewPolicyTests {
    @Test func stripsMarkdownMarks() {
        let body = """
        ## Context

        Leak after the **second** call in `ProfileViewModel`, see [the log](https://example.com) and [[Other note|that note]].

        - [ ] Break the _delegate_ cycle
        > Quote
        """

        #expect(PreviewPolicy.preview(of: body) == "Context · Leak after the second call in ProfileViewModel, see the log and that note. · Break the delegate cycle · Quote")
    }

    @Test func aHeadingAndTheNextLineAreTwoBlocks() {
        #expect(PreviewPolicy.preview(of: "# Plan\nShip on Friday") == "Plan · Ship on Friday")
    }

    @Test func linesOfOneParagraphStayTogether() {
        #expect(PreviewPolicy.preview(of: "First line\nsecond line\n\nNext paragraph") == "First line second line · Next paragraph")
    }

    @Test func eachListItemIsABlockAndItsNextLineStaysWithIt() {
        let body = "- one\n  more of one\n2. two\n- [x] three"

        #expect(PreviewPolicy.preview(of: body) == "one more of one · two · three")
    }

    @Test func calloutShowsItsTitleAndItsText() {
        #expect(PreviewPolicy.preview(of: "> [!NOTE] Heads up\n> Keep the key.") == "Heads up · Keep the key.")
        #expect(PreviewPolicy.preview(of: "> [!warning]-\n> Only the text") == "Only the text")
    }

    @Test func tableRowsShowTheirCellsWithoutPipes() {
        let body = "| Name | Size |\n| --- | :-: |\n| a | 1 |\n\nAfter"

        #expect(PreviewPolicy.preview(of: body) == "Name Size · a 1 · After")
    }

    @Test func wikilinksShowWhatTheEditorShows() {
        #expect(PreviewPolicy.preview(of: "See [[Plan]], [[Plan#Risks]] and [[Plan|the plan]].") == "See Plan, Plan#Risks and the plan.")
    }

    @Test func dropsEmbedsFootnotesAndAutolinkBrackets() {
        let body = "![[shot.png]] Read <https://example.com> first[^1]"

        #expect(PreviewPolicy.preview(of: body) == "Read https://example.com first")
    }

    @Test func dropsStrikeAndHTMLTags() {
        #expect(PreviewPolicy.preview(of: "~~old~~ <u>new</u> line<br>two") == "old new line two")
    }

    @Test func keepsEscapedMarks() {
        #expect(PreviewPolicy.preview(of: #"2 \* 3 and \[x\] and \_y\_"#) == "2 * 3 and [x] and _y_")
    }

    @Test func dropsRules() {
        #expect(PreviewPolicy.preview(of: "Above\n\n---\n\n* * *\nBelow") == "Above · Below")
    }

    @Test func skipsCodeFencesAndImages() {
        let body = "```swift\nlet x = 1\n```\n![](../_attachments/a.png)\nAfter"

        #expect(PreviewPolicy.preview(of: body) == "After")
    }

    @Test func dropsHighlightsAndColourTags() {
        let body = "A ==key point== and <mark style=\"background: #BBFABBA6;\">green</mark> <span style=\"color: #E5484D;\">red</span>, a == b"

        #expect(PreviewPolicy.preview(of: body) == "A key point and green red, a == b")
    }

    @Test func keepsSnakeCaseAndTags() {
        #expect(PreviewPolicy.preview(of: "use snake_case_names #ios") == "use snake_case_names #ios")
    }

    @Test func cutsTo200CharactersWithoutATrailingSeparator() {
        let body = String(repeating: "word ", count: 100)
        let blocks = (1...60).map { "- item \($0)" }.joined(separator: "\n")

        #expect(PreviewPolicy.preview(of: body).count <= 200)
        #expect(PreviewPolicy.preview(of: blocks).count <= 200)
        #expect(PreviewPolicy.preview(of: blocks).hasSuffix("·") == false)
    }

    @Test func emptyBodyGivesEmptyPreview() {
        #expect(PreviewPolicy.preview(of: "\n\n").isEmpty)
    }

    @Test func searchTextKeepsCodeAndPutsEachBlockOnItsOwnLine() {
        let body = "# Plan\n\n**Ship** on [Friday](https://example.com)\n\n```swift\nlet x = 1\nlet y = 2\n```\n| a | b |"

        #expect(PreviewPolicy.searchText(of: body) == "Plan\nShip on Friday\nlet x = 1 let y = 2\na b")
    }

    @Test func searchTextReadsTheWholeNote() {
        let body = (1...500).map { "Line \($0)\n" }.joined(separator: "\n")

        #expect(PreviewPolicy.searchText(of: body).hasSuffix("Line 500"))
    }

    @Test func plainTextOfOneLineDropsItsLineMarksToo() {
        #expect(PreviewPolicy.plainText(of: "## **Plan**") == "Plan")
        #expect(PreviewPolicy.plainText(of: "> [!NOTE] Watch") == "Watch")
        #expect(PreviewPolicy.plainText(of: "| a | b |") == "a b")
        #expect(PreviewPolicy.plainText(of: "---").isEmpty)
    }
}
