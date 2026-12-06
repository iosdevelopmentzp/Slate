import SwiftUI
import SlateEditor
import SlateUI

struct FormatBar: View {
    let commands: EditorCommands
    let fold: FormatBarFold

    var body: some View {
        let state = commands.state
        HStack(spacing: TokenSpacing.l) {
            FormatStyleMenu(styles: FormatBarMapper.styles(for: state), name: FormatBarMapper.styleName(for: state), isEnabled: state.canFormatText || state.kind == .monospaced, commands: commands)
            if fold.showsText {
                group {
                    buttons(FormatBarMapper.textButtons(for: state))
                    FormatColorMenu(highlights: FormatBarMapper.highlightChoices(for: state), textColors: FormatBarMapper.textColorChoices(for: state), barTint: FormatBarMapper.colorBarTint(for: state), isActive: state.highlight != nil || state.textColor != nil, isEnabled: state.canFormatInline, commands: commands)
                    if fold == .lists { more(for: state) }
                }
            }
            if fold.showsLists {
                group {
                    buttons(FormatBarMapper.listButtons(for: state))
                    if fold == .inserts { more(for: state) }
                }
            }
            if fold.showsInserts {
                group {
                    buttons(FormatBarMapper.insertButtons(for: state))
                    if fold == .more { more(for: state) }
                }
            }
            if fold.showsMore {
                group {
                    buttons(FormatBarMapper.moreButtons(for: state))
                }
            }
            if fold == .text {
                more(for: state)
            }
        }
        .frame(height: TokenLayout.barHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func group<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: TokenSpacing.xs) {
            content()
        }
    }

    private func buttons(_ models: [FormatButtonModel]) -> some View {
        ForEach(models) { model in
            FormatButton(model: model, commands: commands)
        }
    }

    private func more(for state: EditorStyleState) -> some View {
        FormatMoreMenu(
            groups: FormatBarMapper.foldedGroups(fold, for: state),
            colors: fold.showsText ? nil : FormatColorChoices(highlights: FormatBarMapper.highlightChoices(for: state), textColors: FormatBarMapper.textColorChoices(for: state), isEnabled: state.canFormatInline),
            commands: commands
        )
    }
}

#Preview("Light") {
    VStack(alignment: .leading) {
        ForEach(FormatBarFold.allCases, id: \.self) { fold in
            FormatBar(commands: EditorCommands(), fold: fold)
        }
    }
    .padding()
    .frame(width: 720)
    .background(TokenColor.page)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    FormatBar(commands: EditorCommands(), fold: .inserts)
        .padding()
        .frame(width: 520)
        .background(TokenColor.page)
        .preferredColorScheme(.dark)
}
