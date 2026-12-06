import SwiftUI
import SlateUI

struct ShellPageToolbar<Center: View, Trailing: View>: View {
    private let center: Center
    private let trailing: Trailing

    @Environment(\.shellToolbarInset) private var inset

    init(@ViewBuilder center: () -> Center, @ViewBuilder trailing: () -> Trailing) {
        self.center = center()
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
            HStack(spacing: TokenSpacing.l) {
                NoteLocationBar()
                center
                Spacer(minLength: 0)
            }
        } trailing: {
            trailing
        }
        .zoomsWindowOnDoubleClick()
    }
}

extension ShellPageToolbar where Center == EmptyView {
    init(@ViewBuilder trailing: () -> Trailing) {
        self.init(center: { EmptyView() }, trailing: trailing)
    }
}

extension ShellPageToolbar where Center == EmptyView, Trailing == EmptyView {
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
    ShellPageToolbar(center: { Text("A long note") }, trailing: { EmptyView() })
        .previewEnvironment()
        .frame(width: 560)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
