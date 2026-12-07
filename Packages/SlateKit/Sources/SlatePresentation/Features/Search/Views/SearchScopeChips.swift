import SwiftUI
import SlateDomain
import SlateUI

struct SearchScopeChips: View {
    @Environment(SearchStore.self) private var search

    var body: some View {
        if let listed = search.listedTitle {
            HStack(spacing: TokenSpacing.xs) {
                BlockChipButton(listed, systemImage: "folder", isSelected: search.scope == .listed) {
                    search.setScope(.listed)
                }
                .accessibilityLabel("Search in \(listed)")
                BlockChipButton("All notes", isSelected: search.scope == .all) {
                    search.setScope(.all)
                }
                .accessibilityLabel("Search all notes")
                .fixedSize()
                Spacer(minLength: 0)
            }
        }
    }
}

#Preview("Light") {
    SearchScopeChips()
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchScopeChips()
        .previewEnvironment()
        .frame(width: 320)
        .padding(TokenSpacing.l)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
