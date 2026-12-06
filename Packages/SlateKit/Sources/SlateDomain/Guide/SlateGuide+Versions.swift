import Foundation

extension SlateGuide {
    static let versions = Topic(
        id: "versions",
        title: "Versions, backup and the Trash",
        summary: "Versions of a note, changes in a folder, restore, backup, the Trash and its 30 days, conflicts.",
        text: """
        ## Versions

        - Slate keeps versions of your notes and files with git, in `~/Library/Application Support/Slate/`, not in the notes folder. Versions need git on this Mac.
        - A version is saved about every 10 minutes when something changed, and before and after every change by an agent.
        - The clock button in the top line of a note (or Note → Versions) shows the versions on the left. For the one you pick, the right side shows what changed since then (added lines green, removed lines red) or its whole text. Restore brings it back.
        - "Name this version" with Save Version keeps a version with a name, like "before the rewrite". A named version shows in bold.
        - A version made by an agent has a purple Agent chip.
        - Versions of files: Versions… in the menu of a file (topic `files`).

        ## Changes of a folder

        The clock button in the list toolbar (Changes) shows the last 100 versions of the folder: what happened, and the notes and files added, changed or removed. A click on a note opens it. Clear History of the folder at the bottom keeps only the notes as they are now.

        ## Backup

        Settings → General → Backup and versions → Back up to takes a git address. Slate then sends the versions there. Back Up Now sends them at once. Clear History… removes every older version of every note and file; Slate asks first, in a red banner.

        ## The Trash

        - Move to Trash moves a note to the Trash of Slate, the folder `.trash/` in the notes folder.
        - The Trash row at the bottom of the sidebar lists the trashed notes with the folder they came from.
        - On hover, Restore puts a note back where it was, and Delete Now removes it at once (it asks first).
        - After 30 days a note leaves the Trash of Slate for the macOS Trash. Settings → General → Trash changes the number of days.
        - Files that are not notes go straight to the macOS Trash.

        ## When a note changes in two places

        - When the file of the open note changes on disk while you have unsaved text, an orange banner says so: Keep Mine, Take Theirs or Open Both.
        - After a crash, Slate offers the text it found: Restore or Discard.
        - When an agent changed a note since you read it, its card has a purple mark, and the note shows a banner with Show Changes and Got It.

        ## Undo

        Most actions show a toast with Undo for five seconds: a move, a delete of a folder, a trashed note, a trashed file. In the text, `⌘Z` undoes your typing.
        """
    )
}
