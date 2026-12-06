scene_editor() {
    open_note "space:Notes" "Notes/Wide table of devices.md" && snap 10-editor-wide-table
    open_note "space:Notes" "Notes/Wide table of devices.md" window.sidebar hidden window.list hidden && snap 11-editor-wide-table-note-only
    press "Full Width"
    sleep 1
    snap 11-editor-wide-table-full-width
    SETTLE=6 open_note "space:Notes" "Notes/Login flow diagram.md" && snap 12-editor-diagram
    open_note "space:Notes" "Notes/Pictures and files.md" && snap 13-editor-pictures-files
    open_note "space:Notes" "Notes/Callouts of every kind.md" && snap 14-editor-callouts
    open_note "space:Notes" "Notes/File with extra header lines.md" && snap 15-editor-file-header
    open_note "space:Notes" "Notes/A very long title that does not fit into one line of the list or the title row of the editor.md" && snap 16-editor-long-title
}
