import Foundation

extension SlateGuide {
    static let start = Topic(
        id: "start",
        title: "Start here",
        summary: "What Slate is, the window and its three columns, folders and notes, where the notes are on disk.",
        text: """
        Slate is a notes app for the Mac. Every note is a Markdown file in a folder on your Mac, the notes folder. You own the files: other apps, scripts and AI agents can read them too.

        ## The window

        Slate has one window, a Dock icon and a menu bar icon.

        - The window has three columns: the folders on the left, the list of notes in the middle, and the open note on the right (the page).
        - One line of controls runs along the top. It holds the window buttons, the folders button (`⌘0`) and the list button (`⌥⌘0`), then the buttons of each column.
        - The close button and `⌘W` hide the window. They do not quit Slate. The Dock icon, a click on the menu bar icon or `⌥⌘N` shows the window again, on the desktop you are on, with the same folder and note.
        - When the window is narrower than 900 points, the folders hide by themselves. They come back when there is room.
        - Slate remembers the size of the window and whether it was open when Slate quit.

        ## Folders and notes

        - A folder holds notes, files and sub-folders. A folder can be a project: a folder for the notes of one code repository (topic `projects`).
        - A note is a page of formatted text. You never see Markdown marks: the format bar and the keys make the styles, and Slate writes Markdown into the file.
        - Slate saves as you type. There is no Save command.
        - All notes, at the top of the folders, lists every note.
        - Trash, at the bottom of the folders, holds the notes you deleted, for 30 days.

        ## The notes folder

        - At the first launch Slate asks where to keep your notes. The default is `~/Documents/Slate`. Settings → General → Notes folder changes it.
        - A new notes folder gets one folder, Drafts, with a welcome note in it. Quick notes go to Drafts.
        - The search index, the versions and other data of the app are outside the notes folder, in `~/Library/Application Support/Slate/`. The notes folder holds only your notes, your files and the settings folder `.slate/`.

        ## Words

        Slate uses plain words: "Notes folder" for the folder of all notes, "Folder", "Note", "Quick note", "Version" for an earlier state of a note, and "Trash".

        ## More

        Read the other topics for each part of the app. `slate docs` lists them.
        """
    )
}
