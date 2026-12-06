import Foundation

extension SlateGuide {
    static let limits = Topic(
        id: "limits",
        title: "Particular behaviour",
        summary: "Rules that may surprise you, in one list.",
        text: """
        ## Folders

        - Only top-level folders have a colour and an icon. Sub-folders show an outline folder in the colour of their top-level folder.
        - A top-level folder that moves into another folder loses its colour and its icon.
        - The folder for quick notes (Drafts at first) cannot be deleted and cannot move into another folder.
        - A project cannot move into a folder.
        - Move Up and Move Down order only top-level folders, inside their own group. Sub-folders are listed by name.
        - `⌘1` to `⌘9` reach only the first nine top-level folders.
        - A deleted folder gives its notes to its parent folder, or to the quick note folder for a top-level folder. Its other files go to the macOS Trash.
        - The number next to a folder counts only the notes directly in it, not those of its sub-folders.

        ## Links

        - A move or a rename of a note or a folder no longer breaks `[[Folder/Name]]` links or relative Markdown links: Slate changes them in the notes that link to the moved note. The folder in `[[Folder/Name]]` is always the top-level folder.
        - A move that gives a note a number, because the new folder has a note of that name, does not change `[[Name]]` links. They may then open the other note.
        - Slate finds the notes that link to a moved note in its search index. A link in a note that the index does not know yet does not change.
        - Links inside code, links to web addresses and links to files that are not notes do not change. Links to images and files in `_attachments/` always follow a move.
        - A note that Slate cannot write, for example because it changed at that moment, keeps its old link. The move is not undone.

        ## Notes

        - The file name follows the title, but some characters change: `/` and `:` become `-`.
        - Two notes in one folder cannot have the same name, in any case. The second one gets a number.
        - A note of today, made by `slate today`, keeps the date as its name.
        - The Trash of Slate keeps notes for 30 days. Files that are not notes go to the macOS Trash at once.
        - Collapsed sections, the place of the caret and Full Width are kept outside the note file. A rename or a move keeps them.

        ## Agents and the command

        - AI access limits only `slate mcp`. The `slate` command can change every folder.
        - `slate folder color`, `icon` and `order` work only on top-level folders.
        - Agents may never change a folder whose name starts with `.` or `_`, like `.slate/`, `.trash/` and `_attachments/`.
        - Versions need git on this Mac. Without it, Slate keeps no versions.

        ## The window

        - The close button hides the window; Slate keeps running. Quit Slate (`⌘Q`) quits it.
        - Under 900 points of width the folders hide by themselves.
        - Esc never hides the window and never changes the folder. It only leaves or clears a search.
        """
    )
}
