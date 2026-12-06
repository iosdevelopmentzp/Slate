import SwiftUI
import SlateDomain
import SlateUI

struct EditorStatusMenu: View {
    let status: NoteStatus
    let tag: TagModel

    @Environment(EditorStore.self) private var editor

    var body: some View {
        Menu {
            ForEach(NoteStatus.allCases, id: \.self) { choice in
                Toggle(TaskStatusMapper.title(choice), isOn: Binding(
                    get: { choice == status },
                    set: { _ in Task { await editor.setStatus(choice) } }
                ))
            }
        } label: {
            BlockChip(tag.text, systemImage: tag.systemImage, tint: tag.tint.color)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .hint("Status")
        .accessibilityLabel("Status: \(tag.text)")
    }
}

#Preview("Light") {
    EditorStatusMenu(status: .active, tag: TaskLineModel.preview.statusTag)
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    EditorStatusMenu(status: .active, tag: TaskLineModel.preview.statusTag)
        .previewEnvironment()
        .padding()
        .preferredColorScheme(.dark)
}
