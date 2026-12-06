import SwiftUI
import SlateUI

struct SettingsCaption: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(TokenFont.secondary)
            .foregroundStyle(TokenColor.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Light") {
    Form {
        LabeledContent {
            BlockButton("Rebuild", size: .small) {}
        } label: {
            Text("Rebuild search")
            SettingsCaption("Reads every note again. Your notes do not change.")
        }
    }
    .formStyle(.grouped)
    .frame(width: 480)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    Form {
        LabeledContent {
            BlockButton("Rebuild", size: .small) {}
        } label: {
            Text("Rebuild search")
            SettingsCaption("Reads every note again. Your notes do not change.")
        }
    }
    .formStyle(.grouped)
    .frame(width: 480)
    .preferredColorScheme(.dark)
}
