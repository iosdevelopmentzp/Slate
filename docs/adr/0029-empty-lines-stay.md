# ADR 0029: Empty lines in a note stay

Status: accepted, 2026-12-04. Amends `STORAGE-FORMAT.md` section 11 and `STATUS.md` decision 85.

## Context

On save the editor dropped every empty paragraph and wrote one blank line between blocks (decision 85). When the note was read again, the reader skipped all blank lines between blocks. So the empty lines that the owner added to make space between parts of a note were gone the next time the note was opened. Files from other tools with several blank lines in a row lost them too. The owner wants to add space between blocks and keep it.

## Decision

1. Each empty paragraph between two blocks adds one more blank line to the file. One empty paragraph between `a` and `b` is written as `a`, two blank lines, `b`.
2. The reader turns N blank lines in a row between two blocks into N - 1 empty paragraphs. One blank line stays the normal block separator.
3. Empty paragraphs at the start and at the end of a note are still dropped, and so are blank lines there in the file.
4. Only an empty paragraph outside a list and outside a quote counts. Empty list items are still dropped. An empty paragraph between two items of the same list, or inside a quote, is dropped as before, so a list or a quote is not cut in two.
5. A block range that ends in blank lines (`swift-markdown` counts the blank lines after a list as part of it) is cut at its last line with text, so those lines count as space after the block.

## Consequences

- An empty line typed between blocks is still there after the note is opened again.
- A file from another tool with two or more blank lines between blocks now shows empty lines in Slate, as in the file. Markdown viewers (GitHub, GitLab, Obsidian reading view) show one gap, as before.
- The parsed Markdown does not change: extra blank lines between blocks have no meaning in CommonMark.
- An agent that adds text at the end of a section still trims the blank lines at the end of that section (`STORAGE-FORMAT.md` section 4).
