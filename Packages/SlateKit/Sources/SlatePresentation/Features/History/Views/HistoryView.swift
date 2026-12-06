import SwiftUI
import SlateDomain
import SlateUI

struct HistoryView: View {
    static let listWidth: CGFloat = 220

    @Environment(HistoryStore.self) private var history
    @Environment(VersionsStore.self) private var versions
    let path: VaultPath
    var since: Date?

    @State private var rows: [VersionRowModel] = []
    @State private var selected: String?
    @State private var showsChanges = true

    var body: some View {
        BlockPopover(title: "Versions", width: rows.isEmpty ? .narrow : .wide) {
            if history.isAvailable {
                SaveVersionField { name in
                    let saved = await versions.saveVersion(name)
                    if saved { await history.load(for: path) }
                    return saved
                }
            }
            content
        }
        .onChange(of: history.snapshots, initial: true) { _, snapshots in
            rows = VersionRowMapper.models(for: snapshots, now: .now)
        }
        .task(id: path) {
            versions.clearPreview()
            selected = nil
            await history.load(for: path)
            guard let since, let version = VersionRowMapper.version(before: since, in: history.snapshots) else { return }
            selected = version.hash
            showsChanges = true
            await versions.select(version, of: path)
        }
    }

    @ViewBuilder
    private var content: some View {
        if history.isAvailable == false {
            BlockEmpty(
                systemImage: "exclamationmark.triangle",
                title: "Git is not installed, so Slate keeps no versions. Run xcode-select --install in Terminal.",
                size: .compact
            )
        } else if history.isLoading, rows.isEmpty {
            ProgressView().controlSize(.small)
        } else if rows.isEmpty {
            BlockEmpty(
                systemImage: "clock.arrow.circlepath",
                title: "No versions yet. Slate saves one every \(history.settings.intervalMinutes) minutes when something changed.",
                size: .compact
            )
        } else {
            HStack(alignment: .top, spacing: TokenSpacing.l) {
                list
                    .frame(width: Self.listWidth)
                detail
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(height: TokenLayout.popoverNarrow)
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                ForEach(rows) { row in
                    VersionRow(model: row, isSelected: selected == row.id)
                        .onTapGesture { select(row.id) }
                }
            }
        }
    }

    @ViewBuilder
    private var detail: some View {
        if let preview = versions.preview, preview.snapshot.hash == selected {
            VStack(alignment: .leading, spacing: TokenSpacing.m) {
                HStack(spacing: TokenSpacing.m) {
                    Picker("Show", selection: $showsChanges) {
                        Text("Changes since").tag(true)
                        Text("Text").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                    Text(preview.added == 0 && preview.removed == 0 ? "Same as now" : "+\(preview.added) −\(preview.removed) lines")
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textSecondary)
                    Spacer(minLength: TokenSpacing.xs)
                    BlockButton("Restore", role: .primary, size: .small) {
                        Task { await history.restore(preview.snapshot, of: path) }
                    }
                }
                ScrollView {
                    if showsChanges {
                        DiffText(lines: preview.diff)
                    } else {
                        Text(preview.text.isEmpty ? " " : preview.text)
                            .font(TokenFont.mono)
                            .foregroundStyle(TokenColor.textPrimary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, TokenSpacing.s)
                    }
                }
                .padding(.vertical, TokenSpacing.xs)
                .background(TokenColor.cardFill, in: RoundedRectangle(cornerRadius: TokenRadius.row, style: .continuous))
                Text("Restore keeps the current text as a version too.")
                    .font(TokenFont.meta)
                    .foregroundStyle(TokenColor.textSecondary)
            }
        } else {
            BlockEmpty(systemImage: "arrow.left", title: "Pick a version to see it and what changed since.", size: .compact)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func select(_ hash: String) {
        guard let snapshot = history.snapshots.first(where: { $0.hash == hash }) else { return }
        selected = hash
        Task { await versions.select(snapshot, of: path) }
    }
}

#Preview("Light") {
    HistoryView(path: VaultPath(rawValue: "Tasks/A.md"))
        .previewEnvironment()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    HistoryView(path: VaultPath(rawValue: "Tasks/A.md"))
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
