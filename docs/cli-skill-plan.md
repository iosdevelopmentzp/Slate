# One CLI and one skill for agents: phases for `main`

This is the work plan for ADR 0033 (`docs/adr/0033-one-cli-and-one-skill-for-agents.md`). Read the ADR first: it has the decision. This file says what was found, what each phase builds, in which order, and in which files.

- 8 phases, `C0` to `C7`. Each phase is one feature for `main`: one branch, one squashed commit.
- At most two threads work at once. Two phases that run at the same time never change the same file (section 5).
- A new thread can do a phase with only this file, the ADR and the project documents.
- No phase starts before the owner has answered the questions of section 8 that touch it.

Contents: 1. Rules for every phase · 2. What was found · 3. The design · 4. Phase briefs · 5. Order and file owners · 6. Risks · 7. Copilot: what is verified · 8. Questions for the owner.

---

## 1. Rules for every phase

1. Read first: `CLAUDE.md`, `.claude/rules/`, the skills `slate-map`, `testing` and `update-docs`, ADR 0010, ADR 0033, sections 1 to 3 of this file and your phase brief.
2. The orchestrator gives the phase its branch, its start commit, its `STATUS.md` decision number and its manual check numbers (from 217 on). A phase never picks these numbers itself.
3. `Scripts/build.sh` and `Scripts/test.sh` are clean before the report. New logic has a test.
4. A phase changes only the files of its brief. When it needs another file, it stops and asks the orchestrator.
5. `CHANGELOG.md` and `docs/STATUS.md` are shared by every phase. A phase adds one block to each and changes nothing else there. The orchestrator joins them at the squash.
6. Before the report the thread merges the newest `main` into its branch and runs the build and the tests again. The guide tests of `C3` fail when a command, a tool, a colour, an icon or a key has no line in the guide: the phase that merges second adds the missing lines.
7. Never launch the installed Slate, never run `Scripts/install.sh` or `Scripts/update.sh`, never touch the owner's notes folder, `~/.claude` or `~/.copilot`. Tests use temporary folders. The owner runs the manual checks.
8. No new package and no new program. If a phase finds that it needs one, it stops and asks.
9. Plain English in every text: the guide, the skill, command help, errors, JSON keys.
10. A step that fails twice in a row: stop, report it as blocked.

---

## 2. What was found

### 2.1 What an agent can do today

"App" means a person can do it in the window.

| Operation | App | `slate` | `slate mcp` |
|---|---|---|---|
| Make, list, search, append to a note | yes | `new`, `list`, `search`, `append`, `today`, `path` | yes |
| Read and change note text | yes | no (the file path, then a file tool) | `read_note`, `read_section`, `replace_in_note`, `update_section`, `update_note`, `batch_edit` |
| Move a note | yes | no | `move_note` |
| Rename a note (title, file, `[[links]]`) | yes | no | `rename_note` |
| Trash and restore a note | yes | no | `trash_note`, `list_trash`, `restore_note` |
| Pin a note | yes | no | no |
| List folders | yes | no | `list_folders` (no colour, icon or order) |
| Make a folder | yes | no | only as a side effect of `create_note` and `move_note` |
| Rename or move a sub-folder | yes | no | `move_folder` |
| Rename or move a top-level folder | yes | no | no (`move_folder` refuses it) |
| Delete a folder | yes | no | no |
| Colour, icon, order of a top-level folder | yes | no | no |
| Add, read, change, trash a file that is not a note | yes | no | `add_file`, `list_files`, `read_file`, `replace_in_file`, `update_file`, `trash_file` |
| Move or rename a file that is not a note | yes (rename) | no | no |
| Projects and tasks | yes | `project`, `task` | `project_context`, `start_task`, `set_task_status`, `log_progress` |
| Save a version | yes | no | `save_version` |
| Many changes in one step, with a preview and an undo | no | no | no |
| A guide for the owner | no | no | no |

### 2.2 Facts from the code

| Fact | Where |
|---|---|
| The colour, icon and order of a top-level folder are in `.slate/spaces.json`. Eight colours (`SpaceColor`). Sub-folders have no entry there, so no colour and no icon | `STORAGE-FORMAT.md` 7.1, `Space`, `FileVaultConfigRepository` |
| The app sets colour, icon and order in `VaultStore` (`setColor`, `setIcon`, the move by offset): it changes its copy of the config and saves the whole list. There is no use case | `SlatePresentation/Features/Vault/VaultStore.swift` |
| The 16 icons a person can pick are a list in Presentation | `Features/Vault/Models/FolderIcon.swift` |
| A file rename in the app is code in a store (`FolderFilesStore.commitRename` with `FileNamePolicy`). There is no use case | `Features/Files/FolderFilesStore.swift` |
| A running Slate sees an outside change of `.slate/`: the watcher turns it into `.rescan`, `VaultChangeFeed` posts `spacesChanged`, and `VaultStore.refresh()` reads the folders again. Checked by reading the code and by the test `ChangeCoalescerTests` (the watcher part), not in a running app | `SlateData/Watch/ChangeCoalescer.swift` (`classify`), `Shared/VaultChangeFeed.swift`, `VaultStore.init` |
| A rename of a note rewrites `[[Name]]` links in other notes. Markdown links to its `.md` file are not rewritten | `RenameNoteUseCase`, `WikilinkPolicy.rewrite` |
| A move of a note or a folder rewrites only the links into `_attachments/`, when the depth changes. `[[Name]]` links still work, because they find a note by its name. `[[Folder/Name]]` links and relative Markdown links break | `MoveNoteUseCase`, `MoveFolderUseCase`, `AttachmentPolicy.rewriteLinks` |
| A rename of a top-level folder rewrites no note | `RenameSpaceUseCase` |
| Deleting a folder moves its notes to the parent folder (a sub-folder) or to the default folder (a top-level folder). What is left goes to the macOS Trash when it holds visible files | `DeleteFolderUseCase`, `DeleteSpaceUseCase`, `FileVaultStore.removeFolder` |
| The default folder cannot be deleted or moved into a folder. A project cannot be moved into a folder | `MoveFolderUseCase`, `DeleteSpaceUseCase` |
| A version is kept only when Versions are on in Settings and git is there | `SnapshotHistoryUseCase` |
| The CLI does not read `.slate/agents.json`; `slate mcp` reads it before every call | ADR 0010 point 4, `MCPToolRunner.permissions()` |
| A part of the MCP logic is in the runner, not in the Domain: the move plus rename of `move_folder`, making a missing folder, removing an emptied folder, finding a note by id, path, link or title | `SlateCLI/MCPToolRunner*.swift` |
| An executable copied to `~/.local/bin` has no resource bundle next to it. Text inside the binary must be Swift code, as `AgentGuide` is | `Scripts/install.sh`, `SlateDomain/Policies/AgentGuide.swift` |
| `install.sh` run from a developer checkout does not update the build clone. `update.sh` resets the clone to the new commit before the build | `Scripts/install.sh`, `Scripts/update.sh` |
| The link `slate-task` in `~/.claude/skills` points at a developer checkout. `slate-docs` there is a real folder made by hand; it is not in this repository | read on the owner's Mac, 2026-12-06 |

---

## 3. The design

### 3.1 Commands

A folder argument takes a path inside the notes folder (`Work/Clients`), an absolute path inside it, or a `slate://folder` link, as `slate mcp` does (`AgentPathPolicy.folder`). A note argument takes an id, a path, a `slate://` link or the exact title. The code that finds a note moves out of `MCPToolRunner` into one helper of `SlateCLI` that the commands and the tools share.

| Command | Does | Step of the core |
|---|---|---|
| `slate folder list` | Every folder with its path, colour, icon, position, number of notes, and whether it is a project or the default folder | none (reads) |
| `slate folder new <path>` | Makes a folder; a missing parent is made too | `folder.new` |
| `slate folder rename <folder> <name>` | Renames a top-level folder or a sub-folder | `folder.rename` |
| `slate folder move <folder> --into <folder>` or `--top` | Moves a folder into another one, or to the top level | `folder.move` |
| `slate folder delete <folder>` | As in the app: the notes move to the parent or to the default folder, other files go to the macOS Trash | `folder.delete` |
| `slate folder color <folder> <colour>` | One of the eight colours. Top-level folders only | `folder.look` |
| `slate folder icon <folder> <icon>` | One of the 16 icons, by its name (`Star`) or its symbol (`star.fill`). Top-level folders only | `folder.look` |
| `slate folder order <folder> --before <other>`, `--after <other>`, `--first` or `--last` | The place in the sidebar, inside its own group (folders or projects) | `folder.order` |
| `slate note move <note> --to <folder>` | Moves a note | `note.move` |
| `slate note rename <note> <title>` | The title, the file name and the links | `note.rename` |
| `slate note trash <note>`, `slate note restore <path>` | The Slate Trash | `note.trash`, `note.restore` |
| `slate note pin <note>` with `--off` | Pin or unpin | `note.pin` |
| `slate file move <file> --to <folder>`, `slate file rename <file> <name>`, `slate file trash <file>` | A file that is not a note | `file.move`, `file.rename`, `file.trash` |
| `slate trash list` | The notes in the Slate Trash | none (reads) |
| `slate plan check <file>` | Checks a plan and prints the result. Changes nothing | all |
| `slate plan apply <file>` | Runs a plan | all |
| `slate plan undo [id]` | Puts back the last applied plan, or the one with the id | all |
| `slate docs [topic]` | The guide | none (reads) |

Every changing command has `--dry-run` and `--json` (the `--json` of `VaultOptions`). `<file>` can be `-` for standard input.

The command is `color`, as the key in `spaces.json`. The guide and the skill write "colour" in sentences.

### 3.2 The answer of a changing command

One JSON object with `--json`; the same facts as short lines without it.

```json
{
  "ok": true,
  "dryRun": false,
  "steps": [
    { "do": "folder.move", "from": "Old", "to": "Work/Old", "result": "done", "notes": 12, "files": 3, "linksChanged": ["Work/Index.md"] }
  ],
  "versions": "kept",
  "undo": "20261206-101502"
}
```

- `result` is `done`, `would run`, `refused` or `not run`. A refused step has `reason`, one plain sentence.
- `versions` is `kept` or `off`.
- A refusal gives `"ok": false` and exit code 1. Nothing is written when the check of any step fails.

### 3.3 The plan file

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

The steps run in order. The check runs every step on a picture of the tree in memory, so a later step sees the result of an earlier one. `apply` first runs the same check; when one step is refused, nothing runs. When a step fails on disk, the run stops, and the answer says which steps ran.

Slate keeps the last 20 applied plans with their reverse steps in its support folder (not in the notes folder). The reverse of a step is another step where that is possible: a move back, the old name, the old colour, a restore from the Slate Trash, the notes of a deleted folder back in a new folder of the same name. A file that went to the macOS Trash is not brought back; the check says so before the run. `undo` skips a step whose item is no longer where the plan left it, and reports it.

### 3.4 The core

| Type | Module | Role |
|---|---|---|
| `VaultEdit` | Domain, `Models/` | One step, an enum |
| `VaultEditPlan` | Domain, `Models/` | The steps |
| `VaultTree` | Domain, `Models/` | A picture of the folders (with look, project and default flags), the notes and the files |
| `VaultEditPlanner` | Domain, `Policies/` | Pure: plan and tree in, a preview out (per step: can run or the reason, the result, the links that change) |
| `ApplyVaultEditsUseCase` | Domain, `UseCases/` | Reads the tree, runs the planner, keeps a version, runs each step through the existing use cases, keeps a version, returns the report |
| `SetSpaceLookUseCase`, `ReorderSpaceUseCase`, `MoveFileUseCase` | Domain, `UseCases/` | The three things the app does without a use case today. Each reads the config or the file list fresh, changes one thing and saves. `VaultStore` and `FolderFilesStore` call them |
| `SpaceIcon` | Domain, `Models/` | The 16 symbols. `FolderIcon` in Presentation keeps the titles and takes the symbols from it |
| `VaultEditPlanCodec` | Domain, `Codec/` (`C6`) | The plan file, both ways |
| `AppliedPlanLog` | Domain port, live in Data (`C6`) | The last 20 applied plans with their reverse |

`slate mcp` checks `.slate/agents.json` for every step before it calls the core (`AgentPermissions`, one function that takes a `VaultEdit`). The CLI does not (question 1 of section 8).

### 3.5 The guide

`SlateGuide` in `SlateDomain/Guide/`: `SlateGuide.swift` (the topic list, the index, the lookup) and one file per topic, `SlateGuide+<Topic>.swift`. Each topic has an id, a title, one line for the index and the Markdown text.

| Topic | Holds |
|---|---|
| `start` | What Slate is, the window and its three columns, folders and notes, where the notes are on disk |
| `folders` | Folders and sub-folders, Drafts as the default folder, make, rename, move, delete, order, what a delete does with the notes |
| `look` | The eight colours and 16 icons, that only top-level folders have them, where they are kept |
| `notes` | Make a note, title and file name, pin, move, duplicate, links between notes, what a rename does |
| `editor` | Styles, lists, checklists, tables, images, code, callouts, highlights, diagrams, file cards, Find in Note, several carets, folding |
| `search` | The search field, what is found, files in the results |
| `keys` | Every key, from `UX.md` section 8 |
| `quick-note` | The quick note field, the menu bar icon, the global keys, "Add to Slate" in Services |
| `files` | Files in a folder, Quick Look, images and attachments |
| `projects` | Projects, a linked repository, task folders, the task note and its sections, the status |
| `versions` | Versions of a note, changes in a folder, restore, backup, the Trash and its 30 days |
| `agents` | AI access, `slate mcp` and its tools, the skill, question callouts, Ask Claude, the agent banner |
| `cli` | Every command with one example |
| `format` | The notes folder on disk: layout, the header of a note, `.slate/`, what other apps may do |
| `settings` | Each part of Settings |
| `updates` | The version, Check Now, Update Now, what an install does |
| `limits` | Particular behaviour in one list: sub-folders have no colour, the default folder cannot be deleted, a project cannot move into a folder, a daily note keeps its name, and the like |

The sources for the text are `docs/SPEC.md`, `docs/UX.md` sections 7 and 8, `docs/STORAGE-FORMAT.md`, `CHANGELOG.md` and the app itself. The guide says what the installed app does, not what is planned.

### 3.6 The skill

`Skills/slate/SKILL.md`, at most about 120 lines. Frontmatter: `name: slate` and a `description` of at most 1024 characters. No other field.

1. When to use it: the owner asks about Slate, or asks to change folders, notes or files in Slate.
2. Find the command: `slate`; when the shell does not find it, `~/.local/bin/slate`.
3. A question about Slate: `slate docs` for the topics, then `slate docs <topic>`. Answer from that text. When the guide does not say, say so.
4. Look before a change: `slate folder list --json`, `slate list --json`.
5. One to three changes: run the commands. When unsure, `--dry-run` first.
6. More than three items, or any reorganisation: write a plan file, run `slate plan check`, show the owner the result in a few lines, wait for a yes, run `slate plan apply`, say that `slate plan undo` puts it back.
7. Always ask before `folder delete`, `note trash` and `file trash`.
8. Never use `mv`, `rm` or a file write inside the notes folder for these things. Never write into `.slate/`.
9. Note text: the `slate mcp` tools when the agent has them; else `slate append` and `slate new`.
10. Plain words to the owner. No secrets in notes.

### 3.7 The install

`Scripts/install-skills.sh`, called at the end of `Scripts/install.sh`. All its folders come from variables with these defaults, so a test can run it over temporary folders:

| Variable | Default |
|---|---|
| `SLATE_SKILLS_SOURCE` | `<checkout>/Skills` |
| `SLATE_SKILLS_STORE` | `~/Library/Application Support/Slate/skills` |
| `SLATE_CLAUDE_SKILLS` | `~/.claude/skills` |
| `SLATE_COPILOT_SKILLS` | `~/.copilot/skills` |

Steps: copy the source to `<store>.new`, swap it with the store, then for each skill and each agent folder decide by this table.

| At `<agent folder>/<name>` | Action | Line printed |
|---|---|---|
| nothing | make the link to `<store>/<name>` | "Installed the skill <name> for <agent>." |
| a link to `<store>/<name>` | nothing | nothing |
| a link whose target ends in `/Skills/<name>` | replace the link | "The skill <name> now comes from the installed Slate. It pointed at <old target>." |
| a link to any other place | nothing | "Left <path> alone: it is a link to <target>." |
| a real folder or a file | nothing | "Left <path> alone: it was not made by Slate." |

- An agent folder is used only when its parent (`~/.claude`, `~/.copilot`) exists.
- Which skill goes where is a list in the script: `slate` for both agents, `slate-task` for Claude Code only, because it needs `slate mcp`.
- The script never deletes anything outside the store, and it always ends with exit code 0.
- The repository holds no name and no path of a person: the script uses only `$HOME` and the checkout it runs from.

---

## 4. Phase briefs

Estimates are AI time for one Opus thread, with the build and the tests.

### C0 seams (30 min, alone)

**Goal.** Later phases add files, not lines in shared files. Nothing changes for the user.

**Files.** `SlateCLI/SlateCommand.swift` (its sub-command list becomes `CommandGroups.all`), new `CommandGroups.swift` and one list per area: `CommandGroups+Notes.swift` (the commands of today), `+System.swift` (`mcp`, `version`), and empty `+Folders.swift`, `+Items.swift` (for `note`, `file`, `trash`), `+Plans.swift`, `+Guide.swift`. The same for the tools: `MCPToolCatalog.tools` becomes the sum of area lists (`MCPToolCatalog+Folders.swift`, `+Items.swift`, `+Plans.swift`, `+Guide.swift`, empty for now), and the `default` case of `MCPToolRunner.run` asks one function per area (`MCPToolRunner+FolderTools.swift` and so on), each returning nil for a tool that is not its own. `.claude/skills/slate-map/SKILL.md`: a row for this plan and ADR 0033. `CLAUDE.md`: this plan in the `docs/` row.

**Tests.** The existing suites pass unchanged. One new test: the tool names and the command names are the same as before (a fixed list).

**Documents.** `CHANGELOG.md` (one line under Changed), `docs/ARCHITECTURE.md` section 2 (the new files).

**Manual checks.** None.

**Done.** `slate --help` and the MCP tool list are the same as before; build and tests clean.

### C1 core and folders (4 to 5 h, thread 1)

**Goal.** The owner can ask an agent to make, rename, move, delete, colour and order folders, with a preview.

**Files.**
- Domain: `Models/VaultEdit.swift`, `VaultEditPlan.swift`, `VaultTree.swift`, `VaultEditPreview.swift`, `VaultEditReport.swift`, `SpaceIcon.swift`; `Policies/VaultEditPlanner.swift`; `UseCases/ApplyVaultEditsUseCase.swift`, `ReadVaultTreeUseCase.swift`, `SetSpaceLookUseCase.swift`, `ReorderSpaceUseCase.swift`, `MoveFileUseCase.swift`; `Assembly/UseCases.swift`; `AgentPermissions` (a check that takes a `VaultEdit`).
- The core knows every step kind of section 3.1 from the start, also the note and file steps, so `C4` adds no Domain code.
- Presentation: `VaultStore` (colour, icon, order through the new use cases), `FolderFilesStore.commitRename` (through `MoveFileUseCase`), `FolderIcon` (symbols from `SpaceIcon`), `PresentationAssembly` for the new dependencies.
- CLI: `CommandGroups+Folders.swift`, `FolderCommand.swift` and one file per sub-command, `EditOptions.swift` (`--dry-run`), `EditOutput.swift` (section 3.2), the shared folder and note lookup (moved out of `MCPToolRunner`).
- MCP: `MCPToolCatalog+Folders.swift`, `MCPToolRunner+FolderTools.swift`: `create_folder`, `delete_folder`, `set_folder_look`; `list_folders` gains `color`, `icon`, `position`, `project`, `default`; `move_folder` goes through the core and takes a top-level folder. `MCPToolRunner+Folders.swift` loses the old `moveFolder`.
- Mocks and spies for nothing new (no new port in this phase).

**Tests.** `VaultEditPlannerTests` (each step kind: runs, each refusal with its sentence, a later step sees an earlier one, name clashes without regard to case, protected folders, the default folder, a project); `ApplyVaultEditsUseCaseTests` over spies (order of calls, stop at the first failure, a version before and after, nothing written on a refused check, dry run writes nothing); `SetSpaceLookUseCaseTests`, `ReorderSpaceUseCaseTests`, `MoveFileUseCaseTests`; `FolderCommandsTests` over a temporary folder (each command, `--dry-run` leaves the disk as it was, `--json` shape, exit code on a refusal); `MCPToolTests` for the new tools and for `move_folder` with a top-level folder and with a folder agents may not change; `VaultStoreTests` and `FolderFilesStoreTests` stay green and gain one case: after `spacesChanged` the store shows a colour that was written to `spaces.json` from outside. (`ChangeCoalescerTests` already has the case that a change of `.slate/spaces.json` gives `.rescan`.)

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, `docs/ARCHITECTURE.md` (4.1, 4.4, 4.5, the CLI rows), ADR 0010 (the tool table), `STORAGE-FORMAT.md` 7.1 (the icon list and that the CLI writes `spaces.json` through the app's code), `AgentGuide` is not touched (it belongs to `C7`).

**Manual checks.** With Slate open: `slate folder color <folder> green` changes the colour in the sidebar within about a second; the same for `icon` and `order`. `slate folder new Work/Archive` shows the folder. `slate folder move` and `rename` on a folder that holds the open note: the note stays open. `slate folder delete` on a folder with notes and a file: the notes are in the parent, the file is in the macOS Trash. Change a colour in the app right after a colour change by the command: both stay. `--dry-run` on each: nothing changes.

**Done.** Every `slate folder` command works with `--dry-run` and `--json`; the three MCP tools and the wider `move_folder` work under AI access; the app uses the new use cases; build and tests clean.

### C2 skills install (1 to 1.5 h, thread 2)

**Goal.** An install puts the skills of `Skills/` in place for Claude Code and Copilot, and never harms what the owner made.

**Files.** New `Scripts/install-skills.sh` (section 3.7); `Scripts/install.sh` (one call after the app is copied, and the printed lines); new `Tests/SlateCLITests/InstallSkillsIntegrationTests.swift`; `CLAUDE.md` (the `Skills/` row, the Build & Run table); `.claude/skills/build-and-run/SKILL.md`. At this point `Skills/` holds only `slate-task`, so the list in the script names only it; `C7` adds `slate`.

**Tests.** `InstallSkillsIntegrationTests` runs the script with the four variables set to temporary folders: a fresh run makes the store and the links; a second run changes nothing and prints nothing; a real folder at the link place stays, with its line; a link to `…/Skills/<name>` is replaced, with its line; a link to another place stays; a missing agent parent folder means no link; a missing source folder prints one line and ends with 0; a skill removed from the source disappears from the store, and its link is left to the owner with a line.

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, ADR 0023 (one line: the install also installs the skills), `docs/PLAYBOOK.md` section 13 (the copy and link rule).

**Manual checks.** After Update Now or an install: `~/.claude/skills/slate-task` is a link into `~/Library/Application Support/Slate/skills/`, and the install log has the line that says where it pointed before. `slate-docs` in `~/.claude/skills` is as it was. A new Claude Code session still lists `slate-task`.

**Done.** The test passes; `install.sh` calls the script; a failure of the script cannot fail the install.

### C3 the guide and `slate docs` (3 h, thread 2)

**Goal.** The owner asks an agent about Slate and gets an answer from the guide of the installed version.

**Files.** Domain: `Guide/SlateGuide.swift` and 17 `Guide/SlateGuide+<Topic>.swift` files (section 3.5). CLI: `CommandGroups+Guide.swift`, `DocsCommand.swift`. MCP: `MCPToolCatalog+Guide.swift`, `MCPToolRunner+GuideTools.swift` (`slate_guide` with an optional `topic`). `.claude/skills/update-docs/SKILL.md` (the rule: a change the owner can see updates its topic), `.claude/skills/slate-map/SKILL.md` (a row for the guide), `Scripts/layer-exceptions.txt` only if the layer check needs it for the topic files.

**Tests.** `SlateGuideTests` (Domain): every topic has an id, a title, an index line and text; ids are unique; `look` names every `SpaceColor`; `format` names every known header key; no topic names a parked feature of `SPEC.md` 0.9 by its screen name. `DocsCommandTests` (CLI): the index lists every topic; a topic prints; an unknown topic names the topics that exist; `--json`; the topic `cli` names every command of `SlateCommand` (walk the sub-commands, skip hidden ones); the topic `agents` names every tool of `MCPToolCatalog`. `GuideKeysTests` (Presentation): every key of the built main menu is in the topic `keys`. When the menu cannot be built in a test, compare with `MenuNoteCommand` and the format commands, and write the rest as a known gap. After `C1` is on `main`: `look` also names every `SpaceIcon`.

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, `docs/ARCHITECTURE.md` (a short part on the guide and its tests), ADR 0010 (the tool table).

**Manual checks.** `slate docs` lists the topics; `slate docs keys` shows the keys of the installed app. The owner reads each topic once and marks wrong sentences: this is the one check no test can do.

**Done.** `slate docs` and `slate_guide` give all 17 topics; the tests above pass; `update-docs` has the rule. `C3` merges after `C1` and covers the folder commands and tools of `C1`.

### C4 notes, files and the Trash (2 to 2.5 h, thread 1, after C1)

**Goal.** The same for notes and files: move, rename, trash, restore, pin.

**Files.** CLI only: `CommandGroups+Items.swift`, `NoteCommand.swift`, `FileCommand.swift`, `TrashCommand.swift` and one file per sub-command; `MCPToolCatalog+Items.swift`, `MCPToolRunner+ItemTools.swift` (`move_file`, with rename through its `name` argument). The old tools `move_note`, `rename_note`, `trash_note`, `restore_note` and `trash_file` go through the core; their answers keep every key they have today (`createdFolder`, `removedFolder`, `changedLinks`). No Domain file: when the core lacks something, stop and ask, because `C5` works in the Domain at the same time.

**Tests.** `ItemCommandsTests` over a temporary folder (each command, `--dry-run`, `--json`, a note found by id, path, link and title, a title that two notes share is refused with both paths); `MCPToolTests` stay green for the old tools, and gain `move_file`.

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, ADR 0010 (the tool table).

**Manual checks.** With Slate open: `slate note move` on the open note with unsaved text: the text is kept and the note stays open. `slate note rename` changes the title in the list and the `[[links]]` in another note. `slate note trash`, then `slate note restore`. `slate file move` on a file that is shown in the list.

**Done.** Every `slate note`, `slate file` and `slate trash` command works; the old MCP tools give the same answers as before.

### C5 links follow a move (2 h, thread 2, after C1 and C3; the owner said yes to question 4)

**Goal.** A move or a rename breaks no link between notes.

**Files.** Domain: new `Policies/NoteLinkRewritePolicy.swift`; `MoveNoteUseCase`, `MoveFolderUseCase`, `RenameSpaceUseCase`, `RenameFolderUseCase`, `RenameNoteUseCase`; `VaultEditPlanner` and `VaultEditPreview` (the `linksChanged` list); `SlateGuide+Notes.swift`, `SlateGuide+Limits.swift`. Not `Assembly/UseCases.swift`: when a use case needs a new dependency, do it before `C6` starts or ask.

**What changes.** After a move of a note or a folder, and after a rename of a folder: in the moved notes, relative Markdown links to `.md` files get the new relative path; in every note that links to a moved note, `[[Folder/Name]]` and relative Markdown links get the new path. After a rename of a note: Markdown links to its file get the new file name. Links in code are not touched. A note that cannot be written is reported, and the move is not rolled back, as section 3.3 of the storage format says for a rename.

**Tests.** `NoteLinkRewritePolicyTests` (each link form, percent-encoded paths, code spans and fences, a link to a note of the same name in another folder is not touched); the use case tests gain cases for both directions; the planner test gains `linksChanged`; the byte-for-byte fixture test of the editor stays green.

**Documents.** ADR 0033 section 6 is the new ADR for this change of the storage format; `CHANGELOG.md`, `docs/STATUS.md`, `docs/STORAGE-FORMAT.md` 2.4 and 3.3, `docs/ARCHITECTURE.md` 4.4.

**Manual checks.** In the app: move a note that another note links to with `[Text](../Folder/Name.md)`; the link still opens it, and the file shows the new path. Rename a top-level folder; a `[[Folder/Name]]` link in another note follows. Performance: a move in a folder with many notes is not clearly slower than before.

**Done.** The four link cases of section 2.2 no longer break; the dry run lists the notes whose links change.

### C6 plans: check, apply, undo (2.5 to 3 h, thread 1, after C4 and C5)

**Goal.** A large reorganisation is one file, seen before it runs, and can be put back.

**Files.** Domain: `Codec/VaultEditPlanCodec.swift`, `Ports/AppliedPlanLog.swift`, `Models/AppliedPlan.swift`, `UseCases/UndoPlanUseCase.swift`, `ApplyVaultEditsUseCase` (the reverse steps, the log), `Assembly/Ports.swift`, `Assembly/UseCases.swift`. Data: `Files/FileAppliedPlanLog.swift`, `Assembly/Ports+Live.swift`. Mocks and spies for the new port. CLI: `CommandGroups+Plans.swift`, `PlanCommand.swift` and its three sub-commands; `MCPToolCatalog+Plans.swift`, `MCPToolRunner+PlanTools.swift` (`apply_plan` with `dryRun`, `undo_plan`). `SlateGuide+CLI.swift`, `SlateGuide+Folders.swift`.

**Tests.** `VaultEditPlanCodecTests` (both ways, an unknown step and a missing key give a sentence with the step number); `ApplyVaultEditsUseCaseTests` gain the reverse of each step kind; `UndoPlanUseCaseTests` (puts back, skips and reports a step whose item moved, the log keeps 20); `PlanCommandsTests` over a temporary folder: a plan of ten steps, `check` changes nothing, `apply`, then `undo` gives the first tree again; a plan with one bad step writes nothing; `apply_plan` under AI access refuses the whole plan when one step is outside the allowed folders. Time one plan of 200 moves over a folder from `Scripts/generate-vault.sh` and write the number into the report; when it is over about 30 s, run the index scan once at the end of a plan, not after each step.

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, `docs/ARCHITECTURE.md` (4.3, 4.5), ADR 0010 (the tool table).

**Manual checks.** With Slate open and a copy of real notes: ask an agent for a reorganisation of about 20 items; look at the result of the check; apply; the sidebar and the list follow without a restart; `slate plan undo` puts everything back. Versions of a moved note still show its history.

**Done.** `slate plan check`, `apply` and `undo` work from a file and from standard input; the MCP tools work; an undo of a plan gives the old tree.

### C7 the skill (1 to 1.5 h, thread 2, at the same time as C6, merges after it)

**Goal.** Claude Code and Copilot know when and how to use `slate`.

**Files.** New `Skills/slate/SKILL.md` (section 3.6); `Scripts/install-skills.sh` (the list gains `slate` for both agents); `Scripts/install.sh` (the printed lines, with how to register `slate mcp` in Copilot when the owner chose that in question 3); `SlateDomain/Policies/AgentGuide.swift` (the new commands, `slate docs`); `SlateGuide+Agents.swift`; new `Tests/SlateCLITests/SkillTextTests.swift`; `CLAUDE.md` (the `Skills/` row); `.claude/skills/slate-map/SKILL.md`.

**Tests.** `SkillTextTests` reads `Skills/slate/SKILL.md` from the repository: the frontmatter has only `name` and `description`, the name is `slate`, the description is at most 1024 characters, and every `slate …` command in the text parses with `SlateCommand.parseAsRoot`. `InstallSkillsIntegrationTests` gains the Copilot link of `slate` and no Copilot link of `slate-task`. `AgentGuideWriterTests` stay green.

**Documents.** `CHANGELOG.md`, `docs/STATUS.md`, ADR 0010 (layer 1: the guide block names the skill), `docs/ROADMAP.md` if it lists agent work.

**Manual checks.** After an install, in a new Claude Code session in any folder: "what keys does Slate have for lists?" is answered from `slate docs keys`; "make the folder Work green" runs `slate folder color`; "move my notes about travel into a new folder Travel" shows a plan, waits, applies, and `undo` works. The same three in Copilot CLI. In VS Code with Copilot: the skill `slate` is in the list of skills.

**Done.** Both agents list the skill after an install and pass the three requests; the skill names no command that does not exist.

### Later, only when the owner asks: C8 note text in the CLI

`slate note read`, `replace`, `section` and `edit` over the same Domain code as the MCP tools, for an agent that has no `slate mcp`. About 3 h. Not planned now (question 3).

---

## 5. Order and file owners

```
C0 ─┬─ thread 1: C1 ───────────── C4 ────── C6 ──────┐
    └─ thread 2: C2 ── C3 ─(C1 on main)─ C5 ── C7 ───┴─ done
```

| Wave | Thread 1 | Thread 2 | Merge order |
|---|---|---|---|
| 0 | `C0` | | |
| 1 | `C1` (4 to 5 h) | `C2` (1 to 1.5 h), then `C3` (3 h) | `C2`, `C1`, `C3` |
| 2 | `C4` (2 to 2.5 h) | `C5` (2 h) | any |
| 3 | `C6` (2.5 to 3 h) | `C7` (1 to 1.5 h) | `C6`, `C7` |

Work: about 17 to 19 h of AI time. With two threads: about 10 to 11 h from the start of `C0` to the last merge.

Who may change what while two phases run:

| Files | Wave 1 | Wave 2 | Wave 3 |
|---|---|---|---|
| `SlateDomain` models, policies, use cases, `Assembly/` | `C1` | `C5` (not `Assembly/`) | `C6` |
| `SlateDomain/Guide/` | `C3` | `C5`: `+Notes`, `+Limits` | `C6`: `+CLI`, `+Folders`; `C7`: `+Agents` |
| `SlateDomain/Policies/AgentGuide.swift` | nobody | nobody | `C7` |
| `SlateCLI` `…+Folders` files, the folder commands, the lookup helper | `C1` | | |
| `SlateCLI` `…+Guide` files, `DocsCommand` | `C3` | | |
| `SlateCLI` `…+Items` files, the old `MCPToolRunner+Write`, `+Files`, `+Folders` | `C1` (only `+Folders`) | `C4` | |
| `SlateCLI` `…+Plans` files | | | `C6` |
| `SlatePresentation` | `C1` | | |
| `SlateData`, `SlateMocks`, `SlateTestSupport` | | | `C6` |
| `Scripts/`, `Skills/`, `CLAUDE.md` | `C2` | | `C7` |
| `.claude/skills/` | `C3` (`update-docs`, `slate-map`), `C2` (`build-and-run`) | | `C7` (`slate-map`) |
| `docs/STORAGE-FORMAT.md` | `C1` (7.1) | `C5` (2.4, 3.3) | |
| `docs/ARCHITECTURE.md` | `C1` (section 4, CLI rows), `C3` (a new part) | `C5` (4.4) | `C6` (4.3, 4.5) |
| ADR 0010 tool table | `C1`, then `C3` after its merge of `main` | `C4` | `C6` |
| `CHANGELOG.md`, `docs/STATUS.md` | every phase, one block each (rule 5) | | |

The first useful state for the owner is after wave 1: folders, colours and the guide work from a terminal. The agents use them by themselves only after `C7`.

---

## 6. Risks

| Risk | What the plan does |
|---|---|
| A wrong move of many items | The check before the run, the owner's yes in the skill, a version before and after, `slate plan undo` |
| Something is lost | No command deletes for good. Notes go to the Slate Trash. A deleted folder gives its notes to the parent. Files go to the macOS Trash, and the check says that undo does not bring them back |
| The app and the command write `spaces.json` at the same moment, and one change is lost | The new use cases read the file fresh, change one entry and save; the app uses them too (`C1`). A manual check does both within a second |
| A note is open with unsaved text while the command moves it | The app finds a moved file again by its id on a rescan (`ARCHITECTURE.md` 7.2). Manual check in `C4`. If text can be lost, `C4` reports it as a gap and the skill says: save first |
| Links break after a move | Today: `[[Name]]` links are safe, the other forms break (section 2.2). Until `C5`, the check lists nothing about links, and the guide topic `limits` says which links break. After `C5` they follow |
| A plan is slow on a big notes folder, because each folder move scans the index | `C6` measures 200 moves and, if needed, scans once at the end |
| Versions are off | The answer says `"versions": "off"`. Undo still works for a plan. The skill tells the owner |
| An agent ignores the skill and uses `mv` | The notes folder guide (`AgentGuide`) says the same rule in `C7`. The watcher still picks the change up; the header and links are then the agent's risk, as today |
| AI access does not limit the CLI | Question 1. Until the owner says otherwise, the CLI is not limited, as ADR 0010 says |
| The guide says something that is not true | Tests catch missing commands, tools, colours, icons and keys. The owner reads each topic once (`C3`). `update-docs` has the rule |
| The skill and the command have different versions | The skills are copied at the end of the install that built the command (ADR 0033 point 9) |
| The install harms a skill the owner made | The table of section 3.7: only a missing path or a link into a Slate `Skills/` folder is ever changed; a test covers each row |
| The two index writers (the app and the command) | As today with `slate mcp`: SQLite in WAL mode with a 2 s busy timeout; the app scans again after the watcher event |
| A Debug build of the app | The command and `slate mcp` keep the settings of the installed Slate (`local.slate.app`); nothing in this plan changes that |

---

## 7. Copilot: what is verified

Checked on 2026-12-06 with GitHub Copilot CLI 1.0.112.

| Statement | State | How |
|---|---|---|
| Copilot CLI reads personal skills from `~/.copilot/skills/` and `~/.agents/skills/` | verified | `copilot skill --help`; the GitHub pages "About agent skills" and "Create skills" for Copilot CLI |
| Copilot CLI does not read `~/.claude/skills/` as a personal folder (only `.claude/skills/` of a project) | verified | the same help and pages |
| Copilot CLI lists a skill whose folder in `~/.copilot/skills/` is a link | verified | a test in a temporary home folder: `copilot skill list --json` gave the linked skill with the source `personal-copilot` |
| Copilot in VS Code reads personal skills from `~/.copilot/skills/` | verified in the documents only | the VS Code page "Agent skills reference" |
| VS Code follows a link there | not verified | manual check in `C7` |
| The format: `name` (1 to 64 characters, lower-case letters, digits and hyphens, equal to the folder name) and `description` (1 to 1024 characters) are required; other files in the folder are allowed | verified | agentskills.io specification; the Copilot and VS Code pages say the same |
| Copilot ignores frontmatter fields it does not know | not stated anywhere | the skill uses only `name` and `description` |
| Claude Code lists a skill whose folder in `~/.claude/skills/` is a link | verified | `slate-task` is such a link today and is listed |
| In a real Copilot session the model loads the skill and can run `slate` from its shell | not verified | manual check in `C7`; the skill names `~/.local/bin/slate` as the second way |
| `slate mcp` in Copilot | not set up | Copilot keeps its servers in `~/.copilot/mcp-config.json`; the plan does not write there (question 3) |

If VS Code does not follow a link, `C7` reports it, and the fix is a copy with a marker file in place of the link for that one folder; the "never touch what Slate did not make" rule then reads the marker.

---

## 8. Questions for the owner

The owner answered all four on 2026-12-06, each with A: the CLI does not follow AI access; `slate-docs` stays as it is and the install never touches it; the install prints how to add `slate mcp` to Copilot and the owner does it by hand; links follow a move, so `C5` is built.

1. **Do the new CLI commands follow AI access?** Before `C1`.
   - A (recommended): no. The CLI stays the owner's own tool, as ADR 0010 says. An agent with a shell can already use `mv`; the commands are the safer way. `slate mcp` keeps its limits.
   - B: yes. The changing commands read `.slate/agents.json` as `slate mcp` does. A reorganisation then works only in the folders ticked in Settings → General → AI access, and the owner's own scripts are limited too.
2. **`slate-docs` in `~/.claude/skills`.** Before `C2`.
   - A (recommended): leave it. It is the owner's own folder about the owner's way of work, not about Slate. The install never touches it.
   - B: move it into this repository as `Skills/slate-docs`. It must first lose every name of a team, a tool account or a process that the anonymous rule (ADR 0006) does not allow.
3. **Note text for Copilot.** Before `C7`.
   - A (recommended): the install prints how to add `slate mcp` to Copilot; the owner does it once by hand. The skill says: text changes need `slate mcp`.
   - B: phase `C8`, text commands in the CLI (about 3 h).
   - C (not recommended): the install writes into `~/.copilot/mcp-config.json`. It is the owner's settings file.
4. **Links follow a move (`C5`).** Before wave 2.
   - A (recommended): build it. It changes what Slate may rewrite in a note (`STORAGE-FORMAT.md` 2.4).
   - B: do not rewrite; the check only lists the links that will break.
