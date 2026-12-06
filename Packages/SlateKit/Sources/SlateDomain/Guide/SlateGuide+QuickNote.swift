import Foundation

extension SlateGuide {
    static let quickNote = Topic(
        id: "quick-note",
        title: "Quick note, menu bar and outside Slate",
        summary: "The quick note field, the menu bar icon, the keys in every app, Add to Slate in Services, slate:// links.",
        text: """
        ## The quick note field

        - `⌃⌥Space` opens a small field over the app you work in. Slate does not take the focus of that app.
        - The menu at the bottom left picks the folder. The default is the folder of Settings → General → Start → Quick notes go to, Drafts at first.
        - Return saves. `⌘Return` saves and opens the note in the window. `⇧Return` makes a new line.
        - Esc closes the field and keeps the text. The next time it shows "Draft kept".
        - After a save the field shows a green check and "Saved to Drafts" (or the folder it went to).
        - Paste images and files with `⌘V`, or drag them on the field. They show as chips under the text; × removes one. On save they go to the end of the note.
        - A save that fails shows an orange banner, and the field stays open with your text.

        ## The menu bar icon

        - A click shows the Slate window on the desktop you are on, or hides it when it is in front. `⌥⌘N` does the same from any app.
        - Its menu has New Note, Quick Note, Show Slate, Appearance, Settings… and Quit Slate.

        ## Keys in every app

        Settings → Shortcuts has three keys that work in every app, also when Slate is hidden: Open Slate (`⌥⌘N`), Quick note (`⌃⌥Space`) and New note (no key at first).

        ## Add to Slate

        Select text in another app and choose Services → Add to Slate. The text becomes a note in the quick note folder.

        ## slate:// links

        Other apps and scripts can open Slate with a link:

        - `slate://open?id=<id>`, `slate://open?title=<title>` or `slate://open?ticket=ABC-123`: show a note.
        - `slate://folder?path=Work/Clients`: show a folder.
        - `slate://new?title=<title>&body=<text>&space=<folder>`: make a note.
        - `slate://append?id=<id>&text=<text>&section=<heading>`: add text to a note.
        - `slate://capture`: open the quick note field.
        - `slate://search?q=<words>`: search.

        Copy Link in the menu of a note or a folder gives such a link. The `slate` command does the same from a terminal (topic `cli`).
        """
    )
}
