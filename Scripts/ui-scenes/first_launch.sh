scene_first_launch() {
    launch -ApplePersistenceIgnoreState YES "${SHORTCUTS_OFF[@]}"
    wait_for_window && sleep 1 && snap 65-first-launch && cover_text 65-first-launch "Slate" "Slate Debug"
}
