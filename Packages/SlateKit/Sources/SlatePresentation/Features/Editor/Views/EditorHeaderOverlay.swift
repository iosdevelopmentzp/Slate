import SwiftUI
import SlateEditor
import SlateUI

struct EditorHeaderOverlay<Header: View, Bars: View>: View {
    let headerHeight: CGFloat
    private let header: Header
    private let bars: Bars

    @Environment(EditorStore.self) private var editor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(headerHeight: CGFloat, @ViewBuilder header: () -> Header, @ViewBuilder bars: () -> Bars) {
        self.headerHeight = headerHeight
        self.header = header()
        self.bars = bars()
    }

    var body: some View {
        let isFolded = editor.isHeaderFolded
        VStack(alignment: .leading, spacing: 0) {
            header
                .opacity(isFolded ? 0 : 1)
                .background(TokenColor.page)
                .allowsHitTesting(isFolded == false)
                .accessibilityHidden(isFolded)
            bars
                .background(TokenColor.page)
        }
        .offset(y: isFolded ? -headerHeight : 0)
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: isFolded)
    }
}

#Preview("Light") {
    EditorHeaderOverlay(headerHeight: 80) {
        EditorHeader(model: .preview, page: EditorPageState())
    } bars: {
        FormatBar(commands: EditorCommands(), fold: .none)
    }
    .previewEnvironment()
    .frame(width: 640)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorHeaderOverlay(headerHeight: 80) {
        EditorHeader(model: .preview, page: EditorPageState())
    } bars: {
        FormatBar(commands: EditorCommands(), fold: .none)
    }
    .previewEnvironment()
    .frame(width: 640)
    .preferredColorScheme(.dark)
}
