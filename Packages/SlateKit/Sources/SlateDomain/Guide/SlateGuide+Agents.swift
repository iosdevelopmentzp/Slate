import Foundation

extension SlateGuide {
    static let agents = Topic(
        id: "agents",
        title: "AI agents",
        summary: "AI access, slate mcp and its tools, the skill, question callouts, Ask Claude, the agent banner.",
        text: """
        AI agents, like Claude Code, can work with your notes. They use the `slate` command, or the MCP server `slate mcp`, or they read the files.

        ## AI access

        Settings → General → AI access says what agents may change through `slate mcp`:

        - one switch per folder: agents may change notes there (Drafts at first; a folder allows its sub-folders too);
        - Allow agents to create notes (on at first);
        - Allow agents to move notes to the Trash (off at first).

        Agents may read every note. The choice is kept in `.slate/agents.json`. Folders that start with `.` or `_` are never open to agents. A tool that is not allowed answers with a sentence that says so.

        The `slate` command does not follow AI access: it is your own tool, and an agent with a shell could move the files anyway.

        ## The MCP server

        - `slate mcp` is an MCP server over standard input and output.
        - Add it to Claude Code with `claude mcp add -s user slate -- slate mcp`. Settings → General → AI access has this line with Copy.
        - Add it to Copilot with `copilot mcp add slate -- ~/.local/bin/slate mcp`. The install of Slate prints this line when Copilot is there; Slate never changes the settings of Copilot. Other agents that take MCP servers can run the same command.
        - After an install of Slate, the server starts its new version by itself on the next call.
        - Wherever a tool asks for a note, the note id, its path (inside the notes folder or absolute), its `slate://` link or its exact title works. A folder can be a path, an absolute path or a `slate://folder` link.

        Its tools:

        - Find and read: `list_folders`, `list_notes`, `search_notes`, `read_note`, `read_section`, `list_backlinks`, `list_questions`.
        - Write: `create_note`, `append_to_note`, `replace_in_note`, `update_section`, `update_note`, `batch_edit`, `answer_question`, `attach_image`, `save_version`.
        - Move and delete: `move_note`, `rename_note`, `trash_note`, `list_trash`, `restore_note`.
        - Folders: `create_folder`, `move_folder` (also a top-level folder, and a rename), `delete_folder` (needs the permission to move notes to the Trash), `set_folder_look` (the colour and the icon of a top-level folder). `list_folders` also gives the colour, the icon, the place in the sidebar, and whether a folder is a project or the default folder.
        - Projects and tasks: `project_context`, `start_task`, `set_task_status`, `set_plan_item`, `log_progress`.
        - Files that are not notes: `add_file`, `list_files`, `read_file`, `replace_in_file`, `update_file`, `move_file` (a move, a rename or both), `trash_file`.
        - Plans: `apply_plan` runs many changes to folders, notes and files as one plan, with `dryRun` to check it first (the steps are in topic `cli`). Every step must be in folders agents may change, or nothing runs. `undo_plan` puts back the last plan, or the one with the id; a change by one tool, like `move_folder`, is a plan too.
        - The app and this guide: `open_in_slate`, `slate_guide`.

        The resource `slate://note/<id>` gives the text of a note.

        ## What Slate does for agents

        - Slate writes a guide for agents into `CLAUDE.md` and `AGENTS.md` at the top of the notes folder, between `<!-- slate:begin -->` and `<!-- slate:end -->`. Your own text outside the markers stays.
        - Slate keeps a version before and after every change by an agent.
        - A note an agent changed since you last read it has a purple mark on its card, and a banner "An agent changed this note" with Show Changes and Got It.
        - Settings → General → Check-up → Activity lists the changes by agents.
        - The install of Slate puts its skills into `~/.claude/skills/` for Claude Code and `~/.copilot/skills/` for Copilot, as links into `~/Library/Application Support/Slate/skills/`. A skill folder you made yourself is never changed.

        ## The skills

        - `slate`, for Claude Code and Copilot: the agent answers a question about Slate from `slate docs`, not from memory, and changes folders, notes and files only with the `slate` command, never with `mv` or `rm`. It looks first with `slate folder list` and `slate list`. For more than three items it writes a plan, shows you the result of `slate plan check`, and runs `slate plan apply` only after your yes; `slate plan undo` puts it back. It always asks before `slate folder delete`, `slate note trash` and `slate file trash`.
        - `slate-task`, for Claude Code: keeps the documentation of a code task in Slate. It needs `slate mcp`.

        The skill `slate` changes where things are, not the text of a note: for the text an agent needs `slate mcp`.

        ## Questions for agents

        Write a callout `> [!QUESTION]` in a note, with the question on the next `> ` lines. An agent finds open questions with `list_questions` and answers with `answer_question`. The answer goes under the question, and the callout becomes `> [!ANSWER]`.

        ## Ask Claude

        The sparkles button in the top line of a note runs your local `claude` command on the note. It has Summarize, Open Items, Standup Update, your own prompts from `.slate/prompts/`, and Ask a Question…. The answer shows in a purple card under the title, with Insert (at the caret), Copy and Close, or Stop while it runs.

        ## Drag a note to an agent

        A note card dragged into a terminal or an agent window carries the note file. Copy Path and Copy Link in the menu of a note or a folder give its path or its link.
        """
    )
}
