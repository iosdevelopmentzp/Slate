import SwiftUI
import SlateDomain
import SlateUI

struct EditorBannerSlot: View {
    let path: VaultPath
    let page: EditorPageState

    @Environment(EditorStore.self) private var editor
    @Environment(AgentMarks.self) private var agentMarks
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let banner = EditorBannerPolicy.banner(
            saveState: editor.saveState,
            hasConflict: editor.hasConflict,
            recoveredAt: editor.recovered?.savedAt,
            agentChangedAt: agentMarks.since(path)
        )
        EditorBannerView(banner: banner, path: path, page: page)
            .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: banner)
    }
}

#Preview("Light") {
    EditorBannerSlot(path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorBannerSlot(path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .preferredColorScheme(.dark)
}
