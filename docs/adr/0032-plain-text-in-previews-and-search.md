# ADR 0032: Plain text in previews and search excerpts

Status: accepted, 2026-12-06. Amends `STORAGE-FORMAT.md` section 9. Closes `LIST-18` and `DOC-10` of `docs/ui-redesign-plan.md` (phase `P13`, the owner's answer 16 of ADR 0031).

## Context

ADR 0008 says the editor shows no Markdown marks. The preview of a note card and the excerpt of a search result still showed them. The preview removed most marks line by line but missed callouts (`[!NOTE]`), table pipes and divider rows, embeds, footnotes and some HTML tags, and it joined every line with a space, so a heading ran into the next line. The excerpt came from `snippet()` over the raw Markdown in `notes_fts.body`: `#`, `**`, `[[ ]]`, link addresses and table pipes all showed. A phrase search did not find text that has a mark between its words (`"bold text"` in `**bold** text`).

## Decision

1. One Domain policy, `PreviewPolicy`, makes the plain text of a note body. It walks the lines (`MarkdownText.walkLines`, the same fence rule as the prose lines), puts each line in a block and removes the marks:
   - block marks: headings, quotes, callout heads (`> [!TYPE]` keeps its title), list and task marks, rules, table pipes and divider rows;
   - inline marks: emphasis, strong, strike, highlight (`==`, `<mark>`, `<span>`), inline code backticks, link addresses (`[text](url)` keeps the text), wikilinks (the label, else the target, as the editor shows them), images and embeds, footnote marks, autolink brackets, `<br>`; escaped marks (`\*`) stay as the character.
   - A block is a paragraph (its lines joined by a space), a heading, a list item (with its next lines), a table row, a callout head or a code block. A blank line, a heading, a rule, a list item, a table row and the start or end of a quote or a code block start a new block.
2. The preview (`notes.preview`) is the blocks without code, joined by ` · `, cut to 200 characters. A cut never ends on the separator.
3. `notes_fts.body` stores the search text: every block, code included, one block per line. The index searches and makes excerpts from this text, so a search finds what the user sees, and a phrase across a mark is found.
4. An excerpt is one line: `SearchMatchPolicy.oneLine` joins the lines of a snippet with ` · ` and drops empty ones. The same holds for the excerpt of a file. A note found by its title has the start of its text as the excerpt (the snippet of a body with no match).
5. `schema_version` is 5. An index file of version 4 is deleted and built again at the next launch.
6. `PreviewPolicy.plainText(of:)` still takes one line and removes its line marks too; `TitlePolicy` uses it for a title made from the body.

The plain text is made while a note is indexed, off the main thread; a row only reads the stored preview.

## Consequences

- No Markdown mark shows in a note card or a search result.
- A link address (`https://…` inside `[text](url)`) and the target of a wikilink with a label are no longer found by search; the text of the link is. A bare address in the text is still found. Notes that link to a note are still found through the `links` table (Links here, `list_backlinks`).
- A search for a callout type (`NOTE`) or for a mark (`**`) finds nothing.
- The first launch after the update reads every note again to build the index.
- Over 10,000 generated notes (debug build, `IndexPerformanceTests`) a full scan took 10.9 to 11.5 s and a two-word search 43 to 44 ms median; on the start commit 11.0 to 12.8 s and 44 to 45 ms. A line without a mark character skips the regular expressions.
- The mocks (`MockSearchIndex`, `SpySearchIndex`) search the body they are given; only the live builder stores the plain text.
