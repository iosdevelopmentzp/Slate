import SwiftUI
import SlateDomain
import SlateUI

struct BacklinksButton: View {
    let path: VaultPath
    let page: EditorPageState

    @Environment(BacklinksStore.self) private var store

    var body: some View {
        let count = store.path == path ? store.backlinks.count : 0
        BlockIconButton(systemImage: "link", hint: EditorToolbarLabels.links(count: count)) {
            page.showsLinks.toggle()
        }
        .accessibilityValue(BacklinkRowMapper.buttonTitle(count: count))
    }
}

#Preview("Light") {
    BacklinksButton(path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BacklinksButton(path: VaultPath(rawValue: "Notes/A.md"), page: EditorPageState())
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
