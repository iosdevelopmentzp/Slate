import Foundation

extension SlateGuide {
    static let editor = Topic(
        id: "editor",
        title: "The editor",
        summary: "Styles, lists, checklists, tables, images, code, callouts, highlights, diagrams, file cards, Find in Note, several carets, folding.",
        text: """
        The text of a note is formatted text. You never see Markdown marks. The file stays plain Markdown (topic `format`).

        ## The format bar

        The bar over the text has, in groups:

        - the style menu: Title, Heading, Subheading, Body, Code Block;
        - Bold, Italic, Strikethrough and the colour menu;
        - Checklist, Bulleted List, Numbered List, Quote, Code Block;
        - Link, Image, Attach File, Table;
        - Divider, Screenshot, Format JSON.

        When the page is narrow, the last groups move into one "…" menu. The Format menu has the same commands, and the keys are in topic `keys`.

        ## Typing shortcuts

        At the start of a line, type `- ` for a bulleted list, `1. ` for a numbered list, `[] ` for a checklist, `# ` for a heading and `> ` for a quote.

        ## Lists and checklists

        - Return makes the next item. Return on an empty item ends the list.
        - Tab and `⇧Tab` indent and outdent an item, up to three levels. Format → List → Indent (`⌘]`) and Outdent (`⌘[`) do the same.
        - Backspace at the start of an item turns it into text.
        - A click on a round checkbox ticks it.
        - A numbered list keeps its first number: a list that starts at 5 goes on with 6, 7.
        - A quote and a callout can hold lists.

        ## Empty lines

        Return on an empty line adds space between parts of a note. Slate keeps it in the file.

        ## Links and addresses

        - `⌘K` makes a link from the selection. A plain `https://` address in the text is a link too. A typed address becomes a link after a space or Return.
        - Paste an address on selected text: the text becomes a link. Paste it with nothing selected: Slate names the link from the address, for example `ABC-123` for a ticket.
        - Rest the pointer on a link, or put the caret in it: a card shows the site and the page, with Edit, Copy and Remove. A click on the card opens the link. `⌘`-click also opens a link.
        - In a note of a project, a code path like `Sources/Login/LoginView.swift:42` opens in Xcode, and `!123` and commit hashes open on the git server. Ticket keys like `ABC-123` open with the Ticket address of Settings. They stay plain text in the file.

        ## Colours

        The colour button, Format → Highlight and Format → Text Colour:

        - Highlight in yellow, green, blue, pink or purple, or Remove Highlight. `⇧⌘E` highlights in yellow, and again removes it.
        - Text Colour in red, orange, green, blue or grey, or Default Colour.

        ## Callouts

        Format → Callout makes a tinted block with an icon and a title: Note, Tip, Important, Warning or Question. Callouts are written as in GitHub and Obsidian, `> [!NOTE]`. A `> [!QUESTION]` callout is a question for agents (topic `agents`).

        ## Code

        - Code Block (`⇧⌘M`) turns lines into a code block, and back.
        - The language shows in the top-right corner of a block. A click on it picks a language. Swift, Objective-C, JSON, YAML, Shell, Diff and Log get colours.
        - On hover, a Copy button copies the code.
        - Format JSON (`⌥⇧⌘J`) turns the selection, or the code block at the caret, into an indented JSON block.
        - Pasted lines from the Xcode console or from `log stream` lose their date and process prefix and become a Log block.
        - A code block with the language `mermaid` shows a diagram: flowcharts, sequence, state, class and other diagrams. The code shows only while the caret is in the block. Double-click a diagram for Quick Look; right-click it for Open, Copy Image and Save to Downloads.

        ## Images

        - Paste or drag an image into the text, or use Image (`⇧⌘I`). Screenshot (`⇧⌘S`) takes a screenshot into the note. Simulator Screenshot (`⌥⇧⌘S`) takes a screenshot of the running iOS Simulator.
        - Images are rounded blocks, at most 360 points high. Drag the grip at the bottom right corner to change the width, or right-click and choose Size: Small, Medium, Large or Original Size.
        - Double-click opens Quick Look. The round button at the top right corner saves a copy to Downloads.
        - Right-click for Quick Look, Open, Mark Up in Preview, Show in Finder, Copy Image, Save to Downloads, Size and Remove.
        - Image files go to the folder `_attachments/` of the notes folder (topic `files`).

        ## File cards

        Attach File (`⇧⌘A`), or a file dropped into the text, adds a card with the icon, the name, the kind and the size of the file. Double-click opens the file. A file that is missing shows "File not found" in orange.

        ## Tables

        - Table (`⌥⌘T`) inserts a table with a header row and one row. With lines selected, it turns them into a table: tabs or `|` split the columns.
        - Click a cell to type. Return goes to the cell below, `⇧Return` makes a new line in the cell, Tab and `⇧Tab` go to the next and the previous cell. Tab on the last cell adds a row.
        - The "+" strips at the right and at the bottom add a column and a row. A round "+" on the line between two rows or columns adds one there.
        - Drag the grip of a row or a column to move it, or press `⌥⌘` with an arrow.
        - Select several cells with Shift-click, a drag, or `⌘A` twice. Copy, cut, paste, clear, and make them bold or italic in one step.
        - Right-click a cell for rows, columns, alignment, Copy Table as Markdown, Copy Table as Text, Convert to Text and Delete Table.
        - A cell can hold images. A wide table scrolls sideways.

        ## Find in Note

        Find in Note (`⌥⌘F`, or `⌃F` whenever a note is open) opens the find bar over the text. `⌘G` and `⇧⌘G` go to the next and the previous match. Replace changes the matches, also in table cells.

        ## Headings and sections

        - Go to Heading… (`⇧⌘O`, or the Headings button) lists the headings of the note.
        - Point at a heading and click the arrow on its left to collapse the text under it. `⌥⌘←` and `⌥⌘→` collapse and expand the section of the caret; add `⇧` for every section. Collapsing changes only the view, never the file.

        ## Several carets

        `⌃⇧↑` and `⌃⇧↓` add a caret on the line above or below. Typing, Backspace, Delete, Tab and the arrows then act at every caret. Esc, a click or Return leaves one caret.

        ## Copy and paste

        - Copy writes Markdown and plain text. Paste keeps the formatting from Slate and from web pages.
        - Edit → Copy for Jira and Copy for Slack copy the selection, or the whole note, in the format of those apps.
        - Edit → Paste as Table turns rows from a spreadsheet into a table.
        """
    )
}
