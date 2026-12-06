import SwiftUI
import SlateDomain

struct EditorToolbarPopovers: ViewModifier {
    let path: VaultPath
    @Bindable var page: EditorPageState
    let onQuestion: (String) -> Void

    func body(content: Content) -> some View {
        content
            .popover(isPresented: $page.showsLinks, arrowEdge: .bottom) {
                BacklinksView()
            }
            .background {
                Color.clear
                    .popover(isPresented: $page.showsHistory, arrowEdge: .bottom) {
                        HistoryView(path: path, since: page.historySince)
                    }
            }
            .overlay {
                Color.clear
                    .allowsHitTesting(false)
                    .popover(isPresented: $page.asksQuestion, arrowEdge: .bottom) {
                        AssistantQuestionField(onAsk: onQuestion)
                    }
            }
    }
}
