import Foundation

extension SlateGuide {
    static let cli = Topic(
        id: "cli",
        title: "The slate command",
        summary: "Every command of slate, with one example.",
        text: """
        `slate` works with the notes folder from a terminal. It works when Slate is not running. The install of Slate puts it into `~/.local/bin/slate`.

        ## Options of every command

        - `--vault <folder>`: another notes folder. Without it, `slate` uses `SLATE_VAULT`, or the notes folder of the installed Slate.
        - `--json`: print JSON instead of lines. A changing command prints one object: `ok`, `dryRun`, the `steps` with their `result` (`done`, `would run`, `refused`, `not run` or `skipped`), `versions` (`kept` or `off`), and `undo`, the id that `slate plan undo` takes. A step can have a `warning`, like a file that undo cannot bring back.
        - `--help`: the help of a command, like `slate task new --help`.

        ## Notes

        - `slate new`: make a note and print its path. `slate new "Groceries" --space Drafts --body "Milk"`. `--open` shows it in Slate.
        - `slate open`: show a note in Slate, by `--title`, `--id` or `--ticket`. `slate open --title "Groceries"`.
        - `slate append`: add text to a note, under a heading with `--section`. `slate append "Eggs" --path "Drafts/Groceries.md" --section "To buy"`.
        - `slate today`: print the path of the note of today, named by the date; make it when it is missing. `slate today --open`.
        - `slate search`: search the titles and the text. `slate search "milk" --limit 5`.
        - `slate list`: list the notes, newest first. `slate list --space Drafts`.
        - `slate path`: print the file path of a note. `slate path --title "Groceries"`.

        ## Folders

        Every command that changes something has `--dry-run`, which changes nothing and prints what would happen. Slate keeps a version before and after each change, when versions are on. A refused change prints one sentence and changes nothing. Each change prints the line `slate plan undo <id>` that puts it back.

        - `slate folder`: work with folders.
        - `slate folder list`: every folder with its colour, icon, place and number of notes, and whether it is a project or the default folder. `slate folder list --json`.
        - `slate folder new`: make a folder; a missing parent folder is made too. `slate folder new Work/Archive`.
        - `slate folder rename`: rename a top-level folder or a sub-folder. `slate folder rename Work/Clients Customers`.
        - `slate folder move`: move a folder into another folder with `--into`, or to the top level with `--top`. `slate folder move Old --into Work/Archive`.
        - `slate folder delete`: delete a folder, as in the app: its notes move to the parent folder, or to the default folder; other files go to the macOS Trash. `slate folder delete Work/Old --dry-run`.
        - `slate folder color`: the colour of a top-level folder (topic `look`). `slate folder color Work green`.
        - `slate folder icon`: the icon of a top-level folder, by its name or its symbol. `slate folder icon Work Star`.
        - `slate folder order`: the place of a top-level folder in the sidebar, with `--before <folder>`, `--after <folder>`, `--first` or `--last`. `slate folder order Work --first`.

        A folder can be a path inside the notes folder (`Work/Clients`), an absolute path, or a `slate://folder` link.

        ## Moving notes and files

        These commands also have `--dry-run`. A note can be its id, its path, its `slate://` link or its exact title; when two notes have the title, the command names both paths and changes nothing. A file is its path inside the notes folder.

        - `slate note`: move, rename, trash, restore and pin notes.
        - `slate note move`: move a note into a folder that exists. `slate note move "Groceries" --to Work`.
        - `slate note rename`: a new title; the file name, the `[[links]]` and the Markdown links to its file in other notes follow. A daily note keeps its file name. `slate note rename "Groceries" "Shopping"`.
        - `slate note trash`: move a note to the Trash of Slate, where it stays 30 days. `slate note trash "Groceries"`.
        - `slate note restore`: bring a note back from the Trash, by the path it had. `slate note restore Drafts/Groceries.md`.
        - `slate note pin`: pin a note, or unpin it with `--off`. `slate note pin "Groceries" --off`.
        - `slate file`: move, rename and trash files that are not notes.
        - `slate file move`: move a file into a folder that exists. `slate file move Work/report.pdf --to Work/Archive`.
        - `slate file rename`: a new name; a name without an extension keeps the old one. `slate file rename Work/report.pdf summary`.
        - `slate file trash`: move a file to the macOS Trash. `slate file trash Work/old.log`.
        - `slate trash`: the Trash of Slate.
        - `slate trash list`: the notes in the Trash, newest first, with the path they had. `slate trash list --json`.

        ## Plans: many changes in one step

        A plan is a JSON file with a list of steps. Use it for a reorganisation of more than a few items. `<file>` can be `-` for standard input.

        - `slate plan`: check, apply and undo plans.
        - `slate plan check`: check every step and print what it would do. Changes nothing. `slate plan check reorganise.json`.
        - `slate plan apply`: run the plan. Slate first checks every step; when one step is refused, nothing runs. When a step fails on disk, the run stops and the answer says which steps ran. `slate plan apply reorganise.json`.
        - `slate plan undo`: put back the last applied plan, or the plan with the id. `slate plan undo 20261206-101502`.

        The steps run in order, and a later step sees the result of an earlier one. Each step has `do` and its keys:

        | Step | Keys |
        |---|---|
        | `folder.new` | `path` |
        | `folder.rename` | `folder`, `name` |
        | `folder.move` | `folder`, and `into` or `"top": true` |
        | `folder.delete` | `folder` |
        | `folder.look` | `folder`, `color`, `icon` |
        | `folder.order` | `folder`, and `before`, `after`, `"first": true` or `"last": true` |
        | `note.move` | `note`, `to` |
        | `note.rename` | `note`, `title` |
        | `note.trash` | `note` |
        | `note.restore` | `note`: the path it had |
        | `note.pin` | `note`, `pinned` (true by default) |
        | `file.move` | `file`, `to` |
        | `file.rename` | `file`, `name` |
        | `file.trash` | `file` |

        ```json
        {
          "version": 1,
          "steps": [
            { "do": "folder.new", "path": "Work/Archive" },
            { "do": "folder.move", "folder": "Old", "into": "Work/Archive" },
            { "do": "note.move", "note": "Drafts/Idea.md", "to": "Work" },
            { "do": "folder.look", "folder": "Work", "color": "green", "icon": "briefcase.fill" }
          ]
        }
        ```

        Undo:

        - Slate keeps the last 20 applied plans in its own support folder, not in the notes folder. A single change, like `slate folder move`, is a plan with one step, so `slate plan undo` puts it back too.
        - Undo runs the reverse steps: a move back, the old name, the old colour, a restore from the Trash of Slate, the notes of a deleted folder back in a new folder with the same name.
        - A step whose item is no longer where the plan left it is skipped, and the answer says so. A folder the plan made is deleted only when it is empty.
        - Files that went to the macOS Trash do not come back. The check says so before the run.
        - When a name was taken, a moved note got a number, like `Idea 2`; after undo it keeps that name.
        - Undo works when versions are off.

        ## Projects and tasks

        - `slate project`: the project of the current repository and its tasks. The same as `slate project show`. `slate project show --repo ~/dev/myapp`.
        - `slate project add`: make a project, or make a folder a project, and link a repository. `slate project add MyApp --repo .`.
        - `slate task`: work with a task of the current repository.
        - `slate task new`: a task folder and a task note. `slate task new "ABC-123 Fix login"`.
        - `slate task status`: `todo`, `active`, `review`, `done` or `dropped`. `slate task status ABC-123 review`.
        - `slate task log`: a dated line in the Log of the task note. `slate task log ABC-123 "Wrote the test."`.

        ## This guide

        - `slate docs`: the list of topics. `slate docs keys` prints one topic. `slate docs --json` prints the topics as JSON.

        ## For agents and scripts

        - `slate mcp`: the MCP server for AI agents (topic `agents`). `claude mcp add -s user slate -- slate mcp` adds it to Claude Code.
        - `slate version`: print the version of the command. `slate version`.

        ## Rules

        - Write notes with `slate` or with Slate, not by hand in `.slate/` or `.trash/`.
        - A command that fails prints one sentence that says what to do, and ends with a non-zero exit code.
        """
    )
}
