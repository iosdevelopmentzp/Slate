#!/bin/zsh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCENES="$ROOT/Scripts/ui-scenes"

if [ $# -lt 1 ]; then
    echo "usage: Scripts/ui-shots.sh <out-folder> [scene…]" >&2
    echo "Builds its own copy of Slate (local.slate.app.shots) and takes the pictures of docs/ui-redesign-plan.md appendix D." >&2
    echo "Scenes: $(ls "$SCENES" | sed 's/\.sh$//' | tr '\n' ' ')" >&2
    echo "SLATE_WORK=<folder> sets the work folder (default: the folder of the worktrees). SLATE_SHOTS_SKIP_BUILD=1 uses the last build." >&2
    exit 1
fi

die() {
    echo "error: $1" >&2
    exit 1
}

mkdir -p "$1" || die "cannot make $1"
OUT="${1:A}"
shift

if [ -n "${SLATE_WORK:-}" ]; then
    WORK="${SLATE_WORK:A}"
elif [[ "${ROOT:h:t}" == *.worktrees ]]; then
    WORK="${ROOT:h}"
else
    WORK="$ROOT.worktrees"
fi

DOMAIN="local.slate.app.shots"
DERIVED="$ROOT/DerivedData/shots"
APP="$DERIVED/Build/Products/Debug/Slate.app"
BINARY="$APP/Contents/MacOS/Slate"
SHOTS="$WORK/.vaults/shots"
VAULT="$SHOTS/notes"
FAKE_HOME="$SHOTS/home"
TOOLS="$ROOT/DerivedData/tools"
DRIVE="$TOOLS/ui-drive"
SCREEN_LOCK="$WORK/.screen.lock"
BENCH_LOCK="$WORK/.bench.lock"
WIDTH=1280
HEIGHT=800
PID=""
AWAKE=""
HOLDS_LOCK=0
FAILED=()
PASSED=0

case "$VAULT" in
    "$HOME/Documents/Slate"|"$HOME/Documents/Slate/"*) die "the sample notes folder $VAULT is inside the real notes folder." ;;
esac
[ ! -d "$BENCH_LOCK" ] || die "a benchmark runs now ($BENCH_LOCK). Try later."
[ ! -d "$SCREEN_LOCK" ] || die "another picture run holds the screen ($SCREEN_LOCK). Try later."

if [ "${SLATE_SHOTS_SKIP_BUILD:-0}" != "1" ] || [ ! -d "$APP" ]; then
    echo "building the picture copy into $DERIVED"
    xcodebuild \
        -project "$ROOT/Slate.xcodeproj" \
        -scheme Slate \
        -configuration Debug \
        -destination 'platform=macOS,arch=arm64' \
        -derivedDataPath "$DERIVED" \
        -onlyUsePackageVersionsFromResolvedFile \
        -quiet \
        SLATE_BUNDLE_IDENTIFIER="$DOMAIN" \
        SLATE_DISPLAY_NAME="Slate Shots" \
        SLATE_URL_SCHEME="slate-shots" \
        build || die "the build failed"
fi

BUILT_ID="$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Contents/Info.plist" 2> /dev/null)"
case "$BUILT_ID" in
    local.slate.app|local.slate.app.debug) die "$APP has the bundle id $BUILT_ID. The picture copy must be $DOMAIN." ;;
    "$DOMAIN") ;;
    *) die "$APP has the bundle id '$BUILT_ID', not $DOMAIN." ;;
esac

mkdir -p "$TOOLS" "$SHOTS"
if [ ! -x "$DRIVE" ] || [ "$ROOT/Scripts/ui-drive.swift" -nt "$DRIVE" ]; then
    swiftc -O -o "$DRIVE" "$ROOT/Scripts/ui-drive.swift" || die "cannot build ui-drive"
fi

FRONT="$(lsappinfo info -only name "$(lsappinfo front)" 2> /dev/null)"
[[ "$FRONT" != *loginwindow* ]] || die "the screen is locked: a locked screen draws nothing."
[ "$("$DRIVE" locked)" = "no" ] || die "the screen is locked: a locked screen draws nothing."

mkdir "$SCREEN_LOCK" 2> /dev/null || die "another picture run holds the screen ($SCREEN_LOCK)."
HOLDS_LOCK=1
echo "$$" > "$SCREEN_LOCK/pid"
caffeinate -d -i -w $$ &
AWAKE=$!

read SCREEN_WIDTH SCREEN_HEIGHT <<< "$("$DRIVE" screen)"
[ "$WIDTH" -le $((SCREEN_WIDTH - 80)) ] || WIDTH=$((SCREEN_WIDTH - 80))
[ "$HEIGHT" -le $((SCREEN_HEIGHT - 120)) ] || HEIGHT=$((SCREEN_HEIGHT - 120))
SETTINGS_HEIGHT=$((SCREEN_HEIGHT - 140))
[ "$SETTINGS_HEIGHT" -le 1000 ] || SETTINGS_HEIGHT=1000
EXPANDED='("Work", "Work/Meetings", "MyApp")'

frame() {
    echo "40 $((SCREEN_HEIGHT - $2 - 70)) $1 $2 0 0 $SCREEN_WIDTH $SCREEN_HEIGHT "
}

note_id() {
    sed -n 's/^id: //p' "$VAULT/$1" | head -1
}

stop() {
    [ -n "$PID" ] || return 0
    kill "$PID" 2> /dev/null
    wait "$PID" 2> /dev/null
    PID=""
}

reset_settings() {
    defaults delete "$DOMAIN" > /dev/null 2>&1
    CFFIXED_USER_HOME="$FAKE_HOME" defaults delete "$DOMAIN" > /dev/null 2>&1
    rm -f "$FAKE_HOME/Library/Preferences/$DOMAIN.plist"
}

fresh_vault() {
    stop
    if [ -e "$VAULT" ]; then
        [ -f "$VAULT/.slate/spaces.json" ] || die "$VAULT is not a sample notes folder. Remove it by hand."
        rm -rf "$VAULT"
    fi
    "$ROOT/Scripts/ui-vault.sh" "$VAULT" > /dev/null || die "cannot write the sample notes folder"
    rm -rf "$FAKE_HOME/Library/Application Support"
    mkdir -p "$FAKE_HOME"
}

finish() {
    stop
    reset_settings
    [ -z "$AWAKE" ] || kill "$AWAKE" 2> /dev/null
    if [ "$HOLDS_LOCK" = "1" ]; then
        rm -rf "$SCREEN_LOCK"
        HOLDS_LOCK=0
    fi
}

trap finish EXIT
trap 'exit 130' INT TERM

main_window() {
    "$DRIVE" windows "$PID" 2> /dev/null | awk '$2 == 0 && $5 >= 400 { print; exit }'
}

window_id() {
    "$DRIVE" windows "$PID" 2> /dev/null | awk -v name="$1" '{ title = $7; for (i = 8; i <= NF; i++) title = title " " $i; if (title == name) { print $1; exit } }'
}

launch() {
    stop
    reset_settings
    CFFIXED_USER_HOME="$FAKE_HOME" "$BINARY" "$@" >> "$SHOTS/app.log" 2>&1 &
    PID=$!
}

wait_for_window() {
    for _ in {1..60}; do
        kill -0 "$PID" 2> /dev/null || return 1
        [ -n "$(main_window)" ] && return 0
        sleep 0.25
    done
    return 1
}

SHORTCUTS_OFF=(-KeyboardShortcuts_togglePanel false -KeyboardShortcuts_capture false -KeyboardShortcuts_newNote false)

start() {
    typeset -A state
    state=(
        navigator.source "space:Notes"
        navigator.selectedNote "$(note_id "Notes/Release checklist for version 2.md")"
        window.sidebar shown
        window.list shown
        window.open open
        appearance light
    )
    while [ $# -ge 2 ]; do
        state[$1]="$2"
        shift 2
    done
    local arguments
    arguments=(
        -vault.path "$VAULT"
        -ApplePersistenceIgnoreState YES
        "-NSWindow Frame SlateMainWindow" "${MAIN_FRAME:-$(frame "$WIDTH" "$HEIGHT")}"
        "-NSWindow Frame SlateSettings" "$(frame 760 "$SETTINGS_HEIGHT")"
        "${SHORTCUTS_OFF[@]}"
        -sidebar.expanded "$EXPANDED"
    )
    local key
    for key in "${(@k)state}"; do
        arguments+=("-$key" "${state[$key]}")
    done
    launch "${arguments[@]}"
    if [ "${state[window.open]}" = "open" ]; then
        wait_for_window || { echo "     no window for this scene"; return 1; }
    else
        sleep 2
    fi
    sleep "${SETTLE:-2}"
}

open_note() {
    start navigator.source "$1" navigator.selectedNote "$(note_id "$2")" "${@:3}"
}

record() {
    if [ -s "$OUT/$1.png" ]; then
        echo "ok   $1"
        PASSED=$((PASSED + 1))
    else
        echo "FAIL $1"
        FAILED+=("$1")
    fi
}

fail_picture() {
    rm -f "$OUT/$1.png"
    echo "FAIL $1${2:+: $2}"
    FAILED+=("$1")
}

snap() {
    local id
    rm -f "$OUT/$1.png"
    if [ -n "$PID" ] && kill -0 "$PID" 2> /dev/null; then
        id="$(window_id "${2:-Slate}")"
        [ -n "$id" ] || id="$(main_window | awk '{ print $1 }')"
        [ -n "$id" ] && screencapture -l "$id" -o -x "$OUT/$1.png"
    fi
    record "$1"
}

snap_panel() {
    local id
    rm -f "$OUT/$1.png"
    id="$("$DRIVE" windows "$PID" 2> /dev/null | awk '$2 != 0 && $5 >= 500 && $5 <= 540 { print $1; exit }')"
    [ -n "$id" ] && screencapture -l "$id" -x "$OUT/$1.png"
    record "$1"
}

is_front() {
    [ "$("$DRIVE" front "$PID")" = "$PID" ]
}

park_pointer() {
    local id layer x y w h rest
    read id layer x y w h rest <<< "$(main_window)"
    [ -n "$id" ] && is_front && "$DRIVE" move $((x + w / 2)) $((y + 14))
    sleep 0.3
}

snap_screen() {
    rm -f "$OUT/$1.png"
    park_pointer
    "$DRIVE" shot "$PID" "$OUT/$1.png" || echo "     $1: no picture of the windows of Slate"
    record "$1"
}

click_on() {
    "$DRIVE" activate "$PID"
    if is_front; then
        "$DRIVE" "${3:-click}" "$PID" "$1" ${2:-}
    else
        echo "     Slate is not in front: no click on '$1'"
        return 1
    fi
}

cover_text() {
    local id layer x y w h rest area
    read id layer x y w h rest <<< "$("$DRIVE" windows "$PID" | awk -v name="$2" '{ title = $7; for (i = 8; i <= NF; i++) title = title " " $i; if (title == name) { print; exit } }')"
    area="$("$DRIVE" frame "$PID" "$3" 2> /dev/null)"
    if [ -s "$OUT/$1.png" ] && [ -n "$id" ] && [ -n "$area" ] && "$DRIVE" cover "$OUT/$1.png" "$x" "$y" "$w" "$h" ${=area}; then
        return 0
    fi
    if [ -s "$OUT/$1.png" ]; then
        PASSED=$((PASSED - 1))
        fail_picture "$1" "the folder path could not be covered, so the picture was removed"
    fi
}

has_menu() {
    "$DRIVE" menubar "$PID" 2> /dev/null | grep -q "^File:"
}

ensure_menu() {
    local finder
    finder="$(pgrep -x Finder | head -1)"
    for _ in 1 2 3 4; do
        has_menu && return 0
        [ -n "$finder" ] && "$DRIVE" activate "$finder"
        sleep 0.4
        "$DRIVE" activate "$PID"
        sleep 0.6
    done
    echo "     the main menu of Slate did not come (only the default menu of SwiftUI)"
    return 1
}

menu() {
    ensure_menu || return 1
    "$DRIVE" menu "$PID" "$@" || echo "     menu failed: $*"
}

press() {
    "$DRIVE" press "$PID" "$1" || echo "     press failed: $1"
}

open_menu() {
    "$DRIVE" activate "$PID"
    "$DRIVE" showmenu "$PID" "$1" || echo "     no menu for: $1"
    sleep 0.8
}

open_button_menu() {
    "$DRIVE" activate "$PID"
    "$DRIVE" press "$PID" "$1" > /dev/null 2>&1
    sleep 0.8
}

escape() {
    "$DRIVE" key "$PID" 53
    sleep 0.3
}

type_into() {
    local focused
    focused="$("$DRIVE" focused "$PID")"
    if [[ "$focused" == *$~1* ]]; then
        "$DRIVE" type "$PID" "$2"
    else
        echo "     the focus is in '$focused', not in '$1': nothing typed"
    fi
}

search_for() {
    "$DRIVE" activate "$PID"
    "$DRIVE" focus "$PID" "Search"
    sleep 0.4
    type_into "Search" "$1"
    sleep 1.5
}

menu_picture() {
    local area
    ensure_menu
    "$DRIVE" activate "$PID"
    sleep 0.3
    area="$("$DRIVE" openmenu "$PID" "$2" 2> /dev/null)"
    if [ -z "$area" ]; then
        sleep 1
        ensure_menu
        area="$("$DRIVE" openmenu "$PID" "$2")"
    fi
    if [ -n "$area" ]; then
        snap_screen "$1"
    else
        fail_picture "$1" "the menu $2 did not open"
    fi
    escape
}

context_item() {
    click_on "$1" right || return
    sleep 0.8
    "$DRIVE" popupitem "$PID" "$2" || echo "     no item '$2' in the menu of '$1'"
    sleep 0.8
}

for file in "$SCENES"/*.sh(N); do
    source "$file"
done

ALL=(${(f)"$(ls "$SCENES" | sed -n 's/\.sh$//p')"})
[ $# -gt 0 ] || set -- "${ALL[@]}"

for scene in "$@"; do
    if (( ${+functions[scene_$scene]} )); then
        echo "== $scene"
        SETTLE=2
        unset MAIN_FRAME
        fresh_vault
        "scene_$scene"
        stop
    else
        echo "FAIL unknown scene: $scene"
        FAILED+=("$scene")
    fi
done

finish

echo "$PASSED ok, ${#FAILED[@]} failed; pictures are in $OUT"
if [ ${#FAILED[@]} -gt 0 ]; then
    echo "failed: ${FAILED[*]}"
    exit 1
fi
