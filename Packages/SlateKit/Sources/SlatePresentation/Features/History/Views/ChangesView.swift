import SwiftUI
import SlateDomain
import SlateUI

struct ChangesView: View {
    @Environment(VersionsStore.self) private var versions
    let folder: FolderPath
    let onOpen: (VaultPath) -> Void

    @State private var rows: [VersionChangeModel] = []

    var body: some View {
        BlockPopover(title: "Changes in \(folder.name)") {
            SaveVersionField { await versions.saveVersion($0) }
            if versions.isLoading, rows.isEmpty {
                ProgressView().controlSize(.small)
            } else if rows.isEmpty {
                BlockEmpty(
                    systemImage: "list.bullet.clipboard",
                    title: "No changes yet. Slate saves a version every few minutes when something changed.",
                    size: .compact
                )
            } else {
                PopoverScrollList(rows, spacing: TokenSpacing.m) { row in
                    entry(row)
                }
            }
            clearRow
        }
        .onChange(of: versions.changes, initial: true) { _, changes in
            rows = VersionRowMapper.changes(changes, in: folder, now: .now)
        }
        .task(id: folder) {
            await versions.loadChanges(in: folder)
        }
    }

    private func entry(_ row: VersionChangeModel) -> some View {
        VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
            HStack(spacing: TokenSpacing.s) {
                Text(row.summary)
                    .font(row.isNamed ? TokenFont.rowTitle : TokenFont.body)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: TokenSpacing.xs)
                if let badge = row.badge {
                    BlockChip(badge.text, systemImage: badge.systemImage, tint: badge.tint.color)
                }
                Text(row.date)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
            }
            .padding(.horizontal, TokenSpacing.m)
            ForEach(row.files) { file in
                fileRow(file)
            }
            if let more = row.more {
                Text(more)
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
                    .padding(.horizontal, TokenSpacing.m)
            }
        }
    }

    private func fileRow(_ file: VersionChangeFile) -> some View {
        BlockRow(height: TokenLayout.controlRegular) {
            HStack(spacing: TokenSpacing.xs) {
                Image(systemName: file.systemImage)
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textSecondary)
                    .frame(width: TokenLayout.iconColumn)
                    .accessibilityHidden(true)
                Text(file.name)
                    .font(TokenFont.secondary)
                    .foregroundStyle(TokenColor.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .hintWhenTruncated(file.name)
            }
        }
        .disabled(file.isRemoved)
        .onTapGesture { open(file) }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { open(file) }
    }

    private func open(_ file: VersionChangeFile) {
        guard file.isRemoved == false else { return }
        onOpen(file.path)
    }

    @ViewBuilder
    private var clearRow: some View {
        if versions.confirmingClear == .folder(folder) {
            BlockBanner(
                role: .danger,
                icon: "exclamationmark.triangle",
                text: "Remove every older version of \(folder.name)? Only the notes and files as they are now stay."
            ) {
                BlockButton("Cancel", size: .small) { versions.cancelClear() }
                BlockButton("Clear History", role: .destructive, size: .small) {
                    Task { await versions.confirmClear() }
                }
            }
            .onDisappear { versions.cancelClear() }
        } else {
            BlockButton("Clear History of \(folder.name)…", size: .small) {
                versions.requestClear(.folder(folder))
            }
            .disabled(versions.isClearing)
        }
    }
}

#Preview("Light") {
    ChangesView(folder: FolderPath(rawValue: "Notes"), onOpen: { _ in })
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ChangesView(folder: FolderPath(rawValue: "Notes"), onOpen: { _ in })
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
