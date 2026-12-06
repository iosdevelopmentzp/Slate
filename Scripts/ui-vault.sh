#!/bin/zsh
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "usage: Scripts/ui-vault.sh <folder>" >&2
    echo "Writes the sample notes folder for the UI pictures (Scripts/ui-shots.sh). The folder must not exist yet." >&2
    exit 1
fi

FOLDER="${1:A}"
if [ -e "$FOLDER" ]; then
    echo "error: $FOLDER exists. Remove it first, or give a new folder." >&2
    exit 1
fi
case "$FOLDER" in
    "$HOME/Documents/Slate"|"$HOME/Documents/Slate/"*|*/Documents/Slate|*/Documents/Slate/*)
        echo "error: $FOLDER looks like a real notes folder." >&2
        exit 1
        ;;
esac
PARENT="${FOLDER:h}"
while [ "$PARENT" != "/" ]; do
    if [ -d "$PARENT/.slate" ]; then
        echo "error: $FOLDER is inside the notes folder $PARENT." >&2
        exit 1
    fi
    PARENT="${PARENT:h}"
done

mkdir -p "$FOLDER/.slate" "$FOLDER/_attachments" "$FOLDER/.trash/Notes"
for space in Drafts Notes Ideas Work Reading Empty Archive MyApp; do mkdir -p "$FOLDER/$space"; done
mkdir -p "$FOLDER/Work/Meetings/Weekly" "$FOLDER/Work/Research"
mkdir -p "$FOLDER/MyApp/ABC-123 Fix login" "$FOLDER/MyApp/ABC-140 Dark mode" "$FOLDER/MyApp/ABC-160 Onboarding" "$FOLDER/MyApp/ABC-170 Old widget" "$FOLDER/MyApp/Features/ABC-150 Export"

stamp() {
    date -v"$1" "+%Y-%m-%dT%H:%M:%S%z" | sed -E 's/([0-9]{2})([0-9]{2})$/\1:\2/'
}

COUNTER=0
note() {
    local file="$1" title="$2" age="$3" extra="${4:-}"
    COUNTER=$((COUNTER + 1))
    local id
    id=$(printf '00000000-0000-4000-a000-%012d' "$COUNTER")
    {
        echo "---"
        echo "id: $id"
        echo "title: $title"
        echo "type: ${NOTE_TYPE:-note}"
        echo "created: $(stamp -120d)"
        echo "updated: $(stamp "$age")"
        [ -n "$extra" ] && printf '%s\n' "$extra"
        echo "---"
        cat
    } > "$FOLDER/$file"
}

cat > "$FOLDER/.slate/spaces.json" <<'JSON'
{
  "version": 2,
  "spaces": [
    { "folder": "Drafts", "icon": "square.and.pencil", "color": "blue", "defaultType": "note" },
    { "folder": "Notes", "icon": "folder.fill", "color": "blue", "defaultType": "note" },
    { "folder": "Ideas", "icon": "lightbulb.fill", "color": "yellow", "defaultType": "note" },
    { "folder": "Work", "icon": "briefcase.fill", "color": "orange", "defaultType": "note" },
    { "folder": "Reading", "icon": "book.fill", "color": "green", "defaultType": "note" },
    { "folder": "Empty", "icon": "folder.fill", "color": "purple", "defaultType": "note" },
    { "folder": "Archive", "icon": "folder.fill", "color": "pink", "defaultType": "note" },
    { "folder": "MyApp", "icon": "shippingbox.fill", "color": "teal", "defaultType": "note",
      "project": { "id": "3f2a9c1e-0000-4000-a000-000000000001" } }
  ],
  "captureSpace": "Drafts",
  "archiveSpace": "Archive",
  "dailySpace": "Daily"
}
JSON

python3 - "$FOLDER/_attachments" <<'PY'
import struct, sys, zlib

def png(path, width, height, pixel):
    rows = b"".join(b"\x00" + b"".join(bytes(pixel(x, y)) for x in range(width)) for y in range(height))
    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)
    with open(path, "wb") as out:
        out.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(rows, 6)) + chunk(b"IEND", b""))

def chart(x, y):
    if y > 300 or x < 40:
        return (245, 246, 248)
    bar = (x - 40) // 70
    top = 280 - (40 + (bar * 37) % 200)
    if (x - 40) % 70 < 48 and y > top:
        return (64 + bar * 18, 132, 244 - bar * 14)
    return (255, 255, 255)

def screen(x, y):
    if y < 44:
        return (232, 234, 238)
    if x < 180:
        return (243, 244, 246)
    if 70 < y < 96 and 210 < x < 520:
        return (40, 44, 52)
    if y > 120 and (y // 22) % 2 == 0 and 210 < x < 210 + ((y * 7) % 380) + 120:
        return (196, 200, 208)
    return (255, 255, 255)

png(sys.argv[1] + "/chart.png", 760, 340, chart)
png(sys.argv[1] + "/screen.png", 900, 560, screen)
png(sys.argv[1] + "/sample.png", 320, 200, lambda x, y: (90 + x // 3, 150, 220 - y // 2))
PY

cp "$FOLDER/_attachments/screen.png" "$FOLDER/Work/login screen.png"
sips -s format pdf "$FOLDER/_attachments/chart.png" --out "$FOLDER/Work/quarter report.pdf" > /dev/null
printf 'month,plan,fact\nJanuary,120,118\nFebruary,130,141\nMarch,150,149\n' > "$FOLDER/Work/budget.csv"
{
    echo "2026-12-01 09:12:01.118 MyApp[4021:88112] Session started"
    echo "2026-12-01 09:12:03.402 MyApp[4021:88112] Login request sent"
    echo "2026-12-01 09:12:04.011 MyApp[4021:88140] Fatal error: unexpectedly found nil while unwrapping an Optional value"
} > "$FOLDER/Work/crash.log"
cp "$FOLDER/Work/crash.log" "$FOLDER/MyApp/ABC-123 Fix login/crash.log"
printf 'name: sample\nsteps:\n  - build\n  - test\n' > "$FOLDER/_attachments/pipeline.yml"

note "Drafts/Welcome to Slate.md" "Welcome to Slate" -5M <<'MD'
Slate keeps your notes as Markdown files in a folder on your Mac.

- Press ⌘N for a new note.
- Press ⌃⌥Space in any app for a quick note.
- Press ⌘F to search.

> [!TIP]
> Drag a note onto a folder to move it.
MD

note "Drafts/Call the bank.md" "Call the bank" -40M <<'MD'
Ask about the new card and the limit for payments abroad.
MD

note "Notes/Release checklist for version 2.md" "Release checklist for version 2" -2M "pinned: true" <<'MD'
# Before the release

The build goes to the testers on Friday. Everything in this list must be done before that. See [[Wide table of devices]] for the test devices and [[Login flow diagram]] for the flow.

## Code

- [x] Merge the login fix
- [x] Update the changelog
- [ ] Check the memory graph after the second call
- [ ] Remove the debug menu

## Text and pictures

1. New screenshots for the store page
2. Short description, 170 characters
3. Release notes in plain words

> A release is done when someone outside the team can install it and use it.

Remember: ==the build number must be higher than the last one==. The ticket is ABC-123 and the plan is on [the wiki](https://example.atlassian.net/wiki/spaces/APP/pages/42).

## Commands

```swift
func buildNumber(for date: Date) -> Int {
    let days = Calendar.current.dateComponents([.day], from: start, to: date).day ?? 0
    return 1000 + days
}
```

```sh
Scripts/build.sh Release
Scripts/test.sh --skip integration
```

## After the release

### Day one

Watch the crash reports every two hours. Answer the first reviews.

### Week one

Collect the feedback into [[Ideas for the next version]]. Plan the next two weeks.

> [!WARNING]
> Do not start the phased release before the crash rate is known.

---

## Notes from the last release

The last release had three problems. The first was a wrong build number. The second was a missing screenshot for the large screen. The third was a late change in the login screen, which broke the tests.

This time the plan is simple: freeze the code on Wednesday, test on Thursday, send on Friday. Nothing goes in after the freeze, except fixes for crashes.

A long paragraph follows to show how the text wraps in the column. The team agreed to keep the notes short, but some topics need more words. When a note is long, the headings help to find a place, and the section arrows help to hide what is not needed now. The list of headings opens with ⇧⌘O.
MD

note "Notes/Wide table of devices.md" "Wide table of devices" -2H <<'MD'
The devices we test on. The table is wider than the text column.

| Device | System | Screen | Memory | Owner | Build | Last test | Result | Comment |
|---|---|---|---|---|---|---|---|---|
| Phone 15 | 18.1 | 6.1 in | 6 GB | QA | 1042 | Monday | Passed | No problems |
| Phone 13 mini | 17.6 | 5.4 in | 4 GB | QA | 1042 | Monday | Passed | The keyboard covers the button on the login screen |
| Phone SE | 16.7 | 4.7 in | 3 GB | Dev | 1041 | Last week | Failed | Crash after the second call, see ABC-123 |
| Tablet Air | 18.1 | 11 in | 8 GB | Design | 1042 | Tuesday | Passed | Layout is fine in both orientations |
| Tablet mini | 17.6 | 8.3 in | 4 GB | QA | 1040 | Two weeks ago | Not tested | Waiting for the new build |

A small table for comparison:

| Step | Done |
|---|---|
| Build | Yes |
| Test | No |
MD

note "Notes/Login flow diagram.md" "Login flow diagram" -1d <<'MD'
The flow of the login screen.

```mermaid
flowchart LR
    A[Start] --> B{Has a token?}
    B -- Yes --> C[Home]
    B -- No --> D[Login screen]
    D --> E[Send the request]
    E --> F{Answer}
    F -- OK --> C
    F -- Error --> G[Show the error]
    G --> D
```

The token lives in the keychain. The request has a timeout of 15 seconds.
MD

note "Notes/Pictures and files.md" "Pictures and files" -1d <<'MD'
A chart from the report:

![chart](../_attachments/chart.png)

The screen after the fix:

![screen|420](../_attachments/screen.png)

The files of the build:

[pipeline.yml](../_attachments/pipeline.yml)

[missing report.zip](../_attachments/missing%20report.zip)

Text after the files, to show the space around a card.
MD

note "Notes/Callouts of every kind.md" "Callouts of every kind" -3d <<'MD'
> [!NOTE]
> A note callout has a blue tint and a title line.

> [!INFO]
> Info looks like a note.

> [!TIP]
> Use the keyboard: ⌘N for a new note and ⌘F for search.

> [!IMPORTANT]
> The storage format is a contract with other tools.

> [!SUCCESS]
> The build passed on all devices.

> [!QUESTION]
> Which build goes to the testers?

> [!ANSWER]
> The one from Friday, if the tests pass.

> [!WARNING]
> The backup address is not set.

> [!CAUTION]
> The old index is removed on the next start.

> [!DANGER]
> This deletes the folder and its notes.

> [!BUG]
> The list jumps after a rename.

> [!EXAMPLE]
> ABC-123 Fix login

> [!TODO]
> Write the release notes.

> [!ABSTRACT]
> Three parts: the problem, the numbers, the fix.

> [!FAILURE]
> The upload stopped at 80 percent.

A plain quote for comparison:

> Simple things should be simple.

- [ ] An open item
- [x] A done item
MD

note "Notes/File with extra header lines.md" "File with extra header lines" -6d "cssclass: wide
publish: false
source: imported" <<'MD'
This note has header lines that Slate does not use. They show in a quiet row under the title.
MD

note "Notes/A very long title that does not fit into one line of the list or the title row of the editor.md" "A very long title that does not fit into one line of the list or the title row of the editor" -8d <<'MD'
Short text.
MD

{
    for section in {1..40}; do
        echo "## Part $section"
        echo
        for paragraph in {1..4}; do
            echo "Paragraph $paragraph of part $section. A long note shows how the editor scrolls and how the headings help to find a place. The text has plain words, so the lines wrap in the same way on every run."
            echo
        done
        echo "- [ ] Check part $section"
        echo "- [x] Write part $section"
        echo
    done
} | note "Notes/Long note with many parts.md" "Long note with many parts" -11d

note "Notes/Shopping.md" "Shopping" -20d <<'MD'
- [ ] Milk
- [ ] Bread
- [x] Coffee
MD

note "Notes/Empty note.md" "Empty note" -30d <<'MD'
MD

note "Ideas/Ideas for the next version.md" "Ideas for the next version" -3H <<'MD'
## Small

- Remember the scroll place of each note
- A quick switcher for notes

## Large

- Sync between two Macs
- A widget with the pinned notes

See [[Release checklist for version 2]].
MD

note "Ideas/Names for the project.md" "Names for the project" -4d <<'MD'
Short, easy to say, free as a domain.
MD

note "Ideas/Talk about text layout.md" "Talk about text layout" -12d <<'MD'
Three parts: the problem, the measurements, the fix.
MD

note "Work/Plan for the quarter.md" "Plan for the quarter" -1H "pinned: true" <<'MD'
## Goals

1. Ship version 2
2. Cut the launch time by a third
3. Move the tests to the new runner

## Risks

The new runner is slow on cold starts.
MD

note "Work/Questions for the review.md" "Questions for the review" -2d <<'MD'
- Why does the cache grow after logout?
- Who owns the upload queue?
MD

note "Work/Meetings/Design review.md" "Design review" -1d <<'MD'
The new list is clearer. The search needs a visible scope.
MD

note "Work/Meetings/Weekly/Week 48.md" "Week 48" -6d <<'MD'
## Done

- Login fix
- New onboarding text

## Next

- Release checklist
MD

note "Work/Meetings/Weekly/Week 49.md" "Week 49" -5H <<'MD'
## Done

- Memory fix

## Next

- Send the build
MD

note "Work/Research/Launch time.md" "Launch time" -9d <<'MD'
Cold start is 1.8 s on the oldest phone. The target is 1.2 s.
MD

note "Reading/Books for the winter.md" "Books for the winter" -15d <<'MD'
1. A book about typography
2. A book about rivers
MD

note "Reading/Articles to read.md" "Articles to read" -2d <<'MD'
- [How text layout works](https://example.com/text-layout)
- [Notes on smooth scrolling](https://example.com/scrolling)
MD

NOTE_TYPE=task note "MyApp/ABC-123 Fix login/ABC-123 Fix login.md" "ABC-123 Fix login" -30M "ticket: ABC-123
branch: fix/ABC-123-fix-login
status: active" <<'MD'
## Overview

The app crashes after the second login. The log is in this folder.

## Plan

- [x] Reproduce
- [ ] Fix the nil token
- [ ] Add a test

## Log

- 2026-12-01 Found the line in `Login/LoginView.swift:42`.
MD

NOTE_TYPE=task note "MyApp/ABC-140 Dark mode/ABC-140 Dark mode.md" "ABC-140 Dark mode" -2d "ticket: ABC-140
branch: feature/ABC-140-dark-mode
status: review" <<'MD'
## Overview

Colours for the dark appearance.
MD

NOTE_TYPE=task note "MyApp/ABC-160 Onboarding/ABC-160 Onboarding.md" "ABC-160 Onboarding" -1d "ticket: ABC-160
branch: feature/ABC-160-onboarding
status: todo" <<'MD'
## Overview

Three short screens before the first note.
MD

NOTE_TYPE=task note "MyApp/ABC-170 Old widget/ABC-170 Old widget.md" "ABC-170 Old widget" -25d "ticket: ABC-170
branch: feature/ABC-170-old-widget
status: dropped" <<'MD'
## Overview

The widget is not needed after the new home screen.
MD

NOTE_TYPE=task note "MyApp/Features/ABC-150 Export/ABC-150 Export.md" "ABC-150 Export" -10d "ticket: ABC-150
branch: feature/ABC-150-export
status: done" <<'MD'
## Overview

Export a note as PDF.
MD

note "MyApp/Architecture.md" "Architecture" -7d <<'MD'
Four layers: Domain, Data, Presentation, Composition.
MD

WORDS=(plan review build layout memory screen cache folder launch branch ticket network parser header footer timer queue thread task json report meeting draft sketch budget release)
for index in {1..30}; do
    first=${WORDS[$((index % ${#WORDS[@]} + 1))]}
    second=${WORDS[$(((index * 7) % ${#WORDS[@]} + 1))]}
    target="Archive"
    [ $((index % 3)) -eq 0 ] && target="Notes"
    note "$target/Note $index about the $first and the $second.md" "Note $index about the $first and the $second" "-$((index + 20))d" <<MD
The $first was slower than the $second in the last test. The next step is to measure it again with the new build and to write the numbers here.

- [ ] Measure the $first
- [ ] Compare with the $second
MD
done

note ".trash/Notes/Old shopping list.md" "Old shopping list" -40d <<'MD'
- Tea
MD
note ".trash/Notes/Draft of the talk.md" "Draft of the talk" -50d <<'MD'
First draft.
MD
cat > "$FOLDER/.trash/manifest.json" <<JSON
{ "version": 1, "items": [
  { "path": "Notes/Old shopping list.md", "originalPath": "Notes/Old shopping list.md", "trashedAt": "$(stamp -3d)" },
  { "path": "Notes/Draft of the talk.md", "originalPath": "Ideas/Draft of the talk.md", "trashedAt": "$(stamp -9d)" }
] }
JSON

echo "wrote the sample notes folder to $FOLDER ($COUNTER notes)"
