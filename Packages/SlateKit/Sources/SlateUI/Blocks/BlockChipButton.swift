import SwiftUI

package struct BlockChipButton: View {
    package let title: String
    package let systemImage: String?
    package let isSelected: Bool
    package let action: () -> Void

    package init(_ title: String, systemImage: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.action = action
    }

    package var body: some View {
        Button(action: action) {
            HStack(spacing: TokenSpacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .hintWhenTruncated(title)
            }
        }
        .buttonStyle(BlockChipButtonStyle(isSelected: isSelected))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct BlockChipButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        BlockChipButtonFace(configuration: configuration, isSelected: isSelected)
    }
}

private struct BlockChipButtonFace: View {
    let configuration: ButtonStyleConfiguration
    let isSelected: Bool

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let state = BlockFillState.resolve(isSelected: isSelected, isActiveColumn: true, isHovered: isHovered, isPressed: configuration.isPressed, isEnabled: isEnabled)
        configuration.label
            .font(TokenFont.meta)
            .foregroundStyle(isSelected ? TokenColor.accent : TokenColor.textSecondary)
            .padding(.horizontal, TokenSpacing.m)
            .frame(height: TokenLayout.controlSmall)
            .background(TokenColor.cardFill, in: Capsule())
            .overlay(Capsule().fill(state.fill))
            .contentShape(Capsule())
            .fixedSize(horizontal: false, vertical: true)
            .opacity(isEnabled ? 1 : TokenColor.disabledOpacity)
            .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
            .onHover { isHovered = $0 }
    }
}

#Preview("Light") {
    BlockChipButtonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockChipButtonPreview()
        .preferredColorScheme(.dark)
}

private struct BlockChipButtonPreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.m) {
            HStack(spacing: TokenSpacing.xs) {
                BlockChipButton("In Projects", systemImage: "folder", isSelected: true) {}
                BlockChipButton("All notes", isSelected: false) {}
                BlockChipButton("Files", isSelected: false) {}.disabled(true)
            }
            HStack(spacing: TokenSpacing.xs) {
                BlockChipButton("ABC-123 A long folder name that does not fit", systemImage: "folder", isSelected: true) {}
                BlockChipButton("All notes", isSelected: false) {}.fixedSize()
            }
            .frame(width: 240, alignment: .leading)
        }
        .padding(TokenSpacing.xl)
        .background(TokenColor.planeList)
    }
}
