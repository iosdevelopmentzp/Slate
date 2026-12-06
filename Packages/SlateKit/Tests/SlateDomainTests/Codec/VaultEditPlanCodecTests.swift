import Foundation
import Testing
@testable import SlateDomain

@Suite struct VaultEditPlanCodecTests {
    private let everyKind: [VaultEdit] = [
        .folderNew(FolderPath(rawValue: "Work/Archive")),
        .folderRename(FolderPath(rawValue: "Work/Clients"), name: "People"),
        .folderMove(FolderPath(rawValue: "Old"), into: FolderPath(rawValue: "Work")),
        .folderMove(FolderPath(rawValue: "Work/Old"), into: nil),
        .folderDelete(FolderPath(rawValue: "Work/Old")),
        .folderLook(FolderPath(rawValue: "Work"), color: .green, icon: "star.fill"),
        .folderLook(FolderPath(rawValue: "Work"), color: nil, icon: "heart.fill"),
        .folderOrder(FolderPath(rawValue: "Work"), place: .before(SpaceName(rawValue: "Drafts"))),
        .folderOrder(FolderPath(rawValue: "Work"), place: .after(SpaceName(rawValue: "Drafts"))),
        .folderOrder(FolderPath(rawValue: "Work"), place: .first),
        .folderOrder(FolderPath(rawValue: "Work"), place: .last),
        .noteMove(VaultPath(rawValue: "Drafts/Idea.md"), to: FolderPath(rawValue: "Work")),
        .noteRename(VaultPath(rawValue: "Work/Idea.md"), title: "Big idea"),
        .noteTrash(VaultPath(rawValue: "Work/Idea.md")),
        .noteRestore(VaultPath(rawValue: "Work/Idea.md")),
        .notePin(VaultPath(rawValue: "Work/Idea.md"), pinned: false),
        .fileMove(VaultPath(rawValue: "Work/report.pdf"), to: FolderPath(rawValue: "Work/Archive")),
        .fileRename(VaultPath(rawValue: "Work/report.pdf"), name: "summary.pdf"),
        .fileTrash(VaultPath(rawValue: "Work/old.log")),
    ]

    private func decode(_ text: String) throws -> VaultEditPlan {
        try VaultEditPlanCodec.decode(Data(text.utf8))
    }

    @Test func everyStepKindGoesBothWays() throws {
        let plan = VaultEditPlan(steps: everyKind)

        #expect(try VaultEditPlanCodec.decode(VaultEditPlanCodec.encode(plan)) == plan)
        #expect(Set(everyKind.map(\.kind)) == Set(VaultEditPlanCodec.kinds))
    }

    @Test func thePlanOfTheGuideReads() throws {
        let plan = try decode("""
        {
          "version": 1,
          "steps": [
            { "do": "folder.new", "path": "Work/Archive" },
            { "do": "folder.move", "folder": "Old", "into": "Work/Archive" },
            { "do": "note.move", "note": "Drafts/Idea.md", "to": "Work" },
            { "do": "folder.look", "folder": "Work", "color": "Green", "icon": "Star" },
            { "do": "note.pin", "note": "Work/Idea.md" }
          ]
        }
        """)

        #expect(plan.steps == [
            .folderNew(FolderPath(rawValue: "Work/Archive")),
            .folderMove(FolderPath(rawValue: "Old"), into: FolderPath(rawValue: "Work/Archive")),
            .noteMove(VaultPath(rawValue: "Drafts/Idea.md"), to: FolderPath(rawValue: "Work")),
            .folderLook(FolderPath(rawValue: "Work"), color: .green, icon: "star.fill"),
            .notePin(VaultPath(rawValue: "Work/Idea.md"), pinned: true),
        ])
    }

    @Test func aListOfStepsWithoutTheObjectReadsToo() throws {
        #expect(try decode(#"[{"do": "folder.delete", "folder": "Old"}]"#).steps == [.folderDelete(FolderPath(rawValue: "Old"))])
    }

    @Test func anUnknownStepNamesItsNumber() {
        #expect(throws: PlanError.unknownStep(2, "folder.copy")) {
            try decode(#"{"version": 1, "steps": [{"do": "folder.new", "path": "A"}, {"do": "folder.copy", "folder": "A"}]}"#)
        }
        #expect(PlanError.unknownStep(2, "folder.copy").localizedDescription.hasPrefix("Step 2: folder.copy is not a step of Slate."))
    }

    @Test func aMissingKeyNamesTheStepAndTheKey() {
        #expect(throws: PlanError.missingKey(1, "note.move", "to")) {
            try decode(#"{"steps": [{"do": "note.move", "note": "Drafts/Idea.md"}]}"#)
        }
        #expect(PlanError.missingKey(1, "note.move", "to").localizedDescription == "Step 1 (note.move) needs to.")
    }

    @Test func anUnknownKeyIsRefused() {
        #expect(throws: PlanError.unknownKey(1, "note.move", "into", accepted: ["note", "to"])) {
            try decode(#"{"steps": [{"do": "note.move", "note": "Drafts/Idea.md", "into": "Work"}]}"#)
        }
    }

    @Test func badValuesNameTheStep() throws {
        #expect(throws: PlanError.self) { try decode(#"{"steps": [{"do": "folder.move", "folder": "Old"}]}"#) }
        #expect(throws: PlanError.self) { try decode(#"{"steps": [{"do": "folder.order", "folder": "Old", "first": true, "last": true}]}"#) }
        #expect(throws: PlanError.self) { try decode(#"{"steps": [{"do": "note.pin", "note": "A.md", "pinned": "yes"}]}"#) }
        #expect(throws: PlanError.badValue(1, "folder.look", VaultEditError.unknownIcon("rocket").localizedDescription)) {
            try decode(#"{"steps": [{"do": "folder.look", "folder": "Work", "icon": "rocket"}]}"#)
        }
        #expect(throws: PlanError.badValue(1, "folder.look", VaultEditError.unknownColor("gold").localizedDescription)) {
            try decode(#"{"steps": [{"do": "folder.look", "folder": "Work", "color": "gold"}]}"#)
        }
    }

    @Test func thePlanItselfMustBeRight() {
        #expect(throws: PlanError.notJSON) { try decode("move everything") }
        #expect(throws: PlanError.version(2)) { try decode(#"{"version": 2, "steps": [{"do": "folder.new", "path": "A"}]}"#) }
        #expect(throws: PlanError.noSteps) { try decode(#"{"version": 1, "steps": []}"#) }
        #expect(throws: PlanError.notAnObject(1)) { try decode(#"{"steps": ["folder.new"]}"#) }
    }

    @Test func anyIconIsReadBackFromTheLog() throws {
        let object: [String: Any] = ["do": "folder.look", "folder": "Inbox", "icon": "tray"]

        #expect(try VaultEditPlanCodec.edit(object, number: 1, anyIcon: true) == .folderLook(FolderPath(rawValue: "Inbox"), color: nil, icon: "tray"))
        #expect(throws: PlanError.self) { try VaultEditPlanCodec.edit(object, number: 1) }
    }
}
