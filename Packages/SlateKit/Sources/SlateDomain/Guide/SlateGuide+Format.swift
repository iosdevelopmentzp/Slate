import Foundation

extension SlateGuide {
    static let format = Topic(
        id: "format",
        title: "The notes folder on disk",
        summary: "The layout of the notes folder, the header of a note, the .slate folder, what other apps may do.",
        text: """
        ## Layout

        ```
        Slate/                     the notes folder
          Drafts/                  a folder; quick notes go here
          Work/Clients/Plan.md     a note in a sub-folder
          MyApp/                   a project
            ABC-123 Fix login/     a task folder
              ABC-123 Fix login.md its task note
          _attachments/            images and files of the notes, one flat folder
          CLAUDE.md, AGENTS.md     the guide for AI agents; not notes
          .slate/                  the settings of Slate that belong to this notes folder
          .trash/                  the Trash of Slate
        ```

        - Every folder at the top whose name does not start with `_` or `.` is a folder in Slate.
        - Only `.md` files are notes. Other files are files of their folder (topic `files`).
        - The search index, the versions and the place of each note are outside the notes folder, in `~/Library/Application Support/Slate/`.

        ## A note file

        A note is UTF-8 Markdown. It starts with a header between two `---` lines:

        ```
        ---
        id: 9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d
        title: Groceries
        created: 2026-10-16T09:12:33+03:00
        updated: 2026-10-16T10:01:02+03:00
        pinned: false
        ---
        The text of the note.
        ```

        The header keys Slate knows:

        | Key | Meaning |
        |---|---|
        | `id` | The id of the note. Slate adds it and never changes it |
        | `title` | The title. The file name follows it |
        | `type` | `note` for a note; `task` for a task note |
        | `created` | When the note was made |
        | `updated` | When the note last changed |
        | `tags` | A list of words. Slate keeps it, but does not show it |
        | `pinned` | `true` for a pinned note |
        | `ticket` | The ticket of a task, like `ABC-123` |
        | `branch` | The git branch of a task |
        | `mr` | The merge request of a task |
        | `status` | The status of a task: `todo`, `active`, `review`, `done` or `dropped` |
        | `language` | The language of the main code block, kept from older notes |
        | `aliases` | Other names that a `[[link]]` may use for this note |
        | `due` | A date, `2026-12-31` |

        - A file without a header is a note too. Slate adds a header the first time it saves that note.
        - Slate keeps header lines it does not know, after its own keys. A header it cannot read (nested YAML, `- item` lists) is written back as it was. "N extra header lines" under the title shows those lines.

        ## The text

        Slate writes plain Markdown that GitHub and Obsidian read:

        - `#`, `##`, `###` for Title, Heading and Subheading; `**bold**`, `*italic*`, `~~strikethrough~~`, `` `code` ``;
        - `- item`, `1. item` and `- [ ] item` lists, nested by two spaces; `> quote`; `---` divider;
        - fenced code blocks with a language; ` ```mermaid ` blocks for diagrams;
        - `[text](address)` links and `[[Note]]`, `[[Note|text]]`, `[[Folder/Note]]`, `[[Note#Heading]]` links between notes;
        - `![](../_attachments/file.png)` images on their own line, `![photo|300](…)` for a width of 300 points;
        - GitHub pipe tables, with `<br>` for a new line in a cell;
        - callouts like `> [!NOTE]`, as in GitHub and Obsidian;
        - `==text==` for a yellow highlight, and `<mark>` and `<span>` with a colour for the other highlights and text colours.

        Markdown that Slate cannot show stays in the file as it is.

        ## The .slate folder

        - `spaces.json`: the order, colour and icon of the top-level folders, the projects with their repositories, and the folder for quick notes (`captureSpace`).
        - `agents.json`: what agents may change through `slate mcp` (topic `agents`).
        - `prompts/<name>.md`: your own prompts for Ask Claude.

        ## The .trash folder

        A trashed note moves to `.trash/` with its path, and `.trash/manifest.json` lists where it came from and when.

        ## Other apps

        - Obsidian, iA Writer, VS Code, `grep` and scripts can read and write the notes. Slate sees each change at once.
        - Keep the header of a note when you change it.
        - Do not write into `.slate/` or `.trash/`. Use the `slate` command or the app.
        - Write a whole file in one step, not line by line.
        """
    )
}
