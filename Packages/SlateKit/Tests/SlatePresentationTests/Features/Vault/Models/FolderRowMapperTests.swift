import CoreGraphics
import Foundation
import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@Suite struct FolderRowMapperTests {
    private let notes = SpaceName(rawValue: "Notes")

    @Test func folderGetsItsColourIconAndCount() {
        let space = Space(folder: SpaceName(rawValue: "Ideas"), icon: "lightbulb.fill", color: .yellow)

        let model = FolderRowMapper.model(for: space, count: 4, defaultFolder: notes)

        #expect(model.title == "Ideas")
        #expect(model.icon == "lightbulb.fill")
        #expect(model.tint == .yellow)
        #expect(model.count == 4)
        #expect(model.canDelete)
        #expect(model.deleteQuestion == "Delete \u{201C}Ideas\u{201D}? Its 4 notes move to Notes.")
    }

    @Test func plainOrMissingIconBecomesAFilledFolder() {
        #expect(FolderRowMapper.model(for: Space(folder: notes, icon: "folder"), count: 0, defaultFolder: notes).icon == "folder.fill")
        #expect(FolderRowMapper.model(for: Space(folder: notes), count: 0, defaultFolder: notes).icon == "folder.fill")
    }

    @Test func theDefaultFolderCannotBeDeleted() {
        #expect(FolderRowMapper.model(for: Space(folder: notes), count: 0, defaultFolder: notes).canDelete == false)
    }

    @Test func questionSaysHowManyNotesMove() {
        let work = Space(folder: SpaceName(rawValue: "Work"))

        #expect(FolderRowMapper.model(for: work, count: 0, defaultFolder: notes).deleteQuestion == "Delete \u{201C}Work\u{201D}? It has no notes.")
        #expect(FolderRowMapper.model(for: work, count: 1, defaultFolder: notes).deleteQuestion == "Delete \u{201C}Work\u{201D}? Its note moves to Notes.")
    }

    @Test func everyColourHasATintAndATitle() {
        #expect(Set(SpaceColor.allCases.map(FolderTint.tint)).count == SpaceColor.allCases.count)
        #expect(SpaceColor.allCases.map(FolderTint.title).allSatisfy { $0.isEmpty == false })
    }

    @Test func aTopFolderRowKeepsItsLookAndNamesTheDefaultFolderAsTarget() {
        let space = Space(folder: SpaceName(rawValue: "Ideas"), icon: "lightbulb.fill", color: .yellow)

        let row = FolderRowMapper.row(for: space, defaultFolder: notes, disclosure: .collapsed)

        #expect(row.id == FolderPath(rawValue: "Ideas"))
        #expect(row.icon == "lightbulb.fill")
        #expect(row.tint == .yellow)
        #expect(row.level == 0)
        #expect(row.disclosure == .collapsed)
        #expect(row.canDelete)
        #expect(FolderRowMapper.deleteQuestion(for: row, count: 4) == "Delete \u{201C}Ideas\u{201D}? Its 4 notes move to Notes.")
        #expect(FolderRowMapper.shortDeleteQuestion(for: row) == "Delete \u{201C}Ideas\u{201D}?")
    }

    @Test func aSubfolderRowTakesTheColourOfItsFolderAndMovesNotesToItsParent() {
        let work = Space(folder: SpaceName(rawValue: "Work"), color: .orange)
        let node = FolderNode(id: FolderPath(rawValue: "Work/Meetings/Weekly"), level: 2, hasChildren: false, isExpanded: false)

        let row = FolderRowMapper.row(for: node, space: work)

        #expect(row.title == "Weekly")
        #expect(row.icon == "folder")
        #expect(row.tint == .orange)
        #expect(row.level == 2)
        #expect(row.disclosure == .empty)
        #expect(FolderRowMapper.deleteQuestion(for: row, count: 0) == "Delete \u{201C}Weekly\u{201D}? It has no notes.")
        #expect(FolderRowMapper.deleteQuestion(for: row, count: 2) == "Delete \u{201C}Weekly\u{201D}? Its 2 notes move to Meetings.")
    }

    @Test func theArrowShowsOnlyWhenTheFolderHasSubfolders() {
        #expect(FolderRowMapper.disclosure(hasChildren: false, isExpanded: true) == .empty)
        #expect(FolderRowMapper.disclosure(hasChildren: true, isExpanded: false) == .collapsed)
        #expect(FolderRowMapper.disclosure(hasChildren: true, isExpanded: true) == .expanded)
    }

    @Test func theDotShowsOnlyOnARowThatIsNeitherSelectedNorADropTarget() {
        #expect(FolderRowMapper.look(isSelected: false, isDropTarget: false, isDotFolder: true).showsDot)
        #expect(FolderRowMapper.look(isSelected: true, isDropTarget: false, isDotFolder: true).showsDot == false)
        #expect(FolderRowMapper.look(isSelected: false, isDropTarget: true, isDotFolder: true).showsDot == false)
        #expect(FolderRowMapper.look(isSelected: false, isDropTarget: false, isDotFolder: false).showsDot == false)
    }

    @Test func aDropTargetDoesNotLookSelected() {
        let look = FolderRowMapper.look(isSelected: true, isDropTarget: true, isDotFolder: false)

        #expect(look.isDropTarget)
        #expect(look.isSelected == false)
        #expect(FolderRowMapper.look(isSelected: true, isDropTarget: false, isDotFolder: false) == FolderRowLook(isSelected: true, isDropTarget: false, showsDot: false))
    }

    @Test func everyRowPutsItsIconInOneColumnAndTheArrowHasALargeTarget() {
        #expect(FolderRowLayout.iconOffset(level: 0) == FolderRowLayout.disclosureWidth + TokenSpacing.xs)
        #expect(FolderRowLayout.iconOffset(level: 2) - FolderRowLayout.iconOffset(level: 1) == FolderRowLayout.indent)
        #expect(FolderRowLayout.leadingInset(level: -1) == 0)
        #expect(FolderRowLayout.disclosureWidth == CGFloat(20))
        #expect(FolderRowLayout.disclosureHeight == CGFloat(24))
    }
}
