scene_search() {
    start || return
    search_for "login"
    snap 40-search-in-folder
    press "Search all notes"
    sleep 1.5
    snap 41-search-all-notes
    click_on "Login flow diagram"
    sleep 2
    snap 42-search-result-open
    start || return
    search_for "qqqq"
    snap 43-search-no-results
}
