import SwiftUI

struct ShellKeyScroll: View {
    let proxy: ScrollViewProxy
    let column: ShellColumn

    @Environment(ShellFocus.self) private var focus

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
            .onChange(of: focus.reveal) { _, reveal in
                guard let reveal else { return }
                scroll(to: reveal.target)
            }
    }

    private func scroll(to target: ShellRevealTarget) {
        switch target {
        case .source(let source) where column == .sidebar:
            if let folder = source.folder {
                proxy.scrollTo(folder)
            } else {
                proxy.scrollTo(source)
            }
        case .row(let row) where column == .list:
            switch row {
            case .folder(let folder): proxy.scrollTo(folder)
            case .note(let id): proxy.scrollTo(id)
            case .file(let path), .trash(let path): proxy.scrollTo(path)
            }
        default:
            break
        }
    }
}
