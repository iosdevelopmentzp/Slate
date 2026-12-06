scene_lists() {
    start navigator.source all && snap 02-list-all-notes
    open_note "space:Work" "Work/Plan for the quarter.md" && snap 03-list-folder-subfolders-files
    open_note "folder:Work/Meetings/Weekly" "Work/Meetings/Weekly/Week 49.md" && snap 04-list-subfolder
    open_note "space:MyApp" "MyApp/Architecture.md" && snap 05-list-project-tasks
    open_note "folder:MyApp/ABC-123 Fix login" "MyApp/ABC-123 Fix login/ABC-123 Fix login.md" && snap 06-task-note
    start navigator.source "space:Empty" navigator.selectedNote none && snap 07-empty-folder-empty-editor
    start navigator.source trash && snap 08-trash
}
