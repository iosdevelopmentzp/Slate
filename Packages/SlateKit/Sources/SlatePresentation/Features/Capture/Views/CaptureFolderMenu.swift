import SwiftUI
import SlateDomain
import SlateUI

struct CaptureFolderMenu: View {
    @Environment(CaptureStore.self) private var capture
    @Environment(VaultStore.self) private var vault

    var body: some View {
        Menu {
            ForEach(vault.spaces) { space in
                Button(space.folder.rawValue, systemImage: FolderRowMapper.icon(for: space)) {
                    capture.space = space.folder
                }
            }
        } label: {
            HStack(spacing: TokenSpacing.xs) {
                Image(systemName: folder.map(FolderRowMapper.icon(for:)) ?? "folder.fill")
                    .font(TokenFont.iconSmall)
                    .foregroundStyle(FolderTint.tint(folder?.color ?? .blue).color)
                Text(folderName.rawValue)
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textPrimary)
            }
            .padding(.horizontal, TokenSpacing.m)
            .frame(height: TokenLayout.controlSmall)
            .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.control, style: .continuous))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .hint("Folder for the note")
        .accessibilityLabel("Folder for the note")
    }

    private var folderName: SpaceName {
        capture.space ?? vault.config.captureSpace
    }

    private var folder: Space? {
        vault.config.space(folderName)
    }
}

#Preview("Light") {
    CaptureFolderMenu()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CaptureFolderMenu()
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
