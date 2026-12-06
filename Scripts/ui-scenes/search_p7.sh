scene_search_p7() {
    open_note "folder:Work/Meetings/Weekly" "Work/Meetings/Weekly/Week 49.md" || return
    snap p7-01-list-toolbar-path
    start || return
    search_for "login"
    "$DRIVE" key "$PID" 125
    sleep 0.2
    "$DRIVE" key "$PID" 125
    sleep 0.4
    snap p7-02-search-walk
    escape
    sleep 0.4
    snap p7-03-search-first-escape
    escape
    sleep 0.6
    snap p7-04-search-second-escape
    start appearance dark || return
    search_for "login"
    press "Search all notes"
    sleep 1.5
    snap p7-05-dark-search-all-notes
}
