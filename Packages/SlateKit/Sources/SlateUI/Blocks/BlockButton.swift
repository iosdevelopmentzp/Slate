import SwiftUI

package struct BlockButton: View {
    package let title: String
    package let role: BlockButtonRole
    package let size: BlockControlSize
    package let action: () -> Void
    var previewState: BlockFillState?

    package init(_ title: String, role: BlockButtonRole = .plain, size: BlockControlSize = .regular, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.size = size
        self.action = action
    }

    package var body: some View {
        Button(title, action: action)
            .buttonStyle(style)
    }

    private var style: BlockButtonStyle {
        var style = BlockButtonStyle(role: role, size: size)
        style.previewState = previewState
        return style
    }

    func previewing(_ state: BlockFillState) -> BlockButton {
        var copy = self
        copy.previewState = state
        return copy
    }
}

#Preview("Light") {
    BlockButtonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockButtonPreview()
        .preferredColorScheme(.dark)
}

private struct BlockButtonPreview: View {
    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: TokenSpacing.l, verticalSpacing: TokenSpacing.m) {
            ForEach(BlockButtonRole.allCases, id: \.self) { role in
                GridRow {
                    BlockButton("Back Up Now", role: role) {}
                    BlockButton("Hover", role: role) {}.previewing(.hover)
                    BlockButton("Pressed", role: role) {}.previewing(.pressed)
                    BlockButton("Small", role: role, size: .small) {}
                    BlockButton("Disabled", role: role) {}.disabled(true)
                }
            }
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.page)
    }
}
