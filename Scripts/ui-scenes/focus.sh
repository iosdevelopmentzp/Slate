focus_corner() {
    local id layer x y w h rest
    read id layer x y w h rest <<< "$(main_window)"
    [ -n "$id" ] && is_front && "$DRIVE" move $((x + w - 40)) $((y + h - 40))
    sleep 0.3
}

focus_key() {
    "$DRIVE" key "$PID" "$@"
    sleep 0.5
}

scene_focus() {
    open_note "space:Work" "Work/Plan for the quarter.md" || return
    "$DRIVE" activate "$PID"
    focus_corner
    focus_key 53
    focus_key 125
    snap p10-01-list-ring
    focus_key 48 shift
    snap p10-02-sidebar-ring-list-quiet
    focus_key 125
    focus_key 123
    snap p10-03-sidebar-down-left
    focus_key 36
    focus_key 126
    snap p10-04-list-subfolder-ring
    focus_key 125
    focus_key 48
    focus_key 48
    snap p10-05-text-both-quiet
    start navigator.source trash || return
    "$DRIVE" activate "$PID"
    focus_corner
    focus_key 53
    focus_key 125
    snap p10-06-trash-ring
    open_note "space:Work" "Work/Plan for the quarter.md" appearance dark || return
    "$DRIVE" activate "$PID"
    focus_corner
    focus_key 48 shift
    focus_key 125
    snap p10-07-dark-sidebar-ring
    focus_key 36
    snap p10-08-dark-list-ring
}
