import SwiftUI
import SlateUI

struct ColumnResizer: View {
    let column: WindowColumn

    @Environment(WindowLayout.self) private var layout

    @State private var startWidth: CGFloat?
    @State private var isHovered = false

    var body: some View {
        Color.clear
            .frame(width: TokenSpacing.m)
            .contentShape(Rectangle())
            .overlay {
                TokenColor.separator
                    .frame(width: TokenSpacing.xxs)
                    .opacity(isHovered || startWidth != nil ? 1 : 0)
                    .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
                    .allowsHitTesting(false)
            }
            .onHover { isHovered = $0 }
            .pointerStyle(.columnResize)
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { value in
                        let start = startWidth ?? layout.width(of: column)
                        startWidth = start
                        layout.resize(column, to: start + value.translation.width)
                    }
                    .onEnded { _ in
                        startWidth = nil
                        layout.finishResize(column)
                    }
            )
            .onTapGesture(count: 2) {
                layout.resetWidth(of: column)
            }
            .hint(hint)
            .accessibilityHidden(true)
    }

    private var hint: String {
        switch column {
        case .sidebar: "Drag to change the width of the folders. Double-click for the default width."
        case .list: "Drag to change the width of the list. Double-click for the default width."
        }
    }
}
