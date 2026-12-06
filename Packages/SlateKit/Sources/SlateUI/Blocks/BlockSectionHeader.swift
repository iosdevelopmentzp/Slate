import SwiftUI

package struct BlockSectionHeader<Accessory: View>: View {
    package let title: String
    package let count: Int?
    private let accessory: Accessory

    package init(_ title: String, count: Int? = nil, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.count = count
        self.accessory = accessory()
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            Text(title)
                .font(TokenFont.sectionHeader)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            if let count {
                Text(count, format: .number)
                    .font(TokenFont.meta)
                    .monospacedDigit()
            }
            Spacer(minLength: TokenSpacing.xs)
            accessory
        }
        .foregroundStyle(TokenColor.textTertiary)
        .padding(.horizontal, TokenSpacing.m)
        .frame(minHeight: TokenLayout.controlSmall)
    }
}

package extension BlockSectionHeader where Accessory == EmptyView {

    init(_ title: String, count: Int? = nil) {
        self.init(title, count: count) {
            EmptyView()
        }
    }
}

#Preview("Light") {
    BlockSectionHeaderPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockSectionHeaderPreview()
        .preferredColorScheme(.dark)
}

private struct BlockSectionHeaderPreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.xl) {
            BlockSectionHeader("Pinned")
            BlockSectionHeader("This week", count: 12)
            BlockSectionHeader("Folders") {
                BlockIconButton(systemImage: "plus", hint: "New Folder") {}
            }
        }
        .padding(TokenSpacing.m)
        .frame(width: 260)
        .background(TokenColor.planeSidebar)
    }
}
