import SwiftUI
import SlateUI

struct EditorHeader: View {
    let model: EditorPageModel
    let page: EditorPageState

    var body: some View {
        VStack(alignment: .leading, spacing: TokenSpacing.s) {
            EditorTitle(isOpaque: model.isHeaderOpaque)
            EditorMetaLine(items: model.metaItems, isHeaderOpaque: model.isHeaderOpaque, page: page)
            if page.showsFileHeader, model.headerLines.isEmpty == false {
                FileHeaderBlock(lines: model.headerLines)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, EditorColumnGeometry.sidePadding)
        .padding(.top, TokenSpacing.m)
        .padding(.bottom, TokenSpacing.l)
    }
}

#Preview("Light") {
    EditorHeader(model: .preview, page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorHeader(model: .preview, page: EditorPageState())
        .previewEnvironment()
        .frame(width: 640)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
