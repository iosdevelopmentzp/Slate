import SwiftUI
import SlateDomain
import SlateUI

struct FolderRow: View {
    let title: String
    let icon: String
    let tint: Color
    var level = 0
    var disclosure = FolderDisclosure.empty
    var count: Int?
    var showsDot = false
    var onToggle: () -> Void = {}

    var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            FolderDisclosureSlot(disclosure: disclosure, onToggle: onToggle)
            Image(systemName: icon)
                .font(TokenFont.iconColumn)
                .foregroundStyle(tint)
                .frame(width: TokenLayout.iconColumn)
                .accessibilityHidden(true)
            Text(title)
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
                .hintWhenTruncated(title)
            Spacer(minLength: TokenSpacing.xs)
            if showsDot {
                Circle()
                    .fill(TokenColor.accent)
                    .frame(width: FolderRowLayout.dot, height: FolderRowLayout.dot)
                    .hint("The open note is in this folder")
                    .accessibilityLabel("Holds the open note")
            }
            if let count {
                Text(count, format: .number)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
                    .monospacedDigit()
            }
        }
        .padding(.leading, FolderRowLayout.leadingInset(level: level))
    }
}

#Preview("Light") {
    FolderRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FolderRowPreview()
        .preferredColorScheme(.dark)
}

private struct FolderRowPreview: View {
    var body: some View {
        VStack(spacing: TokenSpacing.xxs) {
            BlockRow { FolderRow(title: "All notes", icon: "tray.full", tint: TokenColor.textSecondary, count: 59) }
            BlockRow(isSelected: true) { FolderRow(title: "Notes", icon: "folder.fill", tint: .blue, disclosure: .expanded, count: 12) }
            BlockRow { FolderRow(title: "Meetings", icon: "folder", tint: .blue, level: 1, disclosure: .collapsed, count: 3, showsDot: true) }
            BlockRow(isDropTarget: true) { FolderRow(title: "Ideas", icon: "lightbulb.fill", tint: .yellow, count: 4) }
            BlockRow { FolderRow(title: "Trash", icon: "trash", tint: TokenColor.textSecondary) }
        }
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
    }
}
