scene_sidebar_p5() {
    start || return
    open_note "space:Ideas" "Notes/Shopping.md" && snap p5-01-dot-open-note
    open_note "space:Notes" "MyApp/Features/ABC-150 Export/ABC-150 Export.md" && snap p5-02-dot-closed-parent
    open_note "space:Notes" "Notes/Shopping.md" || return
    press "New Folder"
    sleep 0.8
    snap p5-03-new-folder-field
    escape
    context_item "Ideas" "Delete Folder…"
    snap p5-04-folder-delete-confirm
    press "Cancel"
    sleep 0.4
    open_note "space:Ideas" "Notes/Shopping.md" appearance dark && snap p5-05-dark-dot
}
