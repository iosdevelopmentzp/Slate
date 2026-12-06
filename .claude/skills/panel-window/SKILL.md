---
name: panel-window
description: "How Slate's menu bar item, panel and window work: NSStatusItem plus an own NSPanel instead of MenuBarExtra, open and close rules, saved position and size, drag and resize, screen clamping, system appearance, the Surface environment value, hints overlay, global hot keys and login item. Load before changing anything in SlatePresentation/Shell (AppWindows, RootView, SidebarView, ColumnResizer, MainMenuBuilder, drag and resize), WindowLayout, hints or the status item."
---

# Panel and window

> ADR 0016: the panel is gone. Slate has one `MainWindow` (`NSWindow` with `.moveToActiveSpace`), a Dock icon (`LSUIElement = NO`), a close button that hides the window (`windowShouldClose` returns `false`), and `applicationShouldHandleReopen` in `AppContainer`. `Surface`, `MenuBarPanel`, `ResizeGrip` and `openAsWindow` no longer exist. The sections below about the panel are history; the parts about hot keys, appearance, hints and the Quick note panel still apply.

Matches the code of phase 2 (S2 to S4), with the frame of the window from phase `P2` of ADR 0031 (below). Hot keys, the capture panel and the login item follow `docs/PLAYBOOK.md` sections 1 to 3.

## The frame of the window (ADR 0031, phase `P2`)

- One 44 pt line of controls is the title bar. `MainWindow` has an empty `NSToolbar` (`.unifiedCompact`, `titlebarSeparatorStyle = .none`, transparent title bar), so the window buttons sit at x 12, centred 20 pt from the top. `RootView` ignores the safe area. Do not move the window buttons by hand: AppKit lays them out again on every resize and after the hosting view's first layout (`PLAYBOOK.md` section 14).
- `RootView` reads only `WindowLayout`; the small `Shell*` views read one store each (`docs/ARCHITECTURE.md` 7.4). Add a key button to `ShellShortcuts`, an `onChange` to `ShellObservers`.
- Window controls: `PanelToggles` holds the folders button (`sidebar.left`) and the list button (`rectangle.split.3x1`) at two fixed places after the window buttons. The first visible column starts its toolbar after `TokenLayout.windowControls`; it reads the room from `@Environment(\.shellToolbarInset)` and puts a `Spacer` of that width first in the leading part of its `BlockToolbar`, so the drag area stays behind it.
- Columns move by offset and opacity (`ShellColumns`, `ShellColumnGeometry`) with `TokenMotion.layout`. The page keeps its width during the motion and takes the new width once at the end. Never animate a column width: the note text would wrap on every frame (`WIN-5`).
- The page toolbar is `ShellPageToolbar { trailing }`: Back, Forward and the path on the left, the slot on the right. `EditorView` puts the saved state in the slot; `P8` adds the note buttons.
- `WindowLayout.showsSidebar` is the visible state: the user's saved choice (`prefersSidebar`) and the narrow rule (`isNarrow`, under 900 pt, never saved). Setting `showsSidebar` records the user's choice; in a narrow window the user may show the sidebar again until the window is wide.
- Column widths: `resize(_:to:)` per drag step, `finishResize(_:)` writes the settings once, `resetWidth(of:)` on double click. The cursor comes from `pointerStyle(.columnResize)`, never `NSCursor.push` and `pop`.
- The toast is `ShellToast` over the page column: `Toaster.show(_:action:role:)` with the roles `.success`, `.info` (default) and `.error`; Undo shows a line that runs out in five seconds.

## Why not `MenuBarExtra`

`MenuBarExtra(.window)` puts its panel back under the icon on every open and every resize, and the panel cannot be moved. Slate draws its own menu bar item and panel. The SwiftUI `App` body (`Slate/SlateApp.swift`) is `Settings { EmptyView() }`. `AppContainer` (SlateComposition, the app delegate through `@NSApplicationDelegateAdaptor`) builds the `PresentationAssembly` and `AppWindows(assembly:)` and calls `start()`. `AppWindows` owns the status item, the panel and the window and hosts `RootView().inject(assembly)`.

## Pieces

| Type | Role |
|---|---|
| `AppWindows` (Presentation/Shell) | status item button (a click toggles the panel), panel, window, click monitor, resign observer, layout observation; `package` members: `init(assembly:)`, `start()`, `showWindowOrPanel()` |
| `MainMenuBuilder`, `MenuTarget`, `MainMenuKeeper` (Shell) | the builder makes the main menu from `Command`s; each item sends `runCommand(_:)` to the `MenuTarget` that `AppWindows` keeps (the item holds it weakly). Never name the action `perform(_:)`: it becomes `performSelector:` (PLAYBOOK section 1). `MainMenuKeeper` builds the menu once and again only when SwiftUI has replaced it or changed its items (checked on activation), and `rebuild()` makes a new one only when the first nine folders change (decision 244). `MainMenuCommands` makes the File, Note, Go, View and Appearance commands from the stores; the note commands come from `MenuNoteCommand`, the one list that the card menu (`NoteRowMenu`) also uses. A `Command` can carry a live title and an enabled check (read in `validateMenuItem`), a group start, and children: a submenu built when it opens, with its `MenuTarget.Action` as the delegate |
| `MenuBarPanel: NSPanel` | borderless, `canBecomeKey` true, `isFloatingPanel`, `level = .statusBar`, `hidesOnDeactivate = false`, `isReleasedWhenClosed = false`, `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`, `animationBehavior = .none`, `isMovable = false`, clear background; `RootView` clips itself with a 12 pt rounded rectangle (`Theme.panelRadius`) |
| `Surface` (Presentation/Shared) | `.panel` or `.window`, in the environment as `\.surface`. Both show the same three columns: sidebar (`⌘0` hides it, remembered), list, note. The panel adds the "Open as window" button and the resize grip; the window has a transparent title bar and the main menu |
| `WindowLayout` (Presentation/Shared, `@Observable`) | `size` (default 1040 × 680, minimum 820 × 520), `sidebarWidth` (180 to 300, default 220), `listWidth` (260 to 420, default 320), `showsSidebar` (visible: `prefersSidebar` and the narrow rule), `showsList`, `isWindowOpen`, `openCount`; `windowWidthChanged(to:)`, `resize(_:to:)`, `finishResize(_:)`, `resetWidth(of:)`; persisted through `KeyValueStore` (`window.size`, `window.sidebarWidth`, `window.listWidth`, `window.sidebar`, `window.list`, `window.open`) |
| `BlockToolbar` (SlateUI) | the 44 pt line of each column; `WindowDragGesture` behind its controls moves the window. `zoomsWindowOnDoubleClick()` (Shell) adds the double click. `WindowDragArea` and `HeaderDragArea` are gone |
| `ColumnResizer` (Shell) | the edge after the sidebar and after the list: a thin line on hover, `pointerStyle(.columnResize)`, a write to the settings only when the drag ends; a double-click resets the width |
| `WindowFrame` (Shell, modifier) | panel: fixed `frame(width:height:)` from `layout.size`; window: `frame(minWidth:idealWidth:maxWidth:…)` |
| `HostWindowReader` (SlateUI) | gives a view its `NSWindow` |

## Open and close

- First open creates the `NSHostingController` and keeps it. Later opens only set the frame and call `makeKeyAndOrderFront`, then `layout.openCount += 1`. `RootView` runs `.task(id: layout.openCount)` to refresh `NoteListStore`.
- `NSApp.activate()` before `makeKeyAndOrderFront`, `statusItem.button?.highlight(true)` while open.
- Close on a global mouse-down monitor (`NSEvent.addGlobalMonitorForEvents`) and `NSApplication.didResignActiveNotification`. Remove the monitor on close. Opening the window closes the panel.
- Save before a surface goes away: `closePanel()`, `windowWillClose` and `windowDidResignKey` (AppWindows is the window delegate) call `assembly.flush()`. Quit is handled in `AppContainer` (`willTerminate` runs `pendingSave()` and waits up to 3 s).
- First launch: `AppContainer` shows `FirstLaunchWindow` (a normal titled window with `FirstLaunchView`) before any `AppWindows` exists, because the ports need the vault folder. Start is the shared accent `BlockButton` with `.keyboardShortcut(.defaultAction)`.
- Settings (`openSettings`, `makeSettingsWindow`): an `NSWindow` whose content is an `NSTabViewController` with `tabStyle = .toolbar` and `toolbarStyle = .preference`, one tab per `SettingsPage` (General, Shortcuts), each an `NSHostingController` with `sizingOptions = []`, so a tab switch never resizes the window. `canPropagateSelectedChildViewControllerTitle = false` keeps the title "Slate Settings" (the picture scenes find the window by it). Frame name `SlateSettingsTabs`.
- A synthetic click from `osascript` opens the panel but does not make Slate the active app, so scripted keystrokes go to the frontmost app. UI checks with the keyboard need a person.
- Callbacks from AppKit hop to the main actor with `Task { @MainActor [weak self] in guard let self else { return } … }`. Never `MainActor.assumeIsolated`, never `DispatchQueue.main` (`docs/ARCHITECTURE.md` sections 3 and 11).

## Position and size

- The anchor is the status item button frame in screen coordinates: `x = midX - width / 2`, `y = minY - 4`. A saved `panelTopLeft` wins over the anchor.
- `panelFrame` picks the screen that holds the top-left point (else the anchor screen, else main), takes `visibleFrame` inset by 12, clamps the size to that area and writes the clamped size back, clamps the point, and returns the frame. On a small screen the panel is smaller than 980 × 680.
- `fit(window)` re-applies the frame when the layout changes (observed with `withObservationTracking`, re-armed after each change). When `panelTopLeft` becomes nil, the frame goes back to the icon.

## Window

`MainWindow` (`NSWindow`) with `[.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]`, an empty `.unifiedCompact` toolbar, normal level, `isReleasedWhenClosed = false`, `contentMinSize = WindowLayout.minimumSize`, `setFrameAutosaveName(WindowLayout.windowAutosaveName)` (`"SlateMainWindow"`). `NSHostingController.sizingOptions = [.minSize]`.

## Appearance

Slate follows the system appearance. Do nothing: no `WindowAppearance`, no `.colorScheme(...)` on `RootView`, never `NSApp.appearance`. Colours come from `Theme`, which maps to system colours. Every view has a light and a dark `#Preview`.

## Hints

`HintCenter` (`@Observable`, in the environment as `\.hintCenter`; files under `SlateUI/Hint/`) holds one `Hint(id, text, frame)`. `.hint(_:)` reports its global frame, starts a task on hover (0.55 s, or 0.06 s when a hint was shown in the last 0.8 s) and shows the hint. A local event monitor for mouse down, key down and scroll hides it. `HintOverlay` sits in an `.overlay` of `RootView`. Never `.help`: the system tooltip is slow in the panel.

## Later: hot keys, capture panel, login item

- Hot keys: `KeyboardShortcuts` names in `SlateComposition/Hotkeys.swift` (`PLAYBOOK.md` section 3). The handler calls `AppWindows.showWindowOrPanel()`.
- Capture panel: a non-activating `NSPanel` copied from Verba's `FloatingPanel` (`PLAYBOOK.md` section 2). Never `NSApp.activate` for it.
- Capture motion (ADR 0031, `P12`): `showCapture` puts the panel 4 pt (`TokenSpacing.xs`) under its place at alpha 0 and animates the origin and the alpha in `TokenMotion.reveal` (with Reduce Motion: a fade only, 120 ms). `closeCapture` fades in `TokenMotion.reducedFade` (120 ms) and calls `orderOut` in the completion only when `captureGeneration` did not change, so a quick reopen is not hidden by an old fade. `isCaptureShown`, not `isVisible`, says whether the panel is open, because a fading panel is still visible. After a plain save the panel stays for `CaptureStore.savedSignDuration` (400 ms) with "Saved to <folder>", then fades; ⌘Enter closes at once and opens the note; a failed save keeps the panel open. No timer runs while the panel is closed.
- Login item: `SMAppService.mainApp.register()`; `requiresApproval` means System Settings → Login Items.

## Traps

- Alerts and sheets inside the panel are unreliable, and `docs/UX.md` forbids them. Inline confirmation only.
- The borderless panel does not show its content to the Accessibility API, so `osascript` cannot read it. A script can check that the panel is on screen with `CGWindowListCopyWindowInfo` (owner `Slate`, layer 25).
- Two menu bar icons mean two instances: `pkill -x Slate`.
