scene_popovers_p3() {
    start || return
    open_note "space:Notes" "Notes/Wide table of devices.md" || return
    press "Versions"
    sleep 1.5
    snap_screen p3-01-versions
    escape
    SETTLE=4 open_note "space:Notes" "Notes/Release checklist for version 2.md" || return
    sleep 3
    press "1 note links here"
    sleep 1
    snap_screen p3-02-links-here
    escape
    press "Changes"
    sleep 1.5
    snap_screen p3-03-folder-changes
    escape
    SETTLE=3 start navigator.source "space:Work" navigator.selectedFile "Work/crash.log" || return
    press "Versions"
    sleep 1.5
    snap_screen p3-04-file-versions
    escape
    open_note "space:Notes" "Notes/Wide table of devices.md" appearance dark || return
    press "Versions"
    sleep 1.5
    snap_screen p3-05-dark-versions
    escape
    SETTLE=4 open_note "space:Notes" "Notes/Release checklist for version 2.md" appearance dark || return
    sleep 3
    press "1 note links here"
    sleep 1
    snap_screen p3-06-dark-links-here
    escape
    press "Changes"
    sleep 1.5
    snap_screen p3-07-dark-folder-changes
    escape
}
