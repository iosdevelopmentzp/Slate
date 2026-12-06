import SlateEditor
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct FormatBarMapperTests {
    @Test func theStyleMenuNamesTheCurrentStyle() {
        let state = EditorStyleState(kind: .subheading)

        #expect(FormatBarMapper.styleName(for: state) == "Subheading")
        #expect(FormatBarMapper.styles(for: state).map(\.title) == ["Title", "Heading", "Subheading", "Body", "Code Block"])
        #expect(FormatBarMapper.styles(for: state).filter(\.isCurrent).map(\.id) == [.subheading])
    }

    @Test func activeStylesAreTinted() {
        let state = EditorStyleState(kind: .checklist, inline: [.bold], isLink: true)

        #expect(FormatBarMapper.textButtons(for: state).filter(\.isActive).map(\.id) == ["bold"])
        #expect(FormatBarMapper.blockButtons(for: state).filter(\.isActive).map(\.id) == ["checklist", "link"])
    }

    @Test func codeTurnsTextButtonsOffButKeepsCodeImageFileAndTable() {
        let state = EditorStyleState(kind: .monospaced, canFormatText: false)

        #expect(FormatBarMapper.textButtons(for: state).allSatisfy { $0.isEnabled == false })
        #expect(FormatBarMapper.blockButtons(for: state).filter(\.isEnabled).map(\.id) == ["code", "image", "file", "table"])
        #expect(FormatBarMapper.blockButtons(for: state).filter(\.isActive).map(\.id) == ["code"])
    }

    @Test func hintsShowTheShortcut() {
        let hints = (FormatBarMapper.textButtons(for: EditorStyleState()) + FormatBarMapper.blockButtons(for: EditorStyleState())).map(\.hint)

        #expect(hints == ["Bold (⌘B)", "Italic (⌘I)", "Strikethrough (⇧⌘X)", "Checklist (⇧⌘L)", "Bulleted List (⇧⌘7)", "Numbered List (⇧⌘9)", "Quote (⌘')", "Code Block (⇧⌘M)", "Link (⌘K)", "Image (⇧⌘I)", "Attach File (⇧⌘A)", "Table (⌥⌘T)"])
    }

    @Test func moreButtonsHoldDividerScreenshotAndFormatJSON() {
        let models = FormatBarMapper.moreButtons(for: EditorStyleState(kind: .monospaced, canFormatText: false))

        #expect(models.map(\.command) == [.divider, .screenshot, .formatJSON])
        #expect(models.map(\.hint) == ["Divider", "Screenshot (⇧⌘S)", "Format JSON (⌥⇧⌘J)"])
        #expect(models.allSatisfy { $0.isEnabled })
    }

    @Test func inATableCellTheTextButtonsAndLinkWork() {
        let state = EditorStyleState(kind: .table, canFormatText: false, isInCell: true)

        #expect(FormatBarMapper.textButtons(for: state).allSatisfy { $0.isEnabled })
        #expect(FormatBarMapper.blockButtons(for: state).filter(\.isEnabled).map(\.id) == ["link", "image", "file", "table"])
    }

    @Test func theColourMenuMarksTheCurrentColours() {
        var inline = InlineStyle.bold
        inline.highlight = .green
        inline.textColor = .red
        let state = EditorStyleState(inline: inline)

        #expect(FormatBarMapper.highlightChoices(for: state).map(\.title) == ["Yellow", "Green", "Blue", "Pink", "Purple", "Remove Highlight"])
        #expect(FormatBarMapper.highlightChoices(for: state).filter(\.isCurrent).map(\.command) == [.highlight(.green)])
        #expect(FormatBarMapper.textColorChoices(for: state).map(\.title) == ["Red", "Orange", "Green", "Blue", "Grey", "Default Colour"])
        #expect(FormatBarMapper.textColorChoices(for: state).filter(\.isCurrent).map(\.command) == [.textColor(.red)])
        #expect(FormatBarMapper.colorBarTint(for: state) == HighlightColor.green.swatch)
    }

    @Test func theBlockButtonsAreTheListsThenTheInserts() {
        let state = EditorStyleState()

        #expect(FormatBarMapper.listButtons(for: state).map(\.id) == ["checklist", "bulleted", "numbered", "quote", "code"])
        #expect(FormatBarMapper.insertButtons(for: state).map(\.id) == ["link", "image", "file", "table"])
        #expect(FormatBarMapper.blockButtons(for: state) == FormatBarMapper.listButtons(for: state) + FormatBarMapper.insertButtons(for: state))
    }

    @Test func theMenuHoldsTheFoldedGroupsInTheirOrder() {
        let state = EditorStyleState()

        #expect(FormatBarMapper.foldedGroups(.none, for: state).isEmpty)
        #expect(FormatBarMapper.foldedGroups(.more, for: state).map { $0.map(\.id) } == [["divider", "screenshot", "formatJSON"]])
        #expect(FormatBarMapper.foldedGroups(.inserts, for: state).map { $0.map(\.id) } == [["link", "image", "file", "table"], ["divider", "screenshot", "formatJSON"]])
        #expect(FormatBarMapper.foldedGroups(.text, for: state).count == 4)
        #expect(FormatBarMapper.foldedGroups(.text, for: state).first?.map(\.id) == ["bold", "italic", "strikethrough"])
    }

    @Test func anEqualStateGivesEqualModels() {
        let first = EditorStyleState(kind: .bullet, inline: [.italic])
        let second = EditorStyleState(kind: .bullet, inline: [.italic])

        #expect(FormatBarMapper.textButtons(for: first) == FormatBarMapper.textButtons(for: second))
        #expect(FormatBarMapper.blockButtons(for: first) == FormatBarMapper.blockButtons(for: second))
        #expect(FormatBarMapper.styles(for: first) == FormatBarMapper.styles(for: second))
        #expect(FormatBarMapper.highlightChoices(for: first) == FormatBarMapper.highlightChoices(for: second))
    }

    @Test func aCaretMoveChangesOnlyTheButtonsWhoseStateChanged() {
        let before = FormatBarMapper.textButtons(for: EditorStyleState(inline: [.bold])) + FormatBarMapper.blockButtons(for: EditorStyleState(inline: [.bold]))
        let after = FormatBarMapper.textButtons(for: EditorStyleState(inline: [.italic])) + FormatBarMapper.blockButtons(for: EditorStyleState(inline: [.italic]))

        let changed = zip(before, after).filter { $0 != $1 }.map(\.0.id)

        #expect(changed == ["bold", "italic"])
    }

    @Test func theStyleMenuHasRealKeyEquivalents() {
        let keys = FormatBarMapper.styles(for: EditorStyleState()).map(\.key)

        #expect(keys == ["t", "h", "j", "b", "m"])
    }

    @Test func onlyYellowHasTheHighlightKey() {
        let choices = FormatBarMapper.highlightChoices(for: EditorStyleState()) + FormatBarMapper.textColorChoices(for: EditorStyleState())

        #expect(choices.compactMap(\.key) == ["e"])
        #expect(choices.first { $0.key != nil }?.command == .highlight(.yellow))
    }

    @Test func theColourBarIsYellowWithoutAColour() {
        #expect(FormatBarMapper.colorBarTint(for: EditorStyleState()) == HighlightColor.yellow.swatch)
    }
}
