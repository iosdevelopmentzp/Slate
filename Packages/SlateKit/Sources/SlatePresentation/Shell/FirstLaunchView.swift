import SwiftUI
import SlateUI

struct FirstLaunchView: View {
    let defaultFolder: URL
    let problem: String?
    let onStart: (URL) -> Void

    @State private var folder: URL?

    var body: some View {
        let chosen = folder ?? defaultFolder
        VStack(alignment: .leading, spacing: TokenSpacing.xl) {
            Text("Where should Slate keep your notes?")
                .font(TokenFont.columnTitle)
                .foregroundStyle(TokenColor.textPrimary)
            Text("Each note is a Markdown file in this folder. You can open the files in any editor.")
                .font(TokenFont.body)
                .foregroundStyle(TokenColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: TokenSpacing.m) {
                Image(systemName: "folder")
                    .font(TokenFont.iconColumn)
                    .foregroundStyle(TokenColor.textSecondary)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                Text(chosen.path(percentEncoded: false))
                    .font(TokenFont.body)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .hintWhenTruncated(chosen.path(percentEncoded: false))
                Spacer(minLength: TokenSpacing.m)
                BlockButton("Choose…", size: .small) {
                    let start = chosen.deletingLastPathComponent()
                    if let picked = FolderPicker.chooseFolder(directory: start, prompt: "Use This Folder", message: "Choose the folder for your notes.") {
                        folder = picked
                    }
                }
            }
            .padding(TokenSpacing.m)
            .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.card, style: .continuous))
            if let problem {
                BlockBanner(role: .warning, icon: "exclamationmark.triangle", text: problem)
            }
            HStack {
                Spacer()
                BlockButton("Start", role: .primary) { onStart(chosen) }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(TokenSpacing.xxl)
        .frame(width: FirstLaunchView.width)
        .background(TokenColor.page)
    }

    private static let width: CGFloat = 480
}

#Preview("Light") {
    FirstLaunchView(defaultFolder: URL(fileURLWithPath: "/Users/example/Documents/Slate"), problem: nil, onStart: { _ in })
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    FirstLaunchView(defaultFolder: URL(fileURLWithPath: "/Users/example/Documents/Slate"), problem: "Slate cannot use this folder. Choose another folder.", onStart: { _ in })
        .preferredColorScheme(.dark)
}
