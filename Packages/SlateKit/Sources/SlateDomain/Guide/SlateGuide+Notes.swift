import Foundation

extension SlateGuide {
    static let notes = Topic(
        id: "notes",
        title: "Notes",
        summary: "Make a note, title and file name, pin, sort, move, duplicate, links between notes, what a rename does.",
        text: """
        ## Make a note

        - File → New Note (`⌘N`), or New Note in the list toolbar, makes a note in the folder that is listed.
        - A quick note (`⌃⌥Space`) makes a note from any app (topic `quick-note`).
        - A Markdown file dropped from Finder on the list is copied into the folder and becomes a note.

        ## Title and file name

        - The title is the large field at the top of the page. The file name follows the title.
        - In the file name, `/` and `:` become `-`, and the backslash and `* ? " < > |` are left out. A taken name gets a number: `Plan 2`.
        - A note with no title is "Untitled". Its first line of text becomes its title until you type a title.
        - The title changes the file name when you press Return, leave the field, or stop typing for 1.5 seconds.

        ## The list

        - The list shows the notes of one folder as cards: the title, the date, and up to two lines of the text.
        - The cards are in groups: Folders (the sub-folders), Pinned, then Today, Yesterday, This week and Earlier. Sorted by title, the notes are in one group, Notes. The files of the folder come last.
        - Sort (the arrows button in the list toolbar) has Date Edited, Date Created and Title. The choice is for every list, and Slate remembers it. Pinned notes stay first.
        - The date is the time for today, the weekday for the six days before, and the date for older notes.

        ## The menu of a note

        Point at a card and click "…", or right-click it: Pin, Move to, Duplicate, Show in Finder, Copy Path, Copy Link, Move to Trash. The Note menu has the same commands and also Versions, Find in Note, Export as PDF and Export as HTML.

        - Pin (`⇧⌘P`) puts the note in the Pinned group. Unpin takes it out.
        - Move to lists the folders. You can also drag a card onto a folder. The toast has Undo.
        - Duplicate makes a copy of the note in the same folder.
        - Copy Link copies a `slate://open?id=…` link. `⌥`-click on the title copies the path of the file.
        - Move to Trash (`⌘⌫`) asks in the card: Cancel or Move. The note goes to the Trash of Slate for 30 days (topic `versions`).
        - Export as PDF and Export as HTML write the file to Downloads and show it in Finder.

        A card dragged out of Slate, into Finder, a terminal or an agent window, carries the note file.

        ## Links between notes

        - Type `[[` in a note: a list of notes shows. Pick one with ↑, ↓ and Return.
        - `[[Note#Heading]]` opens the note at that heading. `[[#Heading]]` goes to a heading of the same note.
        - `⌘K` opens the link window: the text of the link and a web address or a note name.
        - A note card dragged into the text of another note adds a link to it.
        - Links here (the link button in the top line, or "3 links here" under the title) lists the notes that link to the open note.

        ## Rename or move a note

        - A new title renames the file. Links like `[[Old name]]` and Markdown links like `[the plan](Old%20name.md)` in other notes change to the new name.
        - A move of a note or a folder, and a rename of a folder, keep the links between notes working. `[[Folder/Name]]` links get the new top-level folder, and relative Markdown links get the new path. In the moved note, its own relative links to other notes get the new path too.
        - Before Slate changes the links in a note, it keeps a version of the notes folder when Versions are on (topic `versions`).
        - `[[Name]]` links find a note by its name, so a move does not need to change them.

        ## The page of a note

        - Under the title is one line of small facts: for a task its status, ticket and branch, "3 links here", the edit date, and "2 extra header lines" when the file header has lines Slate does not show. That last part opens them.
        - A note opens where you left it: the same lines on screen and the caret where it was. Slate keeps this for the last 500 notes.
        - Full Width (`⇧⌘0`) lets the open note use the whole column. Slate remembers it per note.
        - Back and Forward (`⌃⌘←`, `⌃⌘→`) walk the notes you opened, like a browser.
        - The path of the note is in the top line: its folders. A click on a folder shows it. Show in Folder (`⌥⌘R`) does the same.
        - When you scroll a long note, the title slides away and its name shows small in the top line. When you type for two seconds, the buttons fade. A move of the pointer brings them back.

        ## Saving

        Slate saves as you type. "Saving…" shows only when a save takes more than a second. A save that fails shows an orange banner with Try Again.
        """
    )
}
