import SwiftUI
import SlateDomain
import SlateUI

struct LocationPath: View {
    let model: NoteLocationModel
    let actions: LocationActions

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(model.variants.indices, id: \.self) { index in
                row(model.variants[index])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Location")
    }

    private func row(_ items: [LocationItem]) -> some View {
        HStack(spacing: TokenSpacing.xxs) {
            ForEach(Array(items.enumerated()), id: \.element.id) { position, item in
                if position > 0 {
                    Image(systemName: "chevron.right")
                        .font(TokenFont.tag)
                        .foregroundStyle(TokenColor.textTertiary)
                }
                switch item {
                case .folder(let segment):
                    LocationSegmentButton(segment: segment, icon: position == 0 ? model.icon : nil, tint: model.tint, actions: actions)
                case .more(let hidden):
                    LocationMoreMenu(hidden: hidden, onReveal: actions.reveal)
                }
            }
        }
    }
}

#Preview("Light") {
    LocationPath(model: .preview, actions: .none)
        .frame(width: 360, alignment: .leading)
        .padding(12)
        .background(TokenColor.page)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationPath(model: .preview, actions: .none)
        .frame(width: 160, alignment: .leading)
        .padding(12)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
