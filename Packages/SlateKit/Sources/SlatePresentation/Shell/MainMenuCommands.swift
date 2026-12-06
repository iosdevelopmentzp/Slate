import AppKit
import SlateDomain

@MainActor
struct MainMenuCommands {
    typealias Command = MainMenuBuilder.Command

    let noteList: NoteListStore
    let search: SearchStore
    let layout: WindowLayout
    let vault: VaultStore
    let files: FolderFilesStore
    let editor: EditorStore
    let navigator: Navigator
    let settings: SettingsStore

    func file(quickNote: @escaping () -> Void) -> [Command] {
        let noteList = noteList
        let layout = layout
        let vault = vault
        return [
            Command(title: "New Note", key: "n", modifiers: [.command]) { Task { await noteList.createNote() } },
            Command(title: "New Folder", key: "n", modifiers: [.command, .shift]) {
                layout.showsSidebar = true
                vault.startNewFolder()
            },
            Command(title: "Quick Note", run: quickNote),
        ]
    }

    func note() -> [Command] {
        MenuNoteCommand.noteMenu.map(command)
    }

    func go() -> [Command] {
        let noteList = noteList
        let vault = vault
        let navigator = navigator
        let editor = editor
        let search = search
        let selectNeighbour: (Int) -> Void = { offset in
            noteList.selectNeighbour(offset, in: search.isActive ? search.results.map(\.summary) : nil)
        }
        let cycle: (Int) -> Void = { offset in
            noteList.show(ListSource.cycle(from: noteList.source, spaces: vault.spaces.map(\.folder), by: offset))
        }
        let folders = Self.goFolders(vault.spaces).enumerated().map { position, folder in
            Command(title: folder.rawValue, key: "\(position + 1)", modifiers: [.command]) { noteList.show(.space(folder)) }
        }
        return [
            Command(title: "Back", key: Self.key(NSLeftArrowFunctionKey), modifiers: [.command, .control]) { noteList.goBack() },
            Command(title: "Forward", key: Self.key(NSRightArrowFunctionKey), modifiers: [.command, .control]) { noteList.goForward() },
            Command(title: "Show in Folder", key: "r", modifiers: [.command, .option]) {
                guard let path = navigator.selectedFile ?? editor.document?.path else { return }
                vault.reveal(path.folderPath)
            },
            Command(title: "Previous Note", key: Self.key(NSUpArrowFunctionKey), modifiers: [.command], startsGroup: true) {
                if TextFocus.isEditingText { TextFocus.send(#selector(NSResponder.moveToBeginningOfDocument(_:))) } else { selectNeighbour(-1) }
            },
            Command(title: "Next Note", key: Self.key(NSDownArrowFunctionKey), modifiers: [.command]) {
                if TextFocus.isEditingText { TextFocus.send(#selector(NSResponder.moveToEndOfDocument(_:))) } else { selectNeighbour(1) }
            },
            Command(title: "Previous Folder", key: "[", modifiers: [.command, .shift]) { cycle(-1) },
            Command(title: "Next Folder", key: "]", modifiers: [.command, .shift]) { cycle(1) },
            Command(title: "All Notes", startsGroup: true) { noteList.show(.all) },
        ] + folders
    }

    func view() -> [Command] {
        let layout = layout
        let editor = editor
        return [
            Command(title: Self.foldersTitle(isShown: layout.showsSidebar), key: "0", modifiers: [.command], liveTitle: { Self.foldersTitle(isShown: layout.showsSidebar) }) {
                layout.showsSidebar.toggle()
            },
            Command(title: Self.listTitle(isShown: layout.showsList), key: "0", modifiers: [.command, .option], liveTitle: { Self.listTitle(isShown: layout.showsList) }) {
                layout.showsList.toggle()
            },
            Command(title: "Full Width", key: "0", modifiers: [.command, .shift], isOn: { editor.isWide }) { editor.toggleWide() },
        ]
    }

    func appearance() -> [Command] {
        let settings = settings
        return AppAppearance.allCases.map { choice in
            Command(title: choice.title, isOn: { settings.appearance == choice }) { settings.appearance = choice }
        }
    }

    static func goFolders(_ spaces: [Space]) -> [SpaceName] {
        spaces.prefix(9).map(\.folder)
    }

    static func foldersTitle(isShown: Bool) -> String {
        isShown ? "Hide Folders" : "Show Folders"
    }

    static func listTitle(isShown: Bool) -> String {
        isShown ? "Hide Notes List" : "Show Notes List"
    }

    private func command(_ note: MenuNoteCommand) -> Command {
        let noteList = noteList
        let editor = editor
        let hasNote = { noteList.selected != nil }
        let hasPage = { editor.document != nil && editor.document?.id == noteList.selected?.id }
        let base = { (key: String, modifiers: NSEvent.ModifierFlags, isEnabled: @escaping () -> Bool, run: @escaping () -> Void) -> Command in
            Self.command(note, key: key, modifiers: modifiers, noteList: noteList, isEnabled: isEnabled, run: run)
        }
        switch note {
        case .pin:
            return base("p", [.command, .shift], hasNote) {
                guard let selected = noteList.selected else { return }
                Task { await noteList.togglePin(selected) }
            }
        case .moveTo:
            var command = base("", [], hasNote) {}
            command.children = { moveTargets() }
            return command
        case .duplicate:
            return base("", [], hasNote) {
                guard let selected = noteList.selected else { return }
                Task { await noteList.duplicateNote(selected) }
            }
        case .showInFinder:
            let files = files
            return base("", [], hasNote) {
                guard let selected = noteList.selected else { return }
                Task { await files.reveal(selected.path) }
            }
        case .copyPath:
            return base("", [], hasNote) {
                guard let selected = noteList.selected else { return }
                noteList.copyPath(selected)
            }
        case .copyLink:
            return base("", [], hasNote) {
                guard let selected = noteList.selected else { return }
                noteList.copyLink(selected)
            }
        case .versions:
            return base("", [], hasPage) { editor.showVersions() }
        case .findInNote:
            return base("f", [.command, .option], hasPage) { _ = editor.findInNote() }
        case .exportPDF:
            return base("", [], hasPage) { Task { await editor.exportPDF() } }
        case .exportHTML:
            return base("", [], hasPage) { Task { await editor.exportHTML() } }
        case .moveToTrash:
            return base(Self.key(NSBackspaceCharacter), [.command], { true }) {
                if TextFocus.isEditingText {
                    TextFocus.send(#selector(NSResponder.deleteToBeginningOfLine(_:)))
                } else if let selected = noteList.selected {
                    noteList.requestTrash(selected.id)
                }
            }
        }
    }

    private static func command(
        _ note: MenuNoteCommand,
        key: String,
        modifiers: NSEvent.ModifierFlags,
        noteList: NoteListStore,
        isEnabled: @escaping () -> Bool,
        run: @escaping () -> Void
    ) -> Command {
        Command(
            title: note.title(isPinned: false),
            key: key,
            modifiers: modifiers,
            systemImage: note.systemImage(isPinned: false),
            startsGroup: note.startsGroup,
            isEnabled: isEnabled,
            liveTitle: { note.title(isPinned: noteList.selected?.pinned ?? false) },
            run: run
        )
    }

    private func moveTargets() -> [Command] {
        guard let selected = noteList.selected else { return [] }
        let noteList = noteList
        return NoteRowMapper.moveTargets(in: selected.path, among: vault.moveTargets).map { target in
            Command(title: target.title, systemImage: target.icon) {
                Task { await noteList.moveNote(id: selected.id, toFolder: target.id) }
            }
        }
    }

    private static func key(_ character: Int) -> String {
        String(UnicodeScalar(UInt16(character))!)
    }
}
