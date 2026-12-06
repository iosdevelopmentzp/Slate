import SwiftUI
import SlateUI

struct ShellColumns: View {
    @Environment(WindowLayout.self) private var layout
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showsSidebar = true
    @State private var showsList = true
    @State private var frozenDetailX: CGFloat?
    @State private var moveCount = 0
    @State private var width: CGFloat = 0

    var body: some View {
        let geometry = ShellColumnGeometry(
            sidebarWidth: layout.sidebarWidth,
            listWidth: layout.listWidth,
            showsSidebar: showsSidebar,
            showsList: showsList
        )
        ZStack(alignment: .topLeading) {
            ShellDetail()
                .frame(width: max(0, width - (frozenDetailX ?? geometry.detailX)), alignment: .leading)
                .frame(maxHeight: .infinity)
                .clipped()
                .overlay(alignment: .bottom) {
                    ShellToast()
                }
                .environment(\.shellToolbarInset, ShellColumnGeometry.toolbarInset(at: geometry.detailX))
                .offset(x: geometry.detailX)
            NoteListColumn()
                .frame(width: layout.listWidth)
                .frame(maxHeight: .infinity)
                .overlay(alignment: .trailing) {
                    if showsList {
                        ColumnResizer(column: .list)
                            .offset(x: TokenSpacing.xs)
                    }
                }
                .environment(\.shellToolbarInset, ShellColumnGeometry.toolbarInset(at: geometry.listX))
                .offset(x: geometry.listX)
                .opacity(showsList ? 1 : 0)
                .allowsHitTesting(showsList)
                .accessibilityHidden(showsList == false)
            if showsSidebar {
                SidebarView()
                    .frame(width: layout.sidebarWidth)
                    .frame(maxHeight: .infinity)
                    .overlay(alignment: .trailing) {
                        ColumnResizer(column: .sidebar)
                            .offset(x: TokenSpacing.xs)
                    }
                    .environment(\.shellToolbarInset, ShellColumnGeometry.toolbarInset(at: 0))
                    .transition(TokenMotion.revealTransition(edge: .leading, reduceMotion: reduceMotion))
            }
            PanelToggles()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(TokenColor.page)
        .clipped()
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { newWidth in
            let isFirst = width == 0
            width = newWidth
            layout.windowWidthChanged(to: newWidth)
            guard isFirst else { return }
            showsSidebar = layout.showsSidebar
            showsList = layout.showsList
        }
        .onAppear {
            showsSidebar = layout.showsSidebar
            showsList = layout.showsList
        }
        .onChange(of: layout.showsSidebar) { move(from: geometry) }
        .onChange(of: layout.showsList) { move(from: geometry) }
    }

    private func move(from geometry: ShellColumnGeometry) {
        guard layout.showsSidebar != showsSidebar || layout.showsList != showsList else { return }
        guard width > 0 else {
            showsSidebar = layout.showsSidebar
            showsList = layout.showsList
            return
        }
        if frozenDetailX == nil {
            frozenDetailX = geometry.detailX
        }
        moveCount += 1
        let move = moveCount
        withAnimation(TokenMotion.layout(reduceMotion: reduceMotion)) {
            showsSidebar = layout.showsSidebar
            showsList = layout.showsList
        } completion: {
            guard move == moveCount else { return }
            frozenDetailX = nil
        }
    }
}
