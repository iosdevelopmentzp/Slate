---
name: slate
description: Work with Slate, the owner's macOS notes app, through the slate command. Use it when the owner asks about Slate itself (what it can do, its keys, its settings, why it behaves in some way), or asks to change folders, notes or files in Slate - make, rename, move or delete folders, set a folder colour, icon or order, move, rename, pin, trash or restore notes, move, rename or trash files, or reorganise the notes folder. Answer questions about Slate from slate docs, never from memory. Change the notes folder only with slate commands, never with mv, rm or a file write.
---

# Slate

Slate is the owner's notes app for macOS. The notes are Markdown files in folders inside one notes folder. Slate keeps a search index and settings in `.slate/` of that folder. The `slate` command does every change the way the app does it: it keeps the header of each note, the file names, the links between notes, the colours and the order of folders, and the search index. A running Slate shows the change within about a second.

## 1. Find the command

Run `slate version`. When the shell does not find `slate`, use `~/.local/bin/slate` in every command below. When neither works, tell the owner that Slate must be installed first, and stop.

Every command has `--help`, `--json` for JSON output, and `--vault <folder>` for another notes folder. Use `--json` when you read the answer yourself.

## 2. A question about Slate

1. Run `slate docs` for the list of topics.
2. Run `slate docs keys` (or another topic) for the topic that fits the question. Read more than one topic when the question needs it. `slate docs limits` lists the particular behaviour.
3. Answer from that text, in a few plain sentences. Name the key, the menu or the setting exactly as the guide does.
4. When the guide does not say, tell the owner that the guide does not say. Do not guess, and do not answer from what you know about other notes apps.

The guide comes from the installed Slate, so it is always the version the owner has.

## 3. Look before a change

- `slate folder list --json`: every folder with its path, colour, icon, place in the sidebar, number of notes, and whether it is a project or the default folder.
- `slate list --json`: the notes, newest first. `slate list --space Work --json` for one folder.
- `slate search "travel" --json`: notes by words in the title or the text.
- `slate trash list --json`: the notes in the Slate Trash.

A folder is a path inside the notes folder (`Work/Clients`), an absolute path, or a `slate://folder` link. A note is its id, its path, its `slate://` link or its exact title. A file is its path inside the notes folder.

## 4. The commands that change things

Folders:

- `slate folder new Work/Archive`: make a folder; a missing parent is made too.
- `slate folder rename Work/Clients Customers`: rename a folder.
- `slate folder move Old --into Work/Archive`, or `slate folder move Work/Old --top`: move a folder.
- `slate folder delete Work/Old`: delete a folder. Its notes move to the parent folder, or to the default folder; its other files go to the macOS Trash.
- `slate folder color Work green`: the colour of a top-level folder. `slate docs look` lists the eight colours.
- `slate folder icon Work Star`: the icon of a top-level folder, by its name or its symbol. `slate docs look` lists the 16 icons.
- `slate folder order Work --first`: the place in the sidebar, also `--last`, `--before <folder>` or `--after <folder>`.

Notes and files:

- `slate note move "Groceries" --to Work`: move a note into a folder that exists.
- `slate note rename "Groceries" "Shopping"`: a new title; the file name and the links in other notes follow.
- `slate note pin "Groceries"`, and `slate note pin "Groceries" --off` to unpin.
- `slate note trash "Groceries"`: move a note to the Slate Trash, where it stays 30 days.
- `slate note restore Drafts/Groceries.md`: bring a note back, by the path it had.
- `slate file move Work/report.pdf --to Work/Archive`, `slate file rename Work/report.pdf summary`, `slate file trash Work/old.log`: files that are not notes. A trashed file goes to the macOS Trash.

Every one of these commands takes `--dry-run`: it changes nothing and says what would happen. A refused change prints one sentence, changes nothing and ends with exit code 1. Tell the owner that sentence; do not try to get around it. Every change answers with an `undo` id, and `slate plan undo` puts back the last change.

Only top-level folders have a colour and an icon. The default folder cannot be deleted or moved into a folder, and a project cannot be moved into a folder. `slate docs limits` has the rest.

## 5. How to make a change

1. Look first (section 3), so that you use paths and titles that exist.
2. One to three changes: run the commands. When you are not sure what a command will do, run it with `--dry-run` first.
3. More than three items, or a reorganisation of folders: make one plan, and do not start at once.
   - Write the steps into a plan file outside the notes folder, like `/tmp/slate-plan.json`: `{"version": 1, "steps": [{"do": "note.move", "note": "Drafts/Idea.md", "to": "Work"}]}`. `slate docs cli` lists every step and its keys.
   - Run `slate plan check /tmp/slate-plan.json --json`. When a step is refused, fix the plan and check it again. Nothing changes during a check.
   - Show the owner the result in a few lines: what moves where, what is made, what is renamed, and every warning, like files that undo cannot bring back.
   - Wait for a clear yes. Then run `slate plan apply /tmp/slate-plan.json --json`. When one step is refused, nothing runs.
   - Tell the owner that `slate plan undo` puts it all back, and give the `undo` id from the answer, like `slate plan undo 20261206-101502`.
   - When a step fails on disk, the run stops: tell the owner which steps ran and which did not.
4. Always ask the owner before `slate folder delete`, `slate note trash` and `slate file trash`, even for one item. Name the folder, the note or the file in the question.
5. After the change, say in one or two lines what changed. When the answer says `"versions": "off"`, tell the owner that Slate kept no version, because versions are off in Settings.

## 6. Never

- Never use `mv`, `cp`, `rm` or a file write to move, rename or delete notes, files or folders inside the notes folder. The links, the header and the search index would break.
- Never write into `.slate/` or `.trash/`. The colours, the icons and the order of folders live in `.slate/spaces.json`: change them with `slate folder color`, `slate folder icon` and `slate folder order`.
- Never store passwords, tokens or other secrets in notes.

## 7. The text of a note

These commands change where things are, not the text inside a note.

- When you have the `slate` MCP tools (`read_note`, `replace_in_note`, `update_section`, `append_to_note` and the others), use them for the text.
- Without them, `slate new "Groceries" --space Drafts --body "Milk"` makes a note and `slate append "Eggs" --path "Drafts/Groceries.md" --section "To buy"` adds text under a heading.
- For any other change of the text, tell the owner that it needs the `slate mcp` server. `slate docs agents` says how to add it to Claude Code and to Copilot.

## 8. Talk to the owner

Use plain, short words. Say "folder", "note" and "file", as Slate does. Do not show JSON to the owner unless they ask for it.
