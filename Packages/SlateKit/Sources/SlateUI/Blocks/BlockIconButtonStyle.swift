import SwiftUI

package struct BlockIconButtonStyle: ButtonStyle {
    package let size: BlockControlSize
    package let isActive: Bool
    package let tint: Color?
    var previewState: BlockFillState?

    package init(size: BlockControlSize, isActive: Bool = false, tint: Color? = nil) {
        self.size = size
        self.isActive = isActive
        self.tint = tint
    }

    package func makeBody(configuration: Configuration) -> some View {
        BlockIconButtonFace(configuration: configuration, style: self)
    }
}

private struct BlockIconButtonFace: View {
    let configuration: ButtonStyleConfiguration
    let style: BlockIconButtonStyle

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(style.size.iconFont)
            .foregroundStyle(foreground)
            .frame(width: style.size.side, height: style.size.side)
            .background(state.fill, in: RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
            .opacity(isEnabled ? 1 : TokenColor.disabledOpacity)
            .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
            .onHover { isHovered = $0 }
    }

    private var state: BlockFillState {
        if let previewState = style.previewState { return previewState }
        return BlockFillState.resolve(isSelected: style.isActive, isActiveColumn: true, isHovered: isHovered, isPressed: configuration.isPressed, isEnabled: isEnabled)
    }

    private var foreground: Color {
        if style.isActive { return TokenColor.accent }
        let isLit = state == .hover || state == .pressed
        return isLit ? (style.tint ?? TokenColor.textPrimary) : (style.tint ?? TokenColor.textSecondary)
    }
}
