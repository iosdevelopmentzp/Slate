import SwiftUI
import SlateDomain
import SlateUI

struct EditorBannerView: View {
    let banner: EditorBanner?
    let path: VaultPath
    let page: EditorPageState

    @Environment(EditorStore.self) private var editor
    @Environment(AgentMarks.self) private var agentMarks
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            if let banner {
                content(for: banner)
                    .padding(.horizontal, EditorColumnGeometry.sidePadding)
                    .padding(.top, TokenSpacing.m)
                    .transition(TokenMotion.revealTransition(edge: .top, reduceMotion: reduceMotion))
            }
        }
    }

    @ViewBuilder
    private func content(for banner: EditorBanner) -> some View {
        switch banner {
        case .saveFailed:
            BlockBanner(role: .warning, icon: "exclamationmark.triangle", text: "Slate could not save this note. Your text is safe here.") {
                BlockButton("Try Again", role: .primary, size: .small) {
                    Task { await editor.flush() }
                }
                .hint("Details are in Settings, under Activity.")
            }
        case .changedOnDisk:
            BlockBanner(role: .warning, icon: "exclamationmark.triangle", text: "This note changed on disk. Your text is not saved yet.") {
                BlockButton("Keep Mine", role: .primary, size: .small) {
                    Task { await editor.keepMine() }
                }
                BlockButton("Take Theirs", size: .small) {
                    Task { await editor.takeTheirs() }
                }
                BlockButton("Open Both", size: .small) {
                    Task { await editor.openBoth() }
                }
                .hint("Keeps your text as a new note and shows the version on disk")
            }
        case .recovered(let savedAt):
            BlockBanner(role: .info, icon: "arrow.uturn.backward.circle", text: "Unsaved text from \(savedAt.relativeDescription(to: .now)) was found.") {
                BlockButton("Restore", role: .primary, size: .small) {
                    editor.restoreRecovered()
                }
                BlockButton("Discard", size: .small) {
                    editor.discardRecovered()
                }
            }
        case .agentChanged(let changedAt):
            BlockBanner(role: .agent, icon: "wand.and.stars", text: "An agent changed this note \(changedAt.relativeDescription(to: .now)).") {
                BlockButton("Show Changes", size: .small) {
                    page.showHistory(since: changedAt)
                    agentMarks.markRead(path)
                }
                BlockButton("Got It", size: .small) {
                    agentMarks.markRead(path)
                }
            }
        }
    }
}

#Preview("Light") {
    EditorBannerView(banner: .saveFailed, path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorBannerView(banner: .agentChanged(at: .now), path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.dark)
}
