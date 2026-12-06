open_quick_note() {
    menu File "Quick Note"
    sleep 1.5
}

scene_quick_note() {
    start || return
    open_quick_note
    snap_panel 50-quick-note-empty
    type_into "Quick note" "Call the bank about the new card"
    sleep 0.6
    snap_panel 51-quick-note-text
    escape
    start appearance dark || return
    open_quick_note
    type_into "Quick note" "Call the bank about the new card"
    sleep 0.6
    snap_panel 52-dark-quick-note
    escape
}
