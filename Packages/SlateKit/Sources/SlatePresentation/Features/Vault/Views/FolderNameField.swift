import AppKit
import SwiftUI
import SlateUI

struct FolderNameField: View {
    @Binding var name: String
    let icon: String
    let tint: Color
    var level = 0
    var prompt = "Folder name"
    let onCommit: () -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: TokenSpacing.xs) {
            FolderDisclosureSlot(disclosure: .empty, onToggle: {})
            Image(systemName: icon)
                .font(TokenFont.iconColumn)
                .foregroundStyle(tint)
                .frame(width: TokenLayout.iconColumn)
                .accessibilityHidden(true)
            TextField(prompt, text: $name)
                .blockField(isFocused: isFocused)
                .focused($isFocused)
                .onSubmit(onCommit)
                .onExitCommand(perform: onCancel)
                .accessibilityLabel("Folder name")
        }
        .padding(.leading, FolderRowLayout.leadingInset(level: level))
        .padding(.horizontal, TokenSpacing.m)
        .frame(height: TokenLayout.rowHeight)
        .onAppear {
            isFocused = true
            Task { @MainActor in
                NSApp.sendAction(#selector(NSText.selectAll(_:)), to: nil, from: nil)
            }
        }
        .onChange(of: isFocused) { wasFocused, focused in
            if wasFocused, focused == false { onCommit() }
        }
    }
}

#Preview("Light") {
    FolderNameField(name: .constant("New folder"), icon: "folder.fill", tint: .blue, onCommit: {}, onCancel: {})
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FolderNameField(name: .constant("New folder"), icon: "folder.fill", tint: .blue, level: 1, onCommit: {}, onCancel: {})
        .padding(TokenSpacing.m)
        .frame(width: 220)
        .background(TokenColor.planeSidebar)
        .preferredColorScheme(.dark)
}
