scene_actions() {
    open_note "space:Notes" "Notes/Shopping.md" || return
    press "New Folder"
    sleep 0.8
    snap 70-new-folder-field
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
    context_item "Ideas" "Delete Folder…"
    snap 75-folder-delete-confirm
    press "Cancel"
    sleep 0.4
    press "Find in Note"
    sleep 0.8
    type_into "AX(Search|Text)Field" "milk"
    sleep 0.8
    snap 74-find-in-note
    escape
}
