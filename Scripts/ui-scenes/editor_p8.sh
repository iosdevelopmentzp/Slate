scene_editor_p8() {
    SETTLE=4 open_note "folder:MyApp/ABC-123 Fix login" "MyApp/ABC-123 Fix login/ABC-123 Fix login.md" && snap p8-01-task-meta-line
    open_note "space:Notes" "Notes/File with extra header lines.md" || return
    press "Show the file header"
    sleep 0.6
    snap p8-02-file-header-open
    MAIN_FRAME="$(frame 820 520)" open_note "space:Notes" "Notes/Release checklist for version 2.md" || return
    snap p8-03-narrowest-page
    open_menu "More formatting"
    snap_screen p8-04-format-more-menu
    escape
    MAIN_FRAME="$(frame 940 600)" open_note "space:Notes" "Notes/Release checklist for version 2.md" || return
    snap p8-05-narrow-toolbar
    open_menu "More"
    snap_screen p8-06-toolbar-more-menu
    escape
    SETTLE=4 open_note "space:Notes" "Notes/Wide table of devices.md" || return
    open_menu "Ask Claude"
    snap_screen p8-07-ask-claude-menu
    escape
    open_menu "Paragraph style"
    snap_screen p8-11-style-menu
    escape
    open_menu "Highlight and text colour"
    snap_screen p8-12-colour-menu
    escape
    open_menu "Export"
    snap_screen p8-13-export-menu
    escape
    press "Versions"
    sleep 1.5
    snap_screen p8-14-versions-popover
    escape
    press "Find in Note"
    sleep 0.8
    snap p8-15-find-in-note
    escape
    open_note "folder:MyApp/ABC-123 Fix login" "MyApp/ABC-123 Fix login/ABC-123 Fix login.md" appearance dark && snap p8-08-dark-task-meta-line
    SETTLE=4 start navigator.source "space:Work" navigator.selectedFile "Work/quarter report.pdf" appearance dark && snap p8-09-dark-file-preview
    start navigator.source "space:Work" navigator.selectedFile "Work/crash.log" appearance dark && snap p8-10-dark-file-text
}
