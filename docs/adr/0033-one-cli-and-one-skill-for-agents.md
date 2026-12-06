# ADR 0033: One CLI and one skill for agents

Status: accepted as the direction, 2026-12-06 (the owner's words of that day). Not built. The owner answered the four questions at the end on the same day. Extends ADR 0010 (agents work with the notes folder). Changes ADR 0023 (the install also installs skills). Phase `C5` changes `STORAGE-FORMAT.md` sections 2.4 and 3.3. The work plan is `docs/cli-skill-plan.md`.

## Context

The owner wants to ask an AI agent, in Claude Code or in GitHub Copilot, to change things in the notes folder: set folder colours, reorganise the paths of notes, files and folders, and so on. The owner also wants to ask the agent about Slate itself: what it can do, its keys, its particular behaviour.

What exists today:

- The `slate` command makes, finds and extends notes (`new`, `open`, `append`, `today`, `search`, `list`, `path`, `project`, `task`). It cannot move, rename or delete anything, and it knows nothing about folders.
- `slate mcp` has 34 tools. It moves and renames notes and sub-folders. It cannot make or delete a folder, cannot move or rename a top-level folder, cannot move a file, and cannot set a colour, an icon or the order of folders.
- The colour, the icon and the order of a top-level folder live in `.slate/spaces.json`. Only the app changes them, and it does so in `VaultStore`, without a use case. Sub-folders have no colour and no icon.
- The skill `slate-task` is a link from `~/.claude/skills` to a developer checkout. Nothing installs it. Copilot has no Slate skill.
- There is no guide for the owner. `AgentGuide` (the `CLAUDE.md` of the notes folder) is for agents and is about the file format.

## Decision

### 1. One command is the agent's hands

`slate` gets the commands an agent needs to change the notes folder. The names are a contract, like the MCP tool names.

| Group | Commands |
|---|---|
| `slate folder` | `list`, `new`, `rename`, `move`, `delete`, `color`, `icon`, `order` |
| `slate note` | `move`, `rename`, `trash`, `restore`, `pin` |
| `slate file` | `move`, `rename`, `trash` |
| `slate trash` | `list` |
| `slate plan` | `check`, `apply`, `undo` |
| `slate docs` | `[topic]` |

The old commands stay as they are.

Every command that changes something has `--dry-run` and `--json`. `--dry-run` changes nothing and prints what would happen. `--json` prints one JSON object. A refused change is a plain sentence and a non-zero exit code.

### 2. One core in the Domain, three users

A change is a value, `VaultEdit` (make a folder, move a folder, rename a note, set a colour, and so on). A list of them is a `VaultEditPlan`.

- `VaultEditPlanner` is a pure policy. It takes a plan and a picture of the folder tree, and says for each step whether it can run, what the result is, and which links change. This is `--dry-run`.
- `ApplyVaultEditsUseCase` runs the steps through the use cases the app already has (`MoveFolderUseCase`, `RenameSpaceUseCase`, `MoveNoteUseCase` and the others). It stops at the first step that fails and reports what ran and what did not.
- A CLI command is a plan with one step. An MCP tool is the same plan, after the check of `.slate/agents.json`. The app moves its own colour, icon, order and file rename code onto the same new use cases.

No logic is copied: the CLI, `slate mcp` and the app call the same Domain code.

### 3. `slate mcp` stays and grows with the CLI

Each new ability is a CLI command and an MCP tool: `create_folder`, `delete_folder`, `set_folder_look`, `move_file`, `apply_plan`, `slate_guide`. `list_folders` also gives the colour, the icon and the order. `move_folder` also takes a top-level folder.

### 4. A large change is a plan first

A reorganisation is a JSON file with steps. `slate plan check` shows the result and changes nothing. `slate plan apply` runs it. Slate keeps the applied plan with its reverse, so `slate plan undo` puts things back. The skill tells the agent: more than three items means a plan, the owner sees the result of the check, and the agent applies it only after a yes.

### 5. Safety

- Slate keeps a version before and after each changing command, and one pair for a whole plan, when Versions are on in Settings. The answer says when they are off.
- `slate plan undo` works without Versions.
- Nothing is deleted for good. A trashed note goes to the Slate Trash. A deleted folder moves its notes to the parent folder or to Drafts, as in the app; its other files go to the macOS Trash.
- The rules of the app hold: the default folder cannot be deleted or moved into a folder, a project cannot be moved into a folder, `.slate/`, `.trash/`, `_attachments/` and `_templates/` cannot be touched.
- A running Slate sees every change through its folder watcher. A change of `.slate/spaces.json` gives a rescan, and the sidebar reads the folders again. This was checked in the code and has a test for the watcher part; it was not seen in a running app.

### 6. Links follow a move (phase `C5`)

Today a rename of a note rewrites `[[Name]]` links, and nothing else follows. After `C5` Slate also rewrites `[[Folder/Name]]` links and relative Markdown links to `.md` files when a note or a folder moves or a top-level folder is renamed, and Markdown links to `.md` files when a note is renamed. `--dry-run` lists the notes whose links change. This is a change of the storage contract, so `C5` updates `STORAGE-FORMAT.md` sections 2.4 and 3.3.

Built in `C5`, 2026-12-06. The rule is in `STORAGE-FORMAT.md` 2.4, 3.3 and the new 3.5.

- It runs for a move of a note, a move or a rename of any folder (top-level or sub-folder), and for the notes a deleted folder gives to its parent. It runs in the app, in `slate` and in `slate mcp`, because all three use the same use cases.
- Before the first note changes, Slate keeps a version of the notes folder when Versions are on.
- The notes that link to a moved note come from the search index, as for a rename. A link is rewritten only when it no longer points at the right note. `[[Stem]]` links are not changed by a move.
- A note that cannot be written keeps its old links; the move is not rolled back.

### 7. `slate docs` is the guide for the owner

- The guide is text in the Domain: `SlateGuide`, one topic per file, in plain English. It is inside the `slate` binary, so it always has the version of the installed Slate.
- `slate docs` prints the list of topics. `slate docs <topic>` prints one topic as Markdown. The MCP tool `slate_guide` gives the same text.
- Tests keep it equal to the app: every topic has text; the topic `cli` names every command; the topic `agents` names every MCP tool; the topic `look` names every colour and icon; the topic `keys` names every key of the main menu. The skill `update-docs` gets the rule that a change the owner can see updates its topic.

### 8. One skill, `slate`, for Claude Code and Copilot

`Skills/slate/SKILL.md` in the Agent Skills format, with only the fields `name` and `description`, so both agents read it. It says: answer questions about Slate with `slate docs`, never from memory; change folders, notes and files only with `slate …`, never with `mv`, `rm` or a write into `.slate/`; plan first for a large change; ask before a delete.

### 9. The install installs the skills

`Scripts/install.sh`, and so every Update Now, runs `Scripts/install-skills.sh`:

1. It copies every folder of `Skills/` into `~/Library/Application Support/Slate/skills/`. The copy comes from the same checkout that built the binary, so the skill and the command always match.
2. It links each skill into `~/.claude/skills/` (when `~/.claude` exists) and the skill `slate` into `~/.copilot/skills/` (when `~/.copilot` exists).
3. A link that is already right stays. A link that points at a `Skills/<name>` folder of a Slate checkout is moved to the copy, and the script says so. A real folder, a file, or a link to any other place is never touched: the script prints one line about it and goes on.
4. A failure here never fails the install.

This differs from the first proposal, which linked to the build clone (`…/Slate/source/Skills`). The clone is missing or old after an install from a developer checkout, and during Update Now it is already at the new commit while the build still runs, or after the build failed. A copy made at the end of the install has none of these problems.

## Consequences

- An agent with only a shell (Copilot, a script) can do everything the app can do with folders, and cannot break the format.
- One more thing to keep current: the guide. Tests catch a missing command, tool, colour, icon or key; they cannot catch a wrong sentence.
- A change to a skill in the repository is live after an install, not at once.
- No new package and no new program. The work uses `swift-argument-parser`, the MCP package and the system `ln` and `cp`.

## Alternatives rejected

- New abilities only in `slate mcp`: Copilot has no `slate mcp` registered, and the owner asked for one CLI.
- The guide as Markdown files next to the skill: the files could be a different version than the binary, and `slate docs` would have to find them on disk.
- The guide as a package resource: an executable copied to `~/.local/bin` has no resource bundle next to it.
- Links to the build clone for the skills: see point 9.
- Logic for links and skills in the CLI code: `ARCHITECTURE.md` allows no file logic in `SlateCLI`.

## Questions for the owner

Answered on 2026-12-06, each with the recommended choice: the CLI does not follow AI access; `slate-docs` stays untouched; the install prints how to add `slate mcp` to Copilot; links follow a move.

1. Do the new CLI commands follow AI access (`.slate/agents.json`)? Recommended: no, as the CLI today (ADR 0010). An agent with a shell can already move files with `mv`; the commands are the safer way, with `--dry-run`, versions and undo. `slate mcp` keeps its limits.
2. `slate-docs` is a folder made by hand in `~/.claude/skills`, not a part of this repository. Recommended: leave it; the install never touches it.
3. Note text for Copilot, which has no `slate mcp`. Recommended: the install prints how to register `slate mcp` in Copilot, and the owner does it by hand. Not recommended: the install writes into the Copilot settings.
4. Phase `C5` (links follow a move) changes the storage contract. Recommended: build it. The other way is to only report the links that break.
