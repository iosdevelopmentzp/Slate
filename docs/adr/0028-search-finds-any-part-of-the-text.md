# ADR 0028: Search finds any part of the text

Status: accepted, 2026-11-29. Amends `STORAGE-FORMAT.md` section 9 and `SPEC.md` 6.1.

## Context

The search index split the text into words (`unicode61 tokenchars '_-'`), and a search word matched only the start of a word. So `BACK-7929` was one word, `back-7929`, and a search for `7929` found nothing, also when the note had `BACK-7929` many times, in plain text or as the text of a link in a table. `deletion` did not find `account_deletion`, and `792` could never find `BACK-7929`. The owner wants search to work on the text, not on words: a search shows every note that has the typed text anywhere, also in the middle of a word.

## Decision

1. The tokenizer of `notes_fts` and `files_fts` is `trigram remove_diacritics 1`. It is not case sensitive and ignores diacritics, like before.
2. Each search word and each quoted phrase of three or more characters becomes `"text"` in the `MATCH` string (quotes doubled inside, no `*`). With the trigram tokenizer that is a match of the text anywhere.
3. A word of one or two characters cannot use the trigram index. It becomes `LIKE '%text%' ESCAPE '\'` on the FTS columns (`%`, `_` and `\` escaped). With no longer word in the query, results are ordered like a filter search (pinned first, then `updated`), and the excerpt comes from the body around the first match.
4. `-word` excludes notes that have the text anywhere, by the same two rules.
5. The highlight in the results (`SearchHighlightPolicy`) and the search in memory (`SearchMatchPolicy`) match anywhere too. The editor already did.
6. The snippet is `snippet(…, 64)`: the trigram tokenizer counts three-character tokens, so 64 tokens give about the old length.
7. `schema_version` is 4. An index file of version 3 is deleted and built again at the next launch.

## Consequences

- A search for `7929`, `792`, `29` or `eletio` finds `BACK-7929` and `account_deletion`.
- A short search finds more notes than before. A one-character search finds most notes.
- The index file is larger. Over 10,000 generated notes (debug build) a full scan took 9.9 s and a two-word search 43 ms median (before: 11 s and 28 ms).
- The first launch after the update reads every note again to build the index.
- `LIKE` on one or two characters is case sensitive outside ASCII (`аб` does not find `АБ`).
