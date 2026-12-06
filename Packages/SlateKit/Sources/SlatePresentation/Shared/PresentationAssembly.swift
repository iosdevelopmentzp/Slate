import Foundation
import KeyboardShortcuts
import SlateDomain
import SlateUI

@MainActor
package final class PresentationAssembly {
    let events: AppEvents
    let navigator: Navigator
    package let activity: ActivityLog
    let toaster: Toaster
    let hints: HintCenter
    let press: BlockPress
    let layout: WindowLayout
    let focus: ShellFocus
    let feed: VaultChangeFeed
    let agentMarks: AgentMarks
    let updates: UpdateStore
    let vault: VaultStore
    let noteList: NoteListStore
    let files: FolderFilesStore
    let fileViewer: FileViewerStore
    let editor: EditorStore
    let panelVisibility: PanelVisibility
    let search: SearchStore
    let settings: SettingsStore
    let capture: CaptureStore
    let history: HistoryStore
    let versions: VersionsStore
    let backlinks: BacklinksStore
    let assistant: AssistantStore
    private var build = AppBuildPolicy.installed

    package init(ports: Ports, useCases: UseCases, activity: ActivityLog, vaultRoot: URL) {
        events = AppEvents()
        navigator = Navigator(store: ports.keyValues)
        self.activity = activity
        toaster = Toaster(write: PasteboardWriter.write)
        hints = HintCenter()
        press = BlockPress()
        panelVisibility = PanelVisibility()
        layout = WindowLayout(store: ports.keyValues)
        focus = ShellFocus()
        agentMarks = AgentMarks(store: ports.keyValues, log: ports.agentChanges, now: ports.clock.now())
        feed = VaultChangeFeed(watcher: ports.watcher, reindex: useCases.reindex, activity: activity, events: events, agentChanges: ports.agentChanges, clock: ports.clock, marks: agentMarks)
        vault = VaultStore(
            config: ports.config,
            createSpace: useCases.createSpace,
            renameSpace: useCases.renameSpace,
            deleteSpace: useCases.deleteSpace,
            restoreSpace: useCases.restoreSpace,
            files: ports.files,
            createFolder: useCases.createFolder,
            renameFolder: useCases.renameFolder,
            deleteFolder: useCases.deleteFolder,
            moveFolder: useCases.moveFolder,
            restoreFolder: useCases.restoreFolder,
            setProject: useCases.setProject,
            createProject: useCases.createProject,
            startTask: useCases.startTask,
            importFolder: useCases.importFolder,
            linkRepository: useCases.linkRepository,
            setSpaceLook: useCases.setSpaceLook,
            reorderSpace: useCases.reorderSpace,
            store: ports.keyValues,
            navigator: navigator,
            toaster: toaster,
            activity: activity,
            events: events
        )
        noteList = NoteListStore(
            index: ports.index,
            trash: ports.trash,
            create: useCases.create,
            updateHeader: useCases.updateHeader,
            move: useCases.move,
            duplicate: useCases.duplicate,
            trashNote: useCases.trash,
            restore: useCases.restore,
            append: useCases.append,
            openTarget: useCases.openTarget,
            navigator: navigator,
            toaster: toaster,
            activity: activity,
            events: events,
            store: ports.keyValues,
            vaultRoot: vaultRoot
        )
        files = FolderFilesStore(files: ports.files, moveFile: useCases.moveFile, workspace: ports.workspace, exporter: ports.exporter, navigator: navigator, toaster: toaster, activity: activity, events: events, vaultRoot: vaultRoot)
        fileViewer = FileViewerStore(files: ports.files, activity: activity, events: events, vaultRoot: vaultRoot)
        search = SearchStore(index: ports.index, notes: noteList, navigator: navigator, clock: ports.clock, activity: activity, events: events)
        editor = EditorStore(
            files: ports.files,
            index: ports.index,
            save: useCases.save,
            rename: useCases.rename,
            navigator: navigator,
            activity: activity,
            events: events,
            clock: ports.clock,
            importAttachment: useCases.importAttachment,
            attachScreenshot: useCases.attachScreenshot,
            append: useCases.append,
            workspace: ports.workspace,
            exporter: ports.exporter,
            vaultRoot: vaultRoot,
            panel: panelVisibility,
            toaster: toaster,
            create: useCases.create,
            journal: ports.journal,
            sectionFolds: SectionFolds(store: ports.keyValues),
            wideNotes: WideNotes(store: ports.keyValues),
            calm: EditorCalm(store: ports.keyValues),
            notePlaces: NotePlaces(store: ports.keyValues)
        )
        settings = SettingsStore(
            store: ports.keyValues,
            config: ports.config,
            loginItem: ports.loginItem,
            system: ports.system,
            index: ports.index,
            reindex: useCases.reindex,
            history: ports.history,
            vaultPath: vaultRoot.path,
            activity: activity,
            events: events
        )
        capture = CaptureStore(capture: useCases.capture, navigator: navigator, toaster: toaster, activity: activity, events: events)
        history = HistoryStore(
            history: ports.history,
            snapshot: useCases.snapshot,
            restoreVersion: useCases.restoreVersion,
            purgeTrash: useCases.purgeTrash,
            store: ports.keyValues,
            activity: activity,
            toaster: toaster,
            events: events
        )
        backlinks = BacklinksStore(load: useCases.backlinks, navigator: navigator, activity: activity, events: events)
        updates = UpdateStore(updater: ports.updater, clock: ports.clock, toaster: toaster, activity: activity)
        assistant = AssistantStore(askAssistant: useCases.askAssistant, config: ports.config, toaster: toaster, activity: activity)
        versions = VersionsStore(
            history: ports.history,
            files: ports.files,
            snapshot: useCases.snapshot,
            restoreFileVersion: useCases.restoreFileVersion,
            clearHistory: useCases.clearHistory,
            exporter: ports.exporter,
            workspace: ports.workspace,
            toaster: toaster,
            activity: activity,
            events: events
        )
    }

    package func start(build: AppBuildPolicy) {
        self.build = build
        feed.start()
        history.start()
        if build.isInstalledApp {
            KeyboardShortcuts.Name.setInstalledDefaults()
            updates.start()
        }
        Task {
            await vault.refresh()
        }
    }

    func checkForUpdates() {
        guard build.isInstalledApp else {
            toaster.show("This build does not check for updates.")
            return
        }
        Task { await updates.checkNow() }
    }

    func cancelInWindow() {
        guard search.isActive else { return }
        search.clear()
    }

    package func stop() {
        feed.stop()
        updates.stop()
        history.stop()
    }

    package func flush() async {
        editor.savePlace()
        await editor.flush()
        await fileViewer.flush()
    }

    package func pendingSave() -> (@Sendable () async -> Void)? {
        editor.savePlace()
        let save = editor.pendingSave()
        let fileSave = fileViewer.pendingSave()
        let snapshot = history.quitJob()
        guard save != nil || fileSave != nil || snapshot != nil else { return nil }
        return {
            await save?()
            await fileSave?()
            await snapshot?()
        }
    }
}
