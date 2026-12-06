import Foundation

extension SlateGuide {
    static let files = Topic(
        id: "files",
        title: "Files, images and attachments",
        summary: "Files in a folder, Quick Look, images and attachments.",
        text: """
        ## Files in a folder

        - A folder can hold any file, not only notes: logs, screenshots, PDF files, JSON. Only `.md` files are notes.
        - The list shows the other files of a folder in the group Files, after the notes: a thumbnail or an icon, the name, the size and the date.
        - A click shows the file in the page, like a note. A text file (`.txt`, `.swift`, `.json`, `.log` and others) opens as plain text that you can change. Slate saves it as you type. Every other file shows as a Quick Look preview, with a "Preview only" chip.
        - The top line of a file has Quick Look, Open, Show in Finder and Versions.
        - Double-click a file for Quick Look.
        - The "…" menu of a file, or a right-click, has Quick Look, Open, Show in Finder, Save to Downloads, Copy Path, Versions…, Rename and Move to Trash.
        - Move to Trash sends the file to the macOS Trash, not to the Trash of Slate. The toast has Undo.
        - Search finds files too: text files and PDF files by their text, every other file by its name.

        ## Add files

        - Drop files from Finder on the list: Slate copies them into the listed folder. A taken name gets a number before the extension, like `crash 2.log`.
        - A Markdown file dropped this way becomes a note.
        - Slate never changes the bytes of a file it did not make, except a text file that you edit in Slate.

        ## Images and files in notes

        - An image or a file that you put into a note is copied into the folder `_attachments/` at the top of the notes folder. It is one flat folder for every note.
        - Its name is the date and time and the source: `20261206-101502-screenshot.png`.
        - The note links to it with a path relative to the note, like `../_attachments/20261206-101502-screenshot.png`.
        - When a note moves to a folder at another depth, Slate changes these links so that they keep working.
        - Remove in the menu of an image takes it out of the note. The file stays in `_attachments/`.
        - A file can be at most 50 MB for a paste. A larger file is linked where it is.

        ## Versions of files

        Slate keeps versions of the files of a folder, like versions of notes, for files up to 50 MB. Versions… in the menu of a file shows them, with Quick Look and Restore.
        """
    )
}
