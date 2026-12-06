---
name: panel-window
description: "How Slate's window works: the status item (NSStatusItem, not MenuBarExtra), the one main window that hides on close, the 44 pt line of controls with the window buttons in it, the columns and their motion, narrow windows, column resize, the toast, the Settings and first launch windows, system appearance, hints, global hot keys, the quick note panel and the login item. Load before changing anything in SlatePresentation/Shell (AppWindows, RootView, ShellColumns, SidebarView, ColumnResizer, MainMenuBuilder, MainMenuKeeper), WindowLayout, hints or the status item."
---

# Window

> ADR 0016: Slate has one `MainWindow` (`NSWindow` with `.moveToActiveSpace`), a Dock icon (`LSUIElement = NO`), a close button that hides the window, and `applicationShouldHandleReopen` in `AppContainer`. The old menu bar panel, `Surface` and `HostWindowReader` are gone. The frame of the window follows ADR 0031 (`docs/UX.md` section 2, `docs/ARCHITECTURE.md` 7.4). Hot keys, the capture panel and the login item follow `docs/PLAYBOOK.md` sections 1 to 3.

## The frame of the window (ADR 0031, phase `P2`)

- One 44 pt line of controls is the title bar. `MainWindow` has an empty `NSToolbar` (`.unifiedCompact`, `titlebarSeparatorStyle = .none`, transparent title bar), so the window buttons sit at x 12, centred 20 pt from the top. `RootView` ignores the safe area. Do not move the window buttons by hand: AppKit lays them out again on every resize and after the hosting view's first layout (`PLAYBOOK.md` section 14).
- `RootView` reads only `WindowLayout`; the small `Shell*` views read one store each (`docs/ARCHITECTURE.md` 7.4). Add a key button to `ShellShortcuts`, an `onChange` to `ShellObservers`.
- Window controls: `PanelToggles` holds the folders button (`sidebar.left`) and the list button (`rectangle.split.3x1`) at two fixed places after the window buttons. The first visible column starts its toolbar after `TokenLayout.windowControls`; it reads the room from `@Environment(\.shellToolbarInset)` and puts a `Spacer` of that width first in the leading part of its `BlockToolbar`, so the drag area stays behind it.
- Columns move by offset and opacity (`ShellColumns`, `ShellColumnGeometry`) with `TokenMotion.layout`. The page keeps its width during the motion and takes the new width once at the end. Never animate a column width: the note text would wrap on every frame (`WIN-5`).
- The page toolbar is `ShellPageToolbar { trailing }`: Back, Forward and the path on the left, the slot on the right. `EditorView` puts the note buttons and the saved state in the slot, `FileViewerView` the file buttons; the centre slot after the path shows the folded title of the calm page.
- `WindowLayout.showsSidebar` is the visible state: the user's saved choice (`prefersSidebar`) and the narrow rule (`isNarrow`, under 900 pt, never saved). Setting `showsSidebar` records the user's choice; in a narrow window the user may show the sidebar again until the window is wide.
- Column widths: `resize(_:to:)` per drag step, `finishResize(_:)` writes the settings once, `resetWidth(of:)` on double click. The cursor comes from `pointerStyle(.columnResize)`, never `NSCursor.push` and `pop`.
- The toast is `ShellToast` over the page column: `Toaster.show(_:action:role:)` with the roles `.success`, `.info` (default) and `.error`; Undo shows a line that runs out in five seconds.

## Status item and window

- The status item is an `NSStatusItem` with its own button, not `MenuBarExtra`: a left click calls `toggleWindow()`, a right click shows its menu (New Note, Quick Note; Show Slate, Appearance; Settings…, Quit Slate). The SwiftUI `App` body (`Slate/SlateApp.swift`) is `Settings { EmptyView() }`; `AppContainer` (the app delegate) builds `PresentationAssembly` and `AppWindows(assembly:)` and calls `start()`.
- `showWindow()`: the first call makes `MainWindow` with an `NSHostingController` for `RootView().inject(assembly)` and keeps it; later calls add one to `layout.openCount` (`ShellObservers` refreshes the list on it). It brings a window from another desktop to this one, installs the main menu through `MainMenuKeeper`, activates the app and calls `makeKeyAndOrderFront`.
- `hideWindow()` saves (`assembly.flush()`), orders the window out and hides the app unless Settings is open. `windowShouldClose` hides and returns `false` (ADR 0016); `toggleWindow()` hides only a window that is key on this desktop. `windowDidResignKey` saves too. Quit is handled in `AppContainer` (`willTerminate` runs `pendingSave()` and waits up to 3 s).
- First launch: `AppContainer` shows `FirstLaunchWindow` (a normal titled window with `FirstLaunchView`) before any `AppWindows` exists, because the ports need the notes folder. Start is the shared accent `BlockButton` with `.keyboardShortcut(.defaultAction)`.
- Settings (`openSettings`, `makeSettingsWindow`): an `NSWindow` whose content is an `NSTabViewController` with `tabStyle = .toolbar` and `toolbarStyle = .preference`, one tab per `SettingsPage` (General, Shortcuts), each an `NSHostingController` with `sizingOptions = []`, so a tab switch never resizes the window. `canPropagateSelectedChildViewControllerTitle = false` keeps the title "Slate Settings" (the picture scenes find the window by it). Frame name `SlateSettingsTabs`.
- `MainWindow` (`NSWindow`) has `[.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]`, an empty `.unifiedCompact` toolbar, normal level, `isReleasedWhenClosed = false`, `contentMinSize = WindowLayout.minimumSize`, `setFrameAutosaveName(WindowLayout.windowAutosaveName)` (`"SlateMainWindow"`), `NSHostingController.sizingOptions = [.minSize]`.
- Callbacks from AppKit hop to the main actor with `Task { @MainActor [weak self] in guard let self else { return } … }`. Never `MainActor.assumeIsolated`, never `DispatchQueue.main` (`docs/ARCHITECTURE.md` sections 3 and 11).

## Pieces

| Type | Role |
|---|---|
| `AppWindows` (Presentation/Shell) | the status item (a left click shows or hides the window, a right click opens its menu), the main window, the capture panel, the Settings window, the main menu, the global hot keys; `package` members: `init(assembly:)`, `start()`, `showWindow()`, `stop()`, `handle(_:)`, `addFromService(_:)` |
| `MainMenuBuilder`, `MenuTarget`, `MainMenuKeeper` (Shell) | the builder makes the main menu from `Command`s; each item sends `runCommand(_:)` to the `MenuTarget` that `AppWindows` keeps (the item holds it weakly). Never name the action `perform(_:)`: it becomes `performSelector:` (PLAYBOOK section 1). `MainMenuKeeper` builds the menu once and again only when SwiftUI has replaced it or changed its items (checked on activation), and `rebuild()` makes a new one only when the first nine folders change (decision 244). `MainMenuCommands` makes the File, Note, Go, View and Appearance commands from the stores; the note commands come from `MenuNoteCommand`, the one list that the card menu (`NoteRowMenu`) also uses. A `Command` can carry a live title and an enabled check (read in `validateMenuItem`), a group start, and children: a submenu built when it opens, with its `MenuTarget.Action` as the delegate |
| `WindowLayout` (Presentation/Shared, `@Observable`) | `size` (default 1040 × 680, minimum 820 × 520), `sidebarWidth` (180 to 300, default 220), `listWidth` (260 to 420, default 320), `showsSidebar` (visible: `prefersSidebar` and the narrow rule), `showsList`, `isWindowOpen`, `openCount`; `windowWidthChanged(to:)`, `resize(_:to:)`, `finishResize(_:)`, `resetWidth(of:)`; persisted through `KeyValueStore` (`window.size`, `window.sidebarWidth`, `window.listWidth`, `window.sidebar`, `window.list`, `window.open`) |
| `BlockToolbar` (SlateUI) | the 44 pt line of each column; `WindowDragGesture` behind its controls moves the window. `zoomsWindowOnDoubleClick()` (Shell) adds the double click. `WindowDragArea` and `HeaderDragArea` are gone |
| `ColumnResizer` (Shell) | the edge after the sidebar and after the list: a thin line on hover, `pointerStyle(.columnResize)`, a write to the settings only when the drag ends; a double-click resets the width |
| `WindowFrame` (Shell, modifier) | `frame(minWidth:idealWidth:maxWidth:…)` from `WindowLayout.minimumSize` and `layout.size` |

## Appearance

Slate follows the system appearance unless Settings → Look → Appearance says Light or Dark: `AppWindows.applyAppearance()` then sets `appearance` on the main window, the capture panel and the Settings window (`nil` for System). No `.colorScheme(...)` on `RootView`, never `NSApp.appearance`. Colours come from `TokenColor`: the three planes are fixed greys per appearance (`TokenColor.dynamic(light:dark:)`); text, separator and accent are system colours. Every view has a light and a dark `#Preview`.

## Hints

`HintCenter` (`@Observable`, in the environment as `\.hintCenter`; files under `SlateUI/Hint/`) holds one `Hint(id, text, frame)`. `.hint(_:)` reports its global frame, starts a task on hover (0.55 s, or 0.06 s when a hint was shown in the last 0.8 s) and shows the hint. A local event monitor for mouse down, key down and scroll hides it. `HintOverlay` sits in an `.overlay` of `RootView`. Never `.help`: the system tooltip is slow, and `Scripts/check-layers.sh` fails on it in Presentation.

## Hot keys, capture panel, login item

- Hot keys: `KeyboardShortcuts` names in `SlatePresentation/Shared/KeyboardShortcuts+Slate.swift` (`PLAYBOOK.md` section 3). `AppWindows.registerHotkeys()` binds `.togglePanel` (the name stays; it calls `toggleWindow()`), `.capture` and `.newNote`.
- Capture panel: a non-activating `NSPanel` copied from Verba's `FloatingPanel` (`PLAYBOOK.md` section 2). Never `NSApp.activate` for it.
- Capture motion (ADR 0031, `P12`): `showCapture` puts the panel 4 pt (`TokenSpacing.xs`) under its place at alpha 0 and animates the origin and the alpha in `TokenMotion.reveal` (with Reduce Motion: a fade only, 120 ms). `closeCapture` fades in `TokenMotion.reducedFade` (120 ms) and calls `orderOut` in the completion only when `captureGeneration` did not change, so a quick reopen is not hidden by an old fade. `isCaptureShown`, not `isVisible`, says whether the panel is open, because a fading panel is still visible. After a plain save the panel stays for `CaptureStore.savedSignDuration` (400 ms) with "Saved to <folder>", then fades; ⌘Enter closes at once and opens the note; a failed save keeps the panel open. No timer runs while the panel is closed.
- Login item: `SMAppService.mainApp.register()`; `requiresApproval` means System Settings → Login Items.

## Traps

- `docs/UX.md` forbids alerts and sheets: `BlockConfirm` in the row, or a `BlockBanner`.
- A synthetic click from `osascript` does not make Slate the active app, so scripted keystrokes go to the frontmost app. The picture scripts use `Scripts/ui-drive.swift` (`PLAYBOOK.md` section 15); a real click or drag on a row needs a `CGEvent` with Slate in front.
- Two menu bar icons mean two instances. Quit the Debug build with `Scripts/quit.sh`; never quit or kill the installed Slate for a test.
