scene_list_actions() {
    start || return
    click_on "Wide table of devices" "" hover
    sleep 0.6
    snap 80-hover-note-card
    click_on "Wide table of devices" right
    sleep 0.8
    snap_screen 81-note-context-menu
    escape
    context_item "Wide table of devices" "Move to Trash"
    snap 71-note-trash-confirm
    press "Move"
    sleep 0.8
    snap 72-toast-undo
    press "Undo"
    sleep 1.2
    local clipboard
    clipboard="$(pbpaste 2> /dev/null)"
    context_item "Wide table of devices" "Copy Path"
    snap 73-toast-copied
    [ -z "$clipboard" ] || printf '%s' "$clipboard" | pbcopy
    stop
    open_note "space:Work" "Work/Plan for the quarter.md" || return
    click_on "crash.log" "" hover
    sleep 0.6
    snap 76-hover-file-row
    stop
    start navigator.source "trash" || return
    click_on "Old shopping list" "" hover
    sleep 0.6
    snap 77-hover-trash-card
}
