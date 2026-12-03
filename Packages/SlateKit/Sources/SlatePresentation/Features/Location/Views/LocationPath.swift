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
        HStack(spacing: 1) {
            ForEach(Array(items.enumerated()), id: \.element.id) { position, item in
                if position > 0 {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.tertiary)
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
        .background(Theme.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LocationPath(model: .preview, actions: .none)
        .frame(width: 160, alignment: .leading)
        .padding(12)
        .background(Theme.surface)
        .preferredColorScheme(.dark)
}
