scene_columns() {
    start window.sidebar hidden && snap 20-columns-no-folders
    start window.sidebar hidden window.list hidden && snap 21-columns-note-only
    MAIN_FRAME="$(frame 820 520)" start && snap 22-window-minimum-size
}
