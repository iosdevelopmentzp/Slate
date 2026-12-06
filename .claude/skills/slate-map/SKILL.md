---
name: slate-map
description: "Map of the Slate repository: which document to read and which folder to open for a topic before you change it. Covers the docs, the modules, the editor (TextKit 2, Markdown reader and writer, tables, links, paste), the stores and views, the notes folder format, versions and history, search, the slate CLI and slate mcp, scripts, tests and the other skills. Load it at the start of any task in this repository, when you do not know where something lives, or before you add a new feature."
---

# Slate map

This skill says where to look. It does not repeat the rules: the documents and the code are the source. When this map and the code disagree, trust the code and fix the map in the same session.

## 1. Read first

| Question | Read |
|---|---|
| What is real now, what is open, the numbered decisions | `docs/STATUS.md` (Stage, Decisions, Known gaps, Manual checks) |
| What the app should do, feature IDs | `docs/SPEC.md` (section 0.9 is the v1 scope) |
| Order of the work, parked ideas | `docs/ROADMAP.md` (M8 and "Future ideas") |
| Modules, types, data flows | `docs/ARCHITECTURE.md` (section 2 is the folder map, section 6 the editor) |
| File format of the notes folder | `docs/STORAGE-FORMAT.md` (section 11 is the editor's Markdown subset) |
| Look, words on screen, keys | `docs/UX.md` revision 3 (section 2 layout, 3 tokens, 4 components, 7 words, 8 keyboard) |
| The UI of ADR 0031: concept, the phases that built it, audit findings, picture scenes | ADR 0031, `docs/ui-redesign-plan.md` (done) |
| One CLI and one skill for agents: folder, note and file commands, plans, `slate docs`, the skill install; phases `C0` to `C7` and who owns which file | ADR 0033, `docs/cli-skill-plan.md` |
| Problems already solved | `docs/PLAYBOOK.md`, one section per topic |
| Why something is the way it is | `docs/adr/` (one file per decision) |
| What changed recently | `CHANGELOG.md` under `[Unreleased]`, then `git log --oneline -20` |
| Rules for code | `CLAUDE.md`, then `.claude/rules/` (`layers.md`, `domain.md`, `data.md`, `presentation.md`, `testing.md`) |

## 2. Where the code is

All code is in `Packages/SlateKit/Sources/`. Tests mirror it in `Packages/SlateKit/Tests/<Module>Tests/`.

| Topic | Folder |
|---|---|
| Models, ports, use cases, policies | `SlateDomain/` (`Models/`, `Ports/`, `UseCases/`, `Policies/`, `Codec/`) |
| Files on disk, index, watcher, git history | `SlateData/` (`Files/`, `Index/`, `Watch/`, `History/`, `Git/`, `Assembly/Ports+Live.swift`) |
| Editor: text view, commands, hover cards, menus | `SlateEditor/Core/` (`RichTextController+<Concern>.swift`) |
| Markdown to rich text and back | `SlateEditor/Markdown/` (`MarkdownReader`, `MarkdownWriter`, `InlineReader`, `InlineWriter`) |
| Copy for Jira and Slack (Markdown to wiki markup and Slack text) | `SlateEditor/Markdown/Export/` |
| Mermaid diagrams in code blocks | `SlateEditor/Diagrams/`, `Core/RichTextController+Diagrams.swift`, ADR 0024 |
| Look of blocks (quote bar, code, lists, callouts) | `SlateEditor/Styling/` (`RichTextStyler`, `RichLayoutFragment`, `CalloutBand`); the numbers of the editor's own controls in `SlateEditor/EditorMetrics.swift` and `EditorColors.swift` |
| Lists inside quotes, first number of a list | `BlockAttributes.isQuoted`, `firstNumber`; `MarkdownReader` (`quotedItem`), `MarkdownWriter.quoteText`, ADR 0025 |
| Attributes of the rich text | `SlateEditor/Model/` (`RichText`, `BlockKind`, `InlineStyle`) |
| Paste, copy, the pasteboard | `SlateEditor/Paste/` (the only editor folder that may use `NSPasteboard`) |
| Tables | `SlateEditor/Tables/` |
| Code colours | `SlateEditor/Highlighting/` |
| Note screen: page toolbar buttons, title, meta line, format bar and its fold rule, banners, saved state, Full Width | `SlatePresentation/Features/Editor/` (`EditorView`, `EditorPage`, `EditorToolbarForm`, `FormatBarFold`, `EditorBannerPolicy`) |
| Notes list, Back and Forward | `SlatePresentation/Features/NoteList/`, `Shared/Navigator.swift`, `Shared/NavigationHistory.swift` |
| The folders of the open note over the title, Show in Folder (`⌥⌘R`) | `SlatePresentation/Features/Location/`, `VaultStore.reveal`, `Navigator.reveal` |
| Folders, sidebar, menus, window | `SlatePresentation/Features/Vault/` (rows: `VaultStore.folderRows`, `FolderTreeMapper`, `FolderTreeItem`), `Shell/` (`SidebarView`, `SidebarFoot`, `SidebarOpenFolder` for the dot of the open note, `MainMenuBuilder`, `MenuTarget`, `MainMenuKeeper`, `AppWindows`) |
| Versions and folder changes | `SlatePresentation/Features/History/`, `SlateData/History/` |
| Search | `SlatePresentation/Features/Search/`, `SlateData/Index/` |
| Ask Claude (prompts, the answer card, `claude -p`) | `SlatePresentation/Features/Assistant/`, `SlateData/Assistant/`, `AssistantPromptPolicy`, ADR 0027 |
| `slate mcp` relay (restart after an install) | `SlateCLI/MCPRelay.swift`, `ProcessMCPWorker`, `LineReader`, STATUS decision 215 |
| Log archive of task notes | `TaskLogArchivePolicy`, `ArchiveTaskLogUseCase`, ADR 0021 amendment |
| App updates (check, Update Now, progress) | `SlatePresentation/Features/Update/`, `SlateData/Update/`, `Scripts/update.sh`, ADR 0023 |
| Settings | `SlatePresentation/Features/Settings/` |
| Tokens, shared SwiftUI blocks, formatters, hints | `SlateUI/` (`Tokens/`, `Blocks/`, `Formatters/`, `Hint/`) |
| Pictures of every screen (scenes, the sample notes folder) | `Scripts/ui-shots.sh`, `Scripts/ui-scenes/`, `Scripts/ui-vault.sh`, `PLAYBOOK.md` section 15 |
| The look rules of the layer check | `Scripts/check-layers.sh` (`look_rules`), `Scripts/layer-exceptions.txt` |
| Building the object graph | `SlatePresentation/Shared/PresentationAssembly.swift`, `SlateComposition/` |
| `slate` CLI and `slate mcp` tools | `SlateCLI/` (`CommandGroups+<Area>` lists the commands, `MCPToolCatalog+<Area>` lists the tools, `MCPToolRunner+<Area>` runs them) |
| The guide agents read in the notes folder | `SlateDomain` `AgentGuide` (written into the notes folder `CLAUDE.md` and `AGENTS.md`; `AgentGuideTextTests` parses its commands and checks it names every tool) |
| The skills for agents that the install puts in place | `Skills/slate/` (Claude Code and Copilot), `Skills/slate-task/` (Claude Code), `Scripts/install-skills.sh` (which skill goes to which agent), `SkillTextTests`, `InstallSkillsIntegrationTests` |
| The guide for the owner, `slate docs` and the MCP tool `slate_guide` (17 topics; keys, commands, tools, colours and header keys are checked by tests) | `SlateDomain/Guide/` (`SlateGuide`, one `SlateGuide+<Topic>.swift` per topic), `SlateCLI/DocsCommand.swift`, `MCPToolRunner+GuideTools.swift`, `ARCHITECTURE.md` 4.6 |
| Spies and test helpers | `SlateTestSupport/` |

To find a symbol, use the tokensave tools when the project has an index, or `grep -rn` over `Packages/SlateKit/Sources`.

## 3. Which skill next

| Task | Skill |
|---|---|
| Build, test, install, fix a build error | `build-and-run` |
| Write or fix a test | `testing` |
| A new screen or feature end to end | `add-feature` |
| Logic that belongs in Domain, two stores that must talk | `add-use-case` |
| A SwiftUI view, shared components | `ui-components` |
| Window, menu bar item, hot keys | `panel-window` |
| End of a session: changelog, status, docs | `update-docs` |
| Task documentation in Slate from another repository | `Skills/slate-task/` |
| How agents use the `slate` command for folders, notes, files and questions about Slate | `Skills/slate/` |

The skills `add-feature`, `add-use-case`, `build-and-run` and `testing` were copied from DevHub; some examples still name DevHub features. Read them as patterns. `ui-components` and `panel-window` match Slate.

## 4. Checks before a commit

- `Scripts/build.sh` prints `layers: ok`, `deps: ok` and the app path.
- `Scripts/test.sh` prints one passing line (`--skip integration` for a quick run, `--filter <Suite>` for one suite).
- `CHANGELOG.md` has a line under `[Unreleased]`. `docs/STATUS.md` has a decision when a choice was made, and a manual check when the change needs a person to look at it.
- A new agent-visible feature: a tool in `MCPToolCatalog` when agents need it, and a line in `AgentGuide`.
- A change the owner can see: its topic in `SlateDomain/Guide/` (`update-docs` section 5).

## 5. Keep this map current

Update this file in the same commit when you add a module folder, a document, a skill, or move a topic to a new place. `update-docs` checks it at the end of a session.
