import Foundation

package enum AgentGuide {
    package static let begin = "<!-- slate:begin -->"
    package static let end = "<!-- slate:end -->"
    package static let fileNames = ["CLAUDE.md", "AGENTS.md"]
    package static let registration = "claude mcp add -s user slate -- slate mcp"
    package static let copilotRegistration = "copilot mcp add slate -- ~/.local/bin/slate mcp"

    package static var block: String {
        begin + "\n" + text + end + "\n"
    }

    private static let text = """
    # Slate notes folder

    Slate writes the text between the slate:begin and slate:end markers and replaces it when the app changes. Write your own text above or below the markers. Slate never changes it.

    This folder holds notes for Slate, a macOS notes app. Every note is a Markdown file. Other apps and scripts may read and change the notes, if they follow the rules below.

    ## Layout

    - `<Folder>/<Note>.md`: a note. A folder may hold sub-folders, like `Work/Clients/Call notes.md`.
    - `_attachments/`: images and files that notes link to. One flat folder.
    - `<Project>/`: a project, a folder for the documentation of one code repository. `<Project>/<ABC-123 Title>/` is a task folder with its task note `<ABC-123 Title>.md`, more notes and any files.
    - `.slate/`: settings of the app. Do not write here.
    - `.trash/`: deleted notes. Do not write here.
    - `CLAUDE.md`, `AGENTS.md`: this guide. They are not notes.

    ## A note file

    A note starts with a header between two `---` lines, then the body:

    ```
    ---
    id: 9b1deb4d-3b7d-4bad-9bdd-2b0d7b3dcb6d
    title: Groceries
    created: 2026-10-16T09:12:33+03:00
    updated: 2026-10-16T10:01:02+03:00
    pinned: false
    ---
    The body in Markdown.
    ```

    - The app owns `id`, `created` and `updated`. Never change `id`. Keep the header when you change a note.
    - `title` is the name in the app. The file name is the title.
    - Keep unknown header keys as they are.

    ## The Markdown that the app writes

    Headings `#`, `##`, `###`; paragraphs separated by one blank line (each more blank line between blocks shows as an empty line, so write more only when the owner wants space); `- item` lists, `1. item` lists and `- [ ] item` checklists, nested by two spaces; `> quote` with paragraphs and lists inside; fenced code blocks; `---` dividers; `**bold**`, `*italic*`, `~~strikethrough~~`, `` `code` ``; `[text](url)` links, plain `https://…` addresses (the app shows them as links) and `[[Note name]]` or `[[Note name|text]]` links to other notes; `![](../_attachments/file.png)` images on their own line, `![photo|420](…)` for an image 420 points wide; GitHub pipe tables, a line break in a cell as `<br>`, a `|` in a cell as `\\|` (also inside `` `code` ``), every row with as many cells as the header, images in cells. Code blocks with a language after the three backticks (`swift`, `objc`, `json`, `yaml`, `bash`, `diff`, `log`) get colours. A ` ```mermaid ` code block is a diagram: the app draws it (flowchart, sequenceDiagram, stateDiagram, classDiagram, erDiagram, gantt and the other Mermaid kinds) and shows the code only while the caret is in it, so use one when a picture explains a flow, the states of a screen or the parts of a feature better than text. Colours: `==text==` is a yellow highlight; `<mark style="background: #BBFABBA6;">text</mark>` a green one (blue `#ADCCFFA6`, pink `#FFB8EBA6`, purple `#D2B3FFA6`); `<span style="color: #E5484D;">text</span>` red text (orange `#F76B15`, green `#30A46C`, blue `#0090FF`, grey `#8B8D98`). Only these colours show; any other inline HTML shows as plain Markdown. A list item holds one line of text, its nested items and images, nothing else. An image goes under an item after a blank line, indented to the start of the item text (three spaces after `1. `, two after `- `), with a blank line after it; `attach_image` with `after` does this for you. A table, a code block, a quote or a second paragraph indented under an item makes the app show the whole list as plain Markdown, so put them after the list, not inside it. A quote or a callout holds paragraphs, lists and checklists only: a code block, a table, a heading or a second quote inside it makes the app show the whole quote as plain Markdown. Put a blank line between a paragraph and a list, and inside a quote a `>` line: a list that starts at a number other than 1 right under a paragraph is part of that paragraph, not a list. `[[Note#Heading]]` links to a section of a note, `[[#Heading]]` to a section of the same note; a click opens the note at that heading. Callouts, as in GitHub and Obsidian: `> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, `> [!CAUTION]`, `> [!QUESTION]`, `> [!ANSWER]` on the first line, an optional title after the marker, the text on the next `> ` lines; the app shows a tinted block with an icon and the title. Other Markdown stays in the file as it is, but the app shows it as plain text.

    ## Rules

    1. Use the Slate tools (MCP below) or the `slate` command when you can. They write the header, the file name and the search index for you.
    2. Move, rename and delete notes, files and folders only with the `slate` command or the MCP tools, never with `mv`, `rm` or a file write: they keep the links between notes, the colours and the order of folders, and the search index.
    3. Keep the header of every note.
    4. Never write into `.slate/` or `.trash/`.
    5. Put images into `_attachments/` with the name `yyyyMMdd-HHmmss-<source>.<ext>`, and link them with a path relative to the note: `../_attachments/<file>` from `Folder/Note.md`. Link any other file as `[<name>](../_attachments/<file>)` on its own line, with a blank line before and after: Slate shows it as a file card.
    6. Write a whole file in one operation. Do not write a file line by line.
    7. Do not delete files. Do not change files outside this folder. Do not store passwords, tokens or other secrets in notes.

    ## Projects and tasks

    A project belongs to a code repository. When you work on a task in a repository, keep its documentation in Slate, so the next session can go on where this one stopped:

    1. At the start of a session call `project_context` (MCP) or run `slate project` in the repository. It names the project, its tasks with status, and the task of the current branch.
    2. No task yet: `start_task` with a title like `ABC-123 Fix login`, or `slate task new "ABC-123 Fix login"`. Slate makes the task folder and the task note with Overview, Status, Key facts, Questions, Plan and Log. To put the task folder in a folder of the project, like `Features`, pass it as `folder`.
    3. Write what you learn into the task note or into more notes in the task folder. Add logs, screenshots, JSON and other files with `add_file`.
       Change a few lines with `replace_in_note` (one row, `[ ]` to `[x]`) or `update_section` (one section). Read one section with `read_section`. For a list that keeps the newest entry first, use `append_to_note` with `position: top`. Several changes at once go in one `batch_edit`.
       Keep the Plan as a checklist (`- [ ] 1. The step`) and mark a step done with `set_plan_item`. `project_context` shows how many steps are done.
    4. At the end of a session rewrite the Status section with `update_section`: the state, what blocks, the next step. Then call `log_progress` (or `slate task log ABC-123 "…"`) with one line of what was done. The Log keeps the newest 20 entries; older ones are in the note `<ticket> Log archive` in the task folder, linked at the top of the Log.
    5. Set the status with `set_task_status` (or `slate task status ABC-123 review`): `todo`, `active`, `review`, `done`, `dropped`.

    The header of a task note has `type: task`, `ticket`, `branch` and `status`. Keep them.

    ## Questions from the owner

    The owner asks an agent a question in any note with a callout: `> [!QUESTION]` on the first line, the question on the next `> ` lines. At the start of a session call `list_questions` with the task folder (or a note id). Answer each one with `answer_question` and its number: the answer goes into the callout and the marker becomes `> [!ANSWER]`, so the question is closed. Ask the owner a question the same way: write a `> [!QUESTION]` callout in the task note and say so in the session.

    ## The slate command

    Every command takes `--json` for JSON output and `--vault <folder>` for another notes folder. The install of Slate puts it into `~/.local/bin/slate`. The skill `slate` for Claude Code and Copilot says when and how to use it.

    - `slate new "Groceries" --space Drafts --body "Milk"`: make a note and print its path.
    - `slate append "Eggs" --path "Drafts/Groceries.md" --section "To buy"`: add text to a note, under a heading.
    - `slate search "milk"`: search titles and text.
    - `slate list --space Drafts`: list the notes, newest first.
    - `slate path --title "Groceries"`: print the file path of a note.
    - `slate open --title "Groceries"`: show a note in Slate. The link `slate://open?id=<id>` does the same. A folder has the link `slate://folder?path=<folder>`; a tool that takes a folder also takes that link or the absolute path of the folder.
    - `slate project`: the project of the current repository and its tasks. `slate project add MyApp --repo .` links a repository to a project.
    - `slate task new "ABC-123 Fix login"`, `slate task status ABC-123 done`, `slate task log ABC-123 "Next: tests"`: work with a task of the current repository.
    - `slate folder list`: every folder with its colour, icon, place in the sidebar and number of notes. `slate folder new Work/Archive`, `slate folder rename Work/Clients Customers`, `slate folder move Old --into Work/Archive` (or `--top`), `slate folder delete Work/Old` (its notes move to the parent folder or to Drafts), `slate folder color Work green`, `slate folder icon Work Star`, `slate folder order Work --first`.
    - `slate note move "Groceries" --to Work`, `slate note rename "Groceries" "Shopping"`, `slate note pin "Groceries"` (`--off` to unpin), `slate note trash "Groceries"`, `slate note restore Drafts/Groceries.md`, `slate trash list`: notes and the Slate Trash.
    - `slate file move Work/report.pdf --to Work/Archive`, `slate file rename Work/report.pdf summary`, `slate file trash Work/old.log`: files that are not notes.
    - `slate plan check plan.json`, `slate plan apply plan.json`, `slate plan undo`: many changes in one step. A plan is a JSON file with a list of steps, like `{"version": 1, "steps": [{"do": "note.move", "note": "Drafts/Idea.md", "to": "Work"}]}`; `slate docs cli` lists every step. `-` reads the plan from standard input. Every change prints the id that `slate plan undo` takes.
    - `slate docs`: the guide to Slate itself, its windows, keys and settings. `slate docs keys` prints one topic. Answer a question about Slate from it.

    Every command that changes something takes `--dry-run`: it changes nothing and prints what would happen. A refused change prints one sentence and changes nothing. Ask the owner before a delete or a trash. For more than three items, write a plan, show the owner what `slate plan check` prints, and run `slate plan apply` only after a yes.

    ## MCP server

    `slate mcp` is an MCP server over stdio. Add it to Claude Code with `\(registration)`, to Copilot with `\(copilotRegistration)`. Its tools: `list_folders`, `list_notes`, `search_notes`, `read_note`, `read_section`, `list_backlinks`, `list_questions`, `answer_question`, `create_note`, `append_to_note`, `replace_in_note`, `update_section`, `batch_edit`, `update_note`, `move_note`, `rename_note`, `trash_note`, `list_trash`, `restore_note`, `create_folder`, `move_folder`, `delete_folder`, `set_folder_look`, `attach_image`, `open_in_slate`, `slate_guide`, and for projects `project_context`, `start_task`, `set_task_status`, `set_plan_item`, `log_progress`, `add_file`, `list_files`, `save_version`, and for other files of a folder `read_file`, `replace_in_file`, `update_file`, `move_file`, `trash_file`, and for many changes at once `apply_plan` and `undo_plan`. The resource `slate://note/<id>` gives the text of a note. Wherever a tool asks for a note `id`, the note's path (`Drafts/Groceries.md` or an absolute path), its `slate://` link or its exact title works too.

    The owner chooses in Slate which folders agents may change, and whether agents may create notes or move notes to the Trash. A tool that is not allowed answers with a sentence that says so. Slate keeps a version of the note before every change by an agent.

    """
}
