#!/bin/zsh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/Packages/SlateKit/Sources"
TESTS="$ROOT/Packages/SlateKit/Tests"
HOST="$ROOT/Slate"
EXCEPTIONS="$ROOT/Scripts/layer-exceptions.txt"
MODULES=(SlateDomain SlateData SlateMocks SlateUI SlateEditor SlatePresentation SlateComposition SlateTestSupport SlateCLI)
STATUS=0

report() {
    echo "layers: $1"
    STATUS=1
}

forbid() {
    local dir="$1" pattern="$2" reason="$3" exclude="${4:-}"
    [ -d "$SRC/$dir" ] || return 0
    local matches
    if [ -n "$exclude" ]; then
        matches="$(grep -rEn --include='*.swift' "$pattern" "$SRC/$dir" | grep -Ev "$exclude" || true)"
    else
        matches="$(grep -rEn --include='*.swift' "$pattern" "$SRC/$dir" || true)"
    fi
    [ -z "$matches" ] && return 0
    report "$reason"
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
}

forbid SlateDomain '^import (SwiftUI|AppKit|Cocoa|Observation|Combine|GRDB|Markdown)' 'SlateDomain imports a UI, app or data framework'
forbid SlateDomain '\b(Process|UserDefaults|NSWorkspace|NSPasteboard|NSScreen|NSPanel|NSFileCoordinator)[.(]|\bNSApp\b|FileManager\.default' 'SlateDomain touches the system directly'

forbid SlateData '^import (SwiftUI|Observation)' 'SlateData imports SwiftUI or Observation'
forbid SlateData '^import AppKit' 'SlateData imports AppKit outside SlateData/System' '/SlateData/System/'
forbid SlateData '\.shared\b' 'SlateData uses a shared singleton' 'URLSession\.shared|NSWorkspace\.shared|QLPreviewPanel\.shared'
forbid SlateData '\bProcess\(' 'SlateData runs a process outside ShellRunner' '/SlateData/Shell/ShellRunner\.swift:'
forbid SlateData '\bUserDefaults\b' 'SlateData uses UserDefaults outside UserDefaultsKeyValueStore' '/SlateData/Persistence/UserDefaultsKeyValueStore\.swift:'
forbid SlateData 'NSFileCoordinator' 'SlateData coordinates files outside SlateData/Files' '/SlateData/Files/'
forbid SlateData '^import GRDB' 'SlateData imports GRDB outside SlateData/Index' '/SlateData/Index/'
forbid SlateData '^import Markdown' 'SlateData imports Markdown outside SlateData/Index or SlateData/Export' '/SlateData/(Index|Export)/'

forbid SlateMocks '^import (SwiftUI|AppKit|Observation|GRDB|Markdown)' 'SlateMocks imports a UI or data framework'

forbid SlateUI '^import Slate' 'SlateUI imports a Slate module'

forbid SlateEditor '^import Slate' 'SlateEditor imports a Slate module'
forbid SlateEditor '^import Markdown' 'SlateEditor imports Markdown outside SlateEditor/Markdown' '/SlateEditor/Markdown/'
forbid SlateEditor '^import WebKit' 'SlateEditor imports WebKit outside SlateEditor/Diagrams' '/SlateEditor/Diagrams/'
forbid SlateEditor 'NSPasteboard' 'NSPasteboard used outside SlateEditor/Paste' '/SlateEditor/Paste/'
forbid SlateEditor '\blayoutManager\b' 'SlateEditor touches the TextKit 1 layoutManager (use textLayoutManager)'

forbid SlatePresentation '^import SlateData' 'SlatePresentation imports SlateData'
forbid SlatePresentation '^import (GRDB|Markdown)' 'SlatePresentation imports a data framework'
forbid SlatePresentation '^import SlateMocks' 'SlatePresentation imports SlateMocks outside PresentationAssembly+Preview.swift' '/SlatePresentation/Shared/PresentationAssembly\+Preview\.swift:'
forbid SlatePresentation '\bProcess\(' 'SlatePresentation runs a process'
forbid SlatePresentation '\.shared\b' 'SlatePresentation uses a shared singleton' 'NSWorkspace\.shared|NSApplication\.shared|NSStatusBar\.system|NSApp\b'
forbid SlatePresentation 'NSPasteboard' 'NSPasteboard used outside SlatePresentation/Shared/Pasteboard(Writer|Reader).swift' '/SlatePresentation/Shared/Pasteboard(Writer|Reader)\.swift:'
forbid SlatePresentation '\bUserDefaults\b' 'SlatePresentation uses UserDefaults'

forbid SlateCLI '^import (SwiftUI|AppKit|SlatePresentation|SlateUI|SlateEditor|SlateComposition)' 'SlateCLI imports a UI module'

look_exceptions() {
    [ -f "$EXCEPTIONS" ] || return 0
    grep -E '^rule ' "$EXCEPTIONS" | sed -E 's/[[:space:]]+#.*$//' | awk -v key="$1" '$2 == key { print $3 }'
}

look() {
    local key="$1" dir="$2" pattern="$3" reason="$4" paths="${5:-}" keep="${6:-}"
    [ -d "$SRC/$dir" ] || return 0
    local matches excepted excepted_path
    matches="$(grep -rEn --include='*.swift' "$pattern" "$SRC/$dir" || true)"
    [ -n "$paths" ] && matches="$(printf '%s\n' "$matches" | grep -E "$paths" || true)"
    [ -n "$keep" ] && matches="$(printf '%s\n' "$matches" | grep -Ev "$keep" || true)"
    excepted="$(look_exceptions "$key")"
    if [ -n "$excepted" ]; then
        while IFS= read -r excepted_path; do
            [ -z "$excepted_path" ] && continue
            matches="$(printf '%s\n' "$matches" | grep -Fv "$ROOT/$excepted_path:" || true)"
        done <<< "$excepted"
    fi
    matches="$(printf '%s\n' "$matches" | grep . || true)"
    [ -z "$matches" ] && return 0
    report "$reason (rule $key)"
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
}

formatter_outside_static_let() {
    local dir="$SRC/SlateUI/Formatters" matches
    [ -d "$dir" ] || return 0
    matches="$(find "$dir" -name '*.swift' -type f -exec awk -v pattern="$FORMATTER_PATTERN" '
        $0 ~ pattern && $0 !~ /static let/ && previous !~ /static let.*\{[[:space:]]*$/ { print FILENAME ":" FNR ":" $0 }
        { previous = $0 }
    ' {} + )"
    [ -z "$matches" ] && return 0
    report "a formatter in SlateUI/Formatters is made outside a static let (rule formatter-static)"
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
}

FORMATTER_PATTERN='(DateFormatter|RelativeDateTimeFormatter|NumberFormatter|ByteCountFormatter|DateComponentsFormatter|DateIntervalFormatter|MeasurementFormatter|ListFormatter)[(][)]'

look_rules() {
    look radius SlatePresentation '[rR]adius(: *|\( *)[0-9.]' 'a radius typed as a number in SlatePresentation (use TokenRadius)'
    look opacity SlatePresentation 'opacity\([^)]*[0-9]\.[0-9]' 'an opacity typed as a fraction in SlatePresentation (use TokenColor)'
    look font-size SlatePresentation '(system\(size|ofSize|\bsize): *[0-9]' 'a font size typed as a number in SlatePresentation (use TokenFont)'
    look motion SlatePresentation 'duration *[:=] *[0-9]|(\.animation|withAnimation)\(\.(default|easeIn|easeOut|easeInOut|linear|spring|snappy|smooth|bouncy|interactiveSpring|timingCurve)\b' 'an animation typed by hand in SlatePresentation (use TokenMotion)'
    look shadow SlatePresentation '\.shadow\(|NSShadow\(|shadowRadius|shadowOpacity' 'a shadow outside TokenShadow in SlatePresentation' '' 'TokenShadow'
    look help SlatePresentation '\.help\(' 'the system tooltip .help( in SlatePresentation (use .hint)'
    look formatter SlatePresentation "$FORMATTER_PATTERN" 'a formatter made outside SlateUI/Formatters'
    look formatter SlateComposition "$FORMATTER_PATTERN" 'a formatter made outside SlateUI/Formatters'
    look formatter SlateUI "$FORMATTER_PATTERN" 'a formatter made outside SlateUI/Formatters' '' '/SlateUI/Formatters/'
    formatter_outside_static_let
    look view-notes SlatePresentation 'summaries\.(filter|sorted|first)\b|\.visibleNotes\.contains' 'a view filters, sorts or searches all notes (the store keeps the ready list)' '/SlatePresentation/(.*/)?(Views|Shell)/'
}

look_self_test() {
    local fixture view store formatters failures=0 output
    fixture="$(mktemp -d)"
    view="$fixture/Packages/SlateKit/Sources/SlatePresentation/Features/Sample/Views/SampleView.swift"
    store="$fixture/Packages/SlateKit/Sources/SlatePresentation/Features/Sample/SampleStore.swift"
    formatters="$fixture/Packages/SlateKit/Sources/SlateUI/Formatters/SampleFormat.swift"
    mkdir -p "${view:h}" "${formatters:h}"

    run_fixture() {
        (
            ROOT="$fixture"
            SRC="$fixture/Packages/SlateKit/Sources"
            EXCEPTIONS="$fixture/exceptions.txt"
            STATUS=0
            look_rules
        )
    }

    expect_rule() {
        local key="$1" file="$2" line="$3"
        printf '%s\n' "$line" > "$file"
        output="$(run_fixture)"
        rm -f "$file"
        if ! printf '%s' "$output" | grep -qF "(rule $key)"; then
            echo "layers: self-test: rule $key does not catch: $line"
            failures=1
        fi
    }

    expect_rule radius "$view" '.clipShape(RoundedRectangle(cornerRadius: 8))'
    expect_rule opacity "$view" '.background(Color.black.opacity(0.1))'
    expect_rule font-size "$view" '.font(.system(size: 13))'
    expect_rule motion "$view" '.animation(.easeOut(duration: 0.2), value: isOpen)'
    expect_rule motion "$view" 'withAnimation(.easeInOut) { isOpen = true }'
    expect_rule shadow "$view" '.shadow(color: shade, radius: blur)'
    expect_rule help "$view" '.help("More")'
    expect_rule formatter "$view" 'let formatter = DateFormatter()'
    expect_rule formatter-static "$formatters" 'func text() -> String { let formatter = NumberFormatter(); return "" }'
    expect_rule view-notes "$view" 'ForEach(store.summaries.filter { $0.isPinned }) { row($0) }'
    expect_rule view-notes "$view" 'if store.visibleNotes.contains(id) {}'

    printf '%s\n' '.clipShape(RoundedRectangle(cornerRadius: TokenRadius.card))' '.opacity(isHovered ? 1 : 0)' '.floatingShadow(cornerRadius: TokenRadius.float)' '.shadow(color: TokenShadow.hint.color, radius: TokenShadow.hint.radius)' '.animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: rows)' '.hint("More")' > "$view"
    printf '%s\n' 'let pinned = summaries.filter { $0.isPinned }' > "$store"
    printf '%s\n' 'private static let formatter: DateFormatter = {' '    let formatter = DateFormatter()' '    return formatter' '}()' 'private static let numbers = NumberFormatter()' > "$formatters"
    output="$(run_fixture)"
    if [ -n "$output" ]; then
        echo "layers: self-test: a clean sample is reported"
        printf '%s\n' "$output"
        failures=1
    fi
    rm -f "$store" "$formatters"

    printf '%s\n' '.clipShape(RoundedRectangle(cornerRadius: 8))' > "$view"
    printf '%s\n' 'rule radius Packages/SlateKit/Sources/SlatePresentation/Features/Sample/Views/SampleView.swift  # a sample' > "$fixture/exceptions.txt"
    output="$(run_fixture)"
    if [ -n "$output" ]; then
        echo "layers: self-test: an exception in layer-exceptions.txt is not honoured"
        failures=1
    fi

    rm -rf "$fixture"
    [ "$failures" -eq 0 ] || STATUS=1
}

look_rules
look_self_test

for module in SlateDomain SlateData SlateMocks SlateTestSupport SlateCLI; do
    forbid "$module" '^nonisolated ' "$module declares nonisolated at the top level (it is the module default)"
done

matches="$(grep -rEn --include='*.swift' '\bpublic\b' "$SRC" "$TESTS" | grep -v "^$SRC/SlateComposition/" | grep -v '"public"' || true)"
if [ -n "$matches" ]; then
    report 'public used outside SlateComposition'
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
fi

matches="$(grep -rEn --include='*.swift' '@testable' "$SRC" "$HOST" || true)"
if [ -n "$matches" ]; then
    report '@testable used outside Packages/SlateKit/Tests'
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
fi

matches="$(grep -rEn --include='*.swift' '^\s*//' "$SRC" "$TESTS" "$HOST" | grep -Ev '//\s*MARK' || true)"
if [ -n "$matches" ]; then
    report 'comment lines found (names and small functions carry the meaning)'
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
fi

matches="$(find "$HOST" -name '*.swift' -type f | grep -vx "$HOST/SlateApp.swift" || true)"
if [ -n "$matches" ]; then
    report 'Slate/ holds Swift files other than SlateApp.swift'
    printf '%s\n' "$matches" | sed "s#^$ROOT/#  #"
fi
[ -f "$HOST/SlateApp.swift" ] || report 'Slate/SlateApp.swift is missing'

exceptions="$( [ -f "$EXCEPTIONS" ] && grep -Ev '^\s*(#|$)' "$EXCEPTIONS" | sed -E 's/\s+#.*$//' || true )"

check_file_rule() {
    local root="$1"
    [ -d "$root" ] || return 0
    while IFS= read -r file; do
        relative="${file#$ROOT/}"
        printf '%s\n' "$exceptions" | grep -qx "$relative" && continue
        name="$(basename "$file" .swift)"
        primary="${name%%+*}"
        declared="$(grep -E '^(nonisolated |final |indirect |public |package |internal |@[A-Za-z]+ )*(struct|class|enum|protocol|actor) [A-Za-z_][A-Za-z0-9_]*' "$file" | sed -E 's/^.*(struct|class|enum|protocol|actor) ([A-Za-z_][A-Za-z0-9_]*).*/\2/' || true)"
        extended="$(grep -E '^(nonisolated |public |package |internal |@[A-Za-z]+ )*extension [A-Za-z_][A-Za-z0-9_.]*' "$file" | sed -E 's/^.*extension ([A-Za-z_][A-Za-z0-9_]*).*/\1/' | grep -vx "$primary" | grep -vx "$name" || true)"
        count=$(( $(printf '%s' "$declared" | grep -c . ) + $(printf '%s' "$extended" | grep -c . ) ))
        if [ "$count" -gt 1 ]; then
            report "$relative holds more than one top-level type: $(printf '%s\n%s' "$declared" "$extended" | grep . | tr '\n' ' ')"
        fi
        if [ "$count" -ge 1 ] && ! printf '%s\n%s\n' "$declared" "$extended" | grep -qx "$primary"; then
            report "$relative: file name does not match a declared type ($(printf '%s\n%s' "$declared" "$extended" | grep . | tr '\n' ' '))"
        fi
    done < <(find "$root" -name '*.swift' -type f)
}

for module in $MODULES; do
    check_file_rule "$SRC/$module"
done
check_file_rule "$TESTS"

if [ "$STATUS" -eq 0 ]; then
    echo "layers: ok"
fi
exit $STATUS
