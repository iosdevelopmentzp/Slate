import SwiftUI

package struct BlockIconButton: View {
    package let systemImage: String
    package let hint: String
    package let size: BlockControlSize
    package let isActive: Bool
    package let tint: Color?
    package let action: () -> Void
    var previewState: BlockFillState?

    package init(systemImage: String, hint: String, size: BlockControlSize = .small, isActive: Bool = false, tint: Color? = nil, action: @escaping () -> Void) {
        self.systemImage = systemImage
        self.hint = hint
        self.size = size
        self.isActive = isActive
        self.tint = tint
        self.action = action
    }

    package var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
        }
        .buttonStyle(style)
        .hint(hint)
        .accessibilityLabel(hint)
    }

    private var style: BlockIconButtonStyle {
        var style = BlockIconButtonStyle(size: size, isActive: isActive, tint: tint)
        style.previewState = previewState
        return style
    }

    func previewing(_ state: BlockFillState) -> BlockIconButton {
        var copy = self
        copy.previewState = state
        return copy
    }
}

#Preview("Light") {
    BlockIconButtonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockIconButtonPreview()
        .preferredColorScheme(.dark)
}

private struct BlockIconButtonPreview: View {
    var body: some View {
        Grid(horizontalSpacing: TokenSpacing.l, verticalSpacing: TokenSpacing.m) {
            ForEach([BlockControlSize.small, .regular], id: \.side) { size in
                GridRow {
                    BlockIconButton(systemImage: "magnifyingglass", hint: "Rest", size: size) {}
                    BlockIconButton(systemImage: "magnifyingglass", hint: "Hover", size: size) {}.previewing(.hover)
                    BlockIconButton(systemImage: "magnifyingglass", hint: "Pressed", size: size) {}.previewing(.pressed)
                    BlockIconButton(systemImage: "list.bullet.indent", hint: "Active", size: size, isActive: true) {}
                    BlockIconButton(systemImage: "trash", hint: "Tint", size: size, tint: TokenColor.danger) {}.previewing(.hover)
                    BlockIconButton(systemImage: "chevron.left", hint: "Disabled", size: size) {}.disabled(true)
                }
            }
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.planeList)
    }
}
