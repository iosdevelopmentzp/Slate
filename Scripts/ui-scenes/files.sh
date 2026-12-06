scene_files() {
    start navigator.source "space:Work" navigator.selectedFile "Work/crash.log" && snap 17-file-text
    SETTLE=4 start navigator.source "space:Work" navigator.selectedFile "Work/quarter report.pdf" && snap 18-file-preview-pdf
    SETTLE=4 start navigator.source "space:Work" navigator.selectedFile "Work/login screen.png" && snap 19-file-preview-image
}
