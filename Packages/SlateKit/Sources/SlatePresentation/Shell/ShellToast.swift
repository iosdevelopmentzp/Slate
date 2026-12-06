import SwiftUI
import SlateUI

struct ShellToast: View {
    @Environment(Toaster.self) private var toaster
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let text = toaster.text {
                ToastView(text: text, role: toaster.role, actionTitle: toaster.actionTitle, countdown: toaster.countdown) {
                    toaster.performAction()
                }
                .frame(maxWidth: TokenLayout.popoverRegular)
                .id(toaster.serial)
                .transition(TokenMotion.revealTransition(edge: .bottom, reduceMotion: reduceMotion))
            }
        }
        .padding(.horizontal, TokenSpacing.xl)
        .padding(.bottom, TokenSpacing.xl)
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: toaster.serial)
        .animation(TokenMotion.reveal(reduceMotion: reduceMotion), value: toaster.text == nil)
    }
}

#Preview("Light") {
    ShellToast()
        .previewEnvironment()
        .frame(width: 480, height: 200, alignment: .bottom)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ShellToast()
        .previewEnvironment()
        .frame(width: 480, height: 200, alignment: .bottom)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
