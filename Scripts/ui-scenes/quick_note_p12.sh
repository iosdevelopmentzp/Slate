scene_quick_note_p12() {
    start || return
    menu File "Quick Note"
    sleep 2.5
    type_into "Quick note" "Half a thought"
    escape
    sleep 0.5
    menu File "Quick Note"
    sleep 1.5
    snap_panel 53-quick-note-draft-kept
    "$DRIVE" key "$PID" 36
    sleep 0.25
    snap_panel 54-quick-note-saved
    sleep 1
    menu File "Quick Note"
    sleep 1.5
    type_into "Quick note" "Saved with a click"
    click_on "Save"
    sleep 0.25
    snap_panel 55-quick-note-saved-by-click
}
