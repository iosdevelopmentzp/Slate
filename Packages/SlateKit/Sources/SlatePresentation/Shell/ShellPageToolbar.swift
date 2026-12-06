import SwiftUI
import SlateUI

struct ShellPageToolbar<Trailing: View>: View {
    private let trailing: Trailing

    @Environment(\.shellToolbarInset) private var inset

    init(@ViewBuilder trailing: () -> Trailing) {
        self.trailing = trailing()
    }

    var body: some View {
        BlockToolbar {
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                    .frame(width: inset)
                ShellHistoryButtons()
            }
        } center: {
            HStack(spacing: 0) {
                NoteLocationBar()
                Spacer(minLength: 0)
            }
        } trailing: {
            trailing
        }
        .zoomsWindowOnDoubleClick()
    }
}

extension ShellPageToolbar where Trailing == EmptyView {
    init() {
        self.init { EmptyView() }
    }
}

#Preview("Light") {
    ShellPageToolbar()
        .previewEnvironment()
        .frame(width: 560)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ShellPageToolbar()
        .previewEnvironment()
        .frame(width: 560)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
