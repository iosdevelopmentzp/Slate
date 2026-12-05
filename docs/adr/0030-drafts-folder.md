# ADR 0030: Quick notes go to a Drafts folder

Status: accepted, 2026-12-05. Amends ADR 0007 (one folder `Notes` in a new vault), `STORAGE-FORMAT.md` sections 1, 7.1 and 7.6, and `STATUS.md` decisions 17 and 64.

## Context

A new notes folder had one folder, `Notes`. Quick notes (`⌃⌥Space`), the welcome note and the archive all went there, and agents could write there by default. So `Notes` was two things at once: the place for notes that have no folder yet, and an ordinary folder for notes. The owner wants notes without a folder to have their own place, and `Notes` to be an ordinary folder.

## Decision

1. The default folder is `Drafts` (`SpacesConfig.defaultSpace`), with the icon `square.and.pencil`. A new notes folder gets `Drafts/` with the welcome note, and `.slate/spaces.json` with `Drafts` as the only folder, as `captureSpace` and as `archiveSpace`, and `"version": 2`.
2. In a new notes folder agents may write to `Drafts` when `.slate/agents.json` is missing.
3. `Drafts` is an ordinary folder: it moves in the list like any other folder and its icon and colour can change. It is made at the top; there is no pin and no new rule for order. As the quick note folder, it cannot be deleted or moved into another folder (`DeleteSpaceUseCase`, `MoveFolderUseCase`), as before for `Notes`.
4. An existing notes folder is moved once, when Slate opens it (`FileVaultConfigRepository.ensureDefaults`, rule `DraftsMigrationPolicy`). When quick notes go to `Notes` and there is no `Drafts` yet:
   - an empty `Drafts/` is made and added at the top of the list;
   - quick notes go to `Drafts`;
   - an archive in `Notes` moves to `Drafts` too;
   - when `.slate/agents.json` is missing, it is written with `"writableFolders": ["Notes"]`, so agents keep the folder they could write to before.
   When quick notes go to `Inbox` or any other folder, nothing changes. Either way `spaces.json` then gets `"version": 2`, and the move does not run again.
5. A `spaces.json` without `captureSpace` (or `archiveSpace`) still means `Notes`, because older notes folders have no `Drafts`.
6. No note moves. The notes in `Notes` stay where they are.

## Consequences

- Quick notes land in `Drafts` in every notes folder that used `Notes` for them, also when the owner later makes a folder named `Drafts` by hand: then the move does not run, and quick notes stay in `Notes`.
- `Notes` can now be deleted or moved like any other folder.
- A tool that reads `spaces.json` sees `"version": 2`. The keys did not change; only the default folder did.
