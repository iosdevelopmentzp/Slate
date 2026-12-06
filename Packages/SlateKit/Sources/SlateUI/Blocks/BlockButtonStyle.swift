import SwiftUI

package struct BlockButtonStyle: ButtonStyle {
    package let role: BlockButtonRole
    package let size: BlockControlSize
    var previewState: BlockFillState?

    package init(role: BlockButtonRole, size: BlockControlSize = .regular) {
        self.role = role
        self.size = size
    }

    package func makeBody(configuration: Configuration) -> some View {
        BlockButtonFace(configuration: configuration, style: self)
    }
}

private struct BlockButtonFace: View {
    let configuration: ButtonStyleConfiguration
    let style: BlockButtonStyle

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(style.role.font)
            .foregroundStyle(style.role.foreground)
            .lineLimit(1)
            .padding(.horizontal, style.size == .small ? TokenSpacing.m : TokenSpacing.l)
            .frame(height: style.size.side)
            .background(style.role.fill, in: shape)
            .overlay(shape.fill(state.fill))
            .contentShape(shape)
            .fixedSize()
            .opacity(isEnabled ? 1 : TokenColor.disabledOpacity)
            .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
            .onHover { isHovered = $0 }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous)
    }

    private var state: BlockFillState {
        if let previewState = style.previewState { return previewState }
        return BlockFillState.resolve(isSelected: false, isActiveColumn: true, isHovered: isHovered, isPressed: configuration.isPressed, isEnabled: isEnabled)
    }
}
