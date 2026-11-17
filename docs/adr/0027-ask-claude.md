# ADR 0027: Ask Claude about a note

Status: accepted, 2026-11-17. Brings back G6 from the parked list of `SPEC.md` 0.9 (ADR 0007).

## Context

The owner works with Claude Code every day and keeps task notes in Slate. To get a summary, the open items or a standup update from a note, the owner copied the note into a terminal. G6 asked for this inside Slate, through the local `claude` command, with no API key in the app.

## Decision

1. The sparkles button next to the note title has three built-in prompts (Summarize, Open Items, Standup Update), the owner's own prompts, and Ask a Question….
2. An own prompt is a Markdown file in `.slate/prompts/` of the notes folder. The file name is the title in the menu; the text is the instruction. The format of the notes does not change.
3. Slate runs `claude -p --output-format text --no-session-persistence --tools "" --strict-mcp-config` in a temporary folder and sends the instruction and the note text through standard input. Claude gets no tools and no MCP servers: it reads the note and answers, it does not change anything. The note text does not go into the Activity log.
4. The answer shows in a card under the title with Insert, Copy and Close. Insert puts the answer into the note at the caret. The note changes only then. Stop ends the run; opening another note closes the card.
5. Slate looks for `claude` in `~/.local/bin`, `~/.claude/local`, `/opt/homebrew/bin`, `/usr/local/bin` and the app's `PATH`. When it is missing, the card says to install Claude Code.

## Consequences

- An answer takes several seconds and uses the owner's Claude plan.
- The note goes to Claude only when the owner picks a prompt.
- Claude does not edit the note itself. An agent that should change notes works through `slate mcp` (ADR 0010).
