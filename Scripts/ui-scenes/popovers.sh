scene_popovers() {
    start || return
    open_note "space:Notes" "Notes/Wide table of devices.md" || return
    click_on "Wide table of devices" "" hover
    sleep 0.6
    snap 80-hover-note-card
    click_on "Wide table of devices" right
    sleep 0.8
    snap_screen 81-note-context-menu
    escape
    click_on "Ideas" right
    sleep 0.8
    snap_screen 82-folder-context-menu
    escape
    press "Versions"
    sleep 1.5
    snap_screen 83-versions-popover
    escape
    press "Changes"
    sleep 1.5
    snap_screen 84-folder-changes-popover
    escape
    open_menu "Sort notes"
    snap_screen 85-sort-menu
    escape
    open_menu "Paragraph style"
    snap_screen 86-style-menu
    escape
    open_button_menu "Headings"
    snap_screen 87-headings-menu
    escape
    open_menu "Ask Claude"
    snap_screen 88-ask-claude-menu
    escape
    open_menu "Highlight and text colour"
    snap_screen 89-colour-menu
    escape
    open_menu "Export"
    snap_screen 97-export-menu
    escape
}
