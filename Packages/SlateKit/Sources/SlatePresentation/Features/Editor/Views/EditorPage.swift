import SwiftUI
import SlateDomain
import SlateEditor
import SlateUI

struct EditorPage: View {
    let model: EditorPageModel
    let isWide: Bool
    let commands: EditorCommands
    let page: EditorPageState

    @Environment(EditorStore.self) private var editor
    @Environment(AgentMarks.self) private var agentMarks
    @Environment(AssistantStore.self) private var assistant
    @Environment(BacklinksStore.self) private var backlinks
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: EditorWideKey?
    @State private var frozenWidth: CGFloat?
    @State private var lastPageWidth = EditorWidthBox()
    @State private var wideMove = 0
    @State private var headerHeight: CGFloat = 0
    @State private var overlayHeight: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            column(pageWidth: proxy.size.width)
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { [lastPageWidth] width in
            lastPageWidth.value = width
        }
        .onAppear {
            shown = key
            editor.flushBody = { [commands] in commands.flush() }
            editor.findInBody = { [commands] in commands.findIfFocused() }
            editor.findInNote = { [commands] in commands.find() }
            editor.showVersions = { [page] in page.showHistory() }
        }
        .onChange(of: key) { old, new in
            moveWidth(from: old, to: new)
        }
        .onChange(of: model.path) { previous, _ in
            agentMarks.markRead(previous)
        }
        .onChange(of: model.id) { _, id in
            page.noteChanged()
            editor.calmWake()
            assistant.noteChanged(to: id)
        }
        .task(id: model.path) {
            await assistant.loadPrompts()
        }
        .task(id: model.path) {
            await backlinks.show(model.path)
        }
    }

    private var key: EditorWideKey {
        EditorWideKey(note: model.id, isWide: isWide)
    }

    private func column(pageWidth: CGFloat) -> some View {
        let geometry = EditorColumnGeometry(pageWidth: pageWidth, isWide: shownWide)
        let width = frozenWidth ?? geometry.width
        let contentWidth = max(0, width - EditorColumnGeometry.sidePadding * 2)
        return VStack(alignment: .leading, spacing: 0) {
            EditorBannerSlot(path: model.path, page: page)
            ZStack(alignment: .top) {
                EditorBody(commands: commands, path: model.path, collapsedSections: model.collapsedSections, topInset: overlayHeight, foldHeight: headerHeight)
                    .padding(.horizontal, EditorColumnGeometry.sidePadding - TokenSpacing.xs - RichTextEditorView.sideMargin)
                EditorHeaderOverlay(headerHeight: headerHeight) {
                    EditorHeader(model: model, page: page)
                        .onGeometryChange(for: CGFloat.self) { proxy in
                            proxy.size.height
                        } action: { height in
                            headerHeight = height
                        }
                } bars: {
                    AssistantCardSlot()
                    FormatBar(commands: commands, fold: FormatBarFold.fold(width: contentWidth))
                        .modifier(EditorQuietFade())
                        .padding(.horizontal, EditorColumnGeometry.sidePadding)
                        .padding(.bottom, TokenSpacing.m)
                }
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    overlayHeight = height
                }
            }
            .clipped()
            .contentShape(Rectangle())
        }
        .frame(width: width, alignment: .leading)
        .frame(maxHeight: .infinity, alignment: .top)
        .offset(x: geometry.leading)
        .frame(width: pageWidth, alignment: .leading)
        .clipped()
    }

    private var shownWide: Bool {
        guard let shown, shown.note == model.id else { return isWide }
        return shown.isWide
    }

    private func moveWidth(from old: EditorWideKey, to new: EditorWideKey) {
        guard old.note == new.note, old.isWide != new.isWide, lastPageWidth.value > 0 else {
            frozenWidth = nil
            shown = new
            return
        }
        if frozenWidth == nil {
            frozenWidth = EditorColumnGeometry(pageWidth: lastPageWidth.value, isWide: old.isWide).width
        }
        wideMove += 1
        let move = wideMove
        withAnimation(TokenMotion.layout(reduceMotion: reduceMotion)) {
            shown = new
        } completion: {
            guard move == wideMove else { return }
            frozenWidth = nil
        }
    }
}
