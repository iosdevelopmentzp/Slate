calm_scroll_down() {
    "$DRIVE" activate "$PID"
    "$DRIVE" focus "$PID" "Note text"
    "$DRIVE" key "$PID" 121
    "$DRIVE" key "$PID" 121
    sleep 0.8
}

calm_type_slowly() {
    local word
    for word in The bars fade while you write and come back when the pointer moves; do
        "$DRIVE" type "$PID" "$word "
        sleep 0.3
    done
    sleep 0.6
}

scene_calm() {
    SETTLE=4 open_note "space:Notes" "Notes/Long note with many parts.md"
    SETTLE=3 open_note "space:Notes" "Notes/Long note with many parts.md" || return
    snap calm-01-top
    calm_scroll_down
    snap calm-02-folded
    "$DRIVE" key "$PID" 115
    sleep 0.8
    snap calm-03-back-at-the-top
    calm_scroll_down
    calm_type_slowly
    snap calm-04-quiet-while-typing
    SETTLE=3 open_note "space:Notes" "Notes/Long note with many parts.md" appearance dark || return
    calm_scroll_down
    snap calm-05-dark-folded
}
