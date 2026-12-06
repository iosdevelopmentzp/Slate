import Foundation

extension SlateGuide {
    static let folders = Topic(
        id: "folders",
        title: "Folders",
        summary: "Folders and sub-folders, Drafts, make, rename, move, delete and order folders, what a delete does with the notes.",
        text: """
        ## Folders in the sidebar

        - The sidebar shows All notes, then the group Folders, then the group Projects. Each group header has a "+" at its end.
        - A top-level folder shows its icon in its colour (topic `look`). Its number is the count of the notes directly in it, the same notes the list shows.
        - Sub-folders sit under their folder as a tree, at any depth. The arrow before a folder shows or hides its sub-folders. Slate remembers which folders are open.
        - A small blue dot before the count marks the folder of the open note, when another folder is listed. When that folder is inside a closed folder, the closed folder has the dot.
        - `⌘1` to `⌘9` show the first nine top-level folders. Go → Previous Folder (`⇧⌘[`) and Next Folder (`⇧⌘]`) walk them.

        ## Drafts, the folder for quick notes

        Quick notes go to one folder, Drafts by default. Settings → General → Start → Quick notes go to picks another top-level folder. This folder is the default folder: it cannot be deleted, and it cannot move into another folder.

        ## Make a folder

        - The "+" in the Folders header, or File → New Folder (`⇧⌘N`), opens a name field under the header. Type the name and press Return.
        - Right-click a folder and choose New Folder Inside to make a sub-folder.

        ## Rename a folder

        Double-click the folder, or right-click it and choose Rename. A rename changes the name of the folder on disk.

        ## Move a folder

        - Drag a folder onto another folder to move it inside, with its notes, files and sub-folders.
        - Drop it on the Folders header, or on the toolbar of the sidebar, to make it a top-level folder.
        - The toast has Undo.
        - A top-level folder that moves inside another folder loses its colour and its icon.
        - The quick note folder and projects stay at the top level.

        ## Order

        Right-click a top-level folder and choose Move Up or Move Down. A folder moves inside its own group: folders among folders, projects among projects. Sub-folders are listed by name.

        ## Delete a folder

        - Right-click the folder and choose Delete Folder…. The row itself asks: Cancel or Delete. Esc or five seconds cancel.
        - The notes of a deleted sub-folder move to its parent folder. The notes of a deleted top-level folder move to the quick note folder.
        - Other files left in the folder go to the macOS Trash.
        - The toast has Undo, which brings the folder and its notes back.

        ## The menu of a folder

        Right-click a folder for: New Folder Inside, Rename, Colour, Icon, Move Up, Move Down, Show in Finder, Copy Path, Copy Link, Delete Folder…. Copy Link copies a `slate://folder?path=…` link. A top-level folder also has Make a Project; a project has Link Repository… and Make a Folder (topic `projects`).

        ## From a terminal

        `slate folder` does all of this from a terminal or for an agent: `list`, `new`, `rename`, `move`, `delete`, `color`, `icon` and `order` (topic `cli`). A running Slate shows the change within about a second.

        A larger reorganisation, like ten folders and their notes, is one plan: a JSON file with the steps. `slate plan check` shows what each step would do and changes nothing, `slate plan apply` runs it, and `slate plan undo` puts it all back (topic `cli`).

        ## The list of a folder

        A click on a folder shows it in the list. The list shows its sub-folders first, then its own notes, then its files. A click on a sub-folder opens it. A note card dropped on a folder, in the sidebar or in the list, moves the note there.
        """
    )
}
