scene_settings() {
    start || return
    press "Settings"
    sleep 2
    snap 60-settings-general "Slate Settings"
    cover_text 60-settings-general "Slate Settings" "shots/notes"
    click_on "Shortcuts"
    sleep 1
    snap 61-settings-shortcuts "Slate Settings"
    start appearance dark || return
    press "Settings"
    sleep 2
    snap 62-dark-settings-general "Slate Settings"
    cover_text 62-dark-settings-general "Slate Settings" "shots/notes"
}
