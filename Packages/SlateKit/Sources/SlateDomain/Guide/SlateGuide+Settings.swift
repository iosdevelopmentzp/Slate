import Foundation

extension SlateGuide {
    static let settings = Topic(
        id: "settings",
        title: "Settings",
        summary: "Each part of Settings.",
        text: """
        Slate → Settings… (`⌘,`), or the gear at the bottom of the sidebar, opens one window with two tabs: General and Shortcuts.

        ## General

        - **Notes folder**: the path of the notes folder, and Choose… to pick another one.
        - **Start**: Open Slate at login. Quick notes go to: the folder for quick notes, Drafts at first.
        - **Look**: Appearance (Match the system, Light or Dark; also in View → Appearance and in the menu of the menu bar icon) and Text size.
        - **Links**: Ticket address. A ticket key like `ABC-123` in a note becomes a link to this address with the key at the end.
        - **Backup and versions**: Back up to, a git address, with Back Up Now. Older versions, with Clear History… (topic `versions`).
        - **Trash**: Keep notes in the Trash for a number of days, 30 at first.
        - **AI access**: the folders where agents may change notes, Allow agents to create notes, Allow agents to move notes to the Trash, and Add to Claude Code with the line to copy (topic `agents`).
        - **Updates**: the version, whether it is up to date, Check Now, and Update Now when an update is ready (topic `updates`).
        - **Check-up**: one line per check, with a green check or an orange triangle. Rebuild search reads every note again; your notes do not change. Check Again runs the checks again. Activity lists what Slate did, also the changes by agents and failed saves.

        ## Shortcuts

        "Shortcuts in every app": Open Slate (`⌥⌘N`), Quick note (`⌃⌥Space`) and New note (no key at first). Click a field and press the new keys.

        ## Settings outside the window

        - The settings of the app (the window, the columns, the keys, the sort) are kept on this Mac.
        - The settings that belong to the notes folder are in its `.slate/` folder: the folders, their colours and icons, the projects, AI access and the prompts (topic `format`).
        """
    )
}
