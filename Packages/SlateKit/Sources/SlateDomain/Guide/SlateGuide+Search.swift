import Foundation

extension SlateGuide {
    static let search = Topic(
        id: "search",
        title: "Search",
        summary: "The search field, what is found, files in the results.",
        text: """
        ## The search field

        - The field is under the list toolbar. `⌘F` goes to it when the focus is not in the note text. `⇧⌘F` goes to it from anywhere.
        - It searches the listed folder and its sub-folders. Two chips under the field switch between that folder and All notes. The sidebar does not move.
        - While you search, the list toolbar says "Results" with the count, and Done ends the search.

        ## What is found

        - Slate searches the titles and the text of every note. It finds any part of a word: `792` finds `BACK-7929`.
        - All words must be in a note. Put words in quotes to find them together.
        - Results are grouped by folder, in the order of the best match. The matched words have a yellow tint.
        - After the notes come the files that are not notes: text files and PDF files are found by their text, every other file by its name.
        - At most 100 notes show. "First 100 notes shown" is then the last line.
        - A note opened from search shows the search words in yellow, until you type, press Esc or open another note.

        ## Keys

        - ↑ and ↓ in the field walk the results. Return opens the marked one.
        - The first Esc leaves the field and keeps the results. The second Esc clears the search.
        - In the Trash, the field filters the notes by title.

        ## Behind the search

        Slate keeps a search index outside the notes folder. It reads changes of the notes folder at once, also changes made by other apps. Settings → General → Check-up → Rebuild search reads every note again. Your notes do not change.
        """
    )
}
