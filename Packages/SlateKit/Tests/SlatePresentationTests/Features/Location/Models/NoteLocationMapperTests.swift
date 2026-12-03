import SlateDomain
import SlateUI
import Testing
@testable import SlatePresentation

@MainActor
@Suite struct NoteLocationMapperTests {
    private let work = Space(folder: SpaceName(rawValue: "Work"), color: .orange)
    private let app = Space(folder: SpaceName(rawValue: "App"), icon: SetProjectUseCase.projectIcon, color: .green)

    @Test func everyFolderOfTheNoteIsASegmentThatShowsItsWholePath() {
        let model = NoteLocationMapper.model(for: VaultPath(rawValue: "Work/iOS/ABC-123/ABC-123 Login.md"), spaces: [work])

        #expect(model.segments.map(\.title) == ["Work", "iOS", "ABC-123"])
        #expect(model.segments.map(\.folder) == [
            FolderPath(rawValue: "Work"),
            FolderPath(rawValue: "Work/iOS"),
            FolderPath(rawValue: "Work/iOS/ABC-123"),
        ])
        #expect(model.segments.last?.hint == "Show Work/iOS/ABC-123 in the list")
    }

    @Test func theIconAndTintComeFromTheTopFolder() {
        let folder = NoteLocationMapper.model(for: VaultPath(rawValue: "Work/Plan.md"), spaces: [work, app])
        let project = NoteLocationMapper.model(for: VaultPath(rawValue: "App/ABC-1 Fix/ABC-1 Fix.md"), spaces: [work, app])

        #expect(folder.icon == "folder.fill")
        #expect(folder.tint == .orange)
        #expect(project.icon == SetProjectUseCase.projectIcon)
        #expect(project.tint == .green)
    }

    @Test func aFolderThatIsNotKnownIsGrey() {
        let model = NoteLocationMapper.model(for: VaultPath(rawValue: "Loose/Plan.md"), spaces: [work])

        #expect(model.icon == "folder.fill")
        #expect(model.tint == .secondary)
    }

    @Test func aNoteAtTheTopOfTheNotesFolderShowsAllNotes() {
        let model = NoteLocationMapper.model(for: VaultPath(rawValue: "Plan.md"), spaces: [work])

        #expect(model.segments == [LocationSegment(folder: nil, title: "Notes folder", hint: "Show all notes in the list")])
        #expect(model.variants.count == 1)
    }

    @Test func aLongPathHidesTheMiddleFoldersFirst() {
        let model = NoteLocationMapper.model(for: VaultPath(rawValue: "A/B/C/D/Plan.md"), spaces: [])
        let titles = model.variants.map { items in
            items.map { item in
                switch item {
                case .folder(let segment): segment.title
                case .more(let hidden): "…" + hidden.map(\.title).joined()
                }
            }
        }

        #expect(titles == [
            ["A", "B", "C", "D"],
            ["A", "…B", "C", "D"],
            ["A", "…BC", "D"],
        ])
    }

    @Test func twoFoldersAreNeverShortened() {
        let model = NoteLocationMapper.model(for: VaultPath(rawValue: "A/B/Plan.md"), spaces: [])

        #expect(model.variants.count == 1)
    }
}
