import CoreGraphics

extension ShellColumnGeometry {
    func column(at x: CGFloat, isFieldEditor: Bool) -> ShellColumn {
        if showsSidebar, x < sidebarWidth {
            return .sidebar
        }
        if showsList, x < detailX {
            return .list
        }
        return isFieldEditor ? .title : .text
    }
}
