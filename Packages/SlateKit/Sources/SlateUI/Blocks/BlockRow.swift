import SwiftUI

package struct BlockRow<Content: View, Trailing: View>: View {
    package let isSelected: Bool
    package let isActiveColumn: Bool
    package let isDropTarget: Bool
    package let isFocused: Bool
    package let keepsTrailing: Bool
    package let height: CGFloat?
    package let style: BlockRowStyle
    private let action: (() -> Void)?
    private let doubleAction: (() -> Void)?
    private let content: Content
    private let trailing: Trailing
    var previewState: BlockFillState?

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.blockPress) private var press

    package init(
        isSelected: Bool = false,
        isActiveColumn: Bool = true,
        isDropTarget: Bool = false,
        isFocused: Bool = false,
        keepsTrailing: Bool = false,
        height: CGFloat? = TokenLayout.rowHeight,
        style: BlockRowStyle = .plain,
        action: (() -> Void)? = nil,
        doubleAction: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.isSelected = isSelected
        self.isActiveColumn = isActiveColumn
        self.isDropTarget = isDropTarget
        self.isFocused = isFocused
        self.keepsTrailing = keepsTrailing
        self.height = height
        self.style = style
        self.action = action
        self.doubleAction = doubleAction
        self.content = content()
        self.trailing = trailing()
    }

    package var body: some View {
        HStack(spacing: TokenSpacing.s) {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
                .opacity(showsTrailing ? 1 : 0)
                .allowsHitTesting(showsTrailing)
        }
        .padding(.horizontal, style.horizontalPadding)
        .padding(.vertical, style.verticalPadding)
        .frame(minHeight: height)
        .background {
            shape.fill(style.restFill)
            shape.fill(state.fill)
        }
        .overlay {
            if isDropTarget {
                shape.fill(TokenColor.dropFill)
                shape.strokeBorder(TokenColor.dropStroke, lineWidth: TokenColor.dropStrokeWidth)
            } else if isFocused {
                shape.strokeBorder(TokenColor.accent, lineWidth: TokenColor.focusRingWidth)
            }
        }
        .contentShape(shape)
        .opacity(isEnabled ? 1 : TokenColor.disabledOpacity)
        .animation(TokenMotion.hover(isHovered: isHovered), value: isHovered)
        .onHover { isHovered = $0 }
        .simultaneousGesture(TapGesture(count: 2).onEnded { doubleAction?() }, including: doubleAction == nil ? .none : .all)
        .simultaneousGesture(TapGesture().onEnded { action?() }, including: action == nil ? .none : .all)
        .accessibilityAddTraits(BlockRowAccess.traits(hasAction: action != nil, isSelected: isSelected))
        .modifier(BlockRowPressAction(action: action))
    }

    private var isPressed: Bool {
        press?.isPressing(hasAction: action != nil, isHovered: isHovered) ?? false
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: style.radius, style: .continuous)
    }

    private var state: BlockFillState {
        if let previewState { return previewState }
        return BlockFillState.resolve(isSelected: isSelected, isActiveColumn: isActiveColumn, isHovered: isHovered, isPressed: isPressed, isEnabled: isEnabled)
    }

    private var showsTrailing: Bool {
        keepsTrailing || ((isHovered || previewState == .hover) && isEnabled)
    }

    func previewing(_ state: BlockFillState) -> BlockRow {
        var copy = self
        copy.previewState = state
        return copy
    }
}

package extension BlockRow where Trailing == EmptyView {

    init(
        isSelected: Bool = false,
        isActiveColumn: Bool = true,
        isDropTarget: Bool = false,
        isFocused: Bool = false,
        height: CGFloat? = TokenLayout.rowHeight,
        style: BlockRowStyle = .plain,
        action: (() -> Void)? = nil,
        doubleAction: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            isSelected: isSelected,
            isActiveColumn: isActiveColumn,
            isDropTarget: isDropTarget,
            isFocused: isFocused,
            height: height,
            style: style,
            action: action,
            doubleAction: doubleAction,
            content: content
        ) {
            EmptyView()
        }
    }
}

#Preview("Light") {
    BlockRowPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    BlockRowPreview()
        .preferredColorScheme(.dark)
}

private struct BlockRowPressAction: ViewModifier {
    let action: (() -> Void)?

    func body(content: Content) -> some View {
        if let action {
            content.accessibilityAction(.default, action)
        } else {
            content
        }
    }
}

private struct BlockRowPreview: View {
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(spacing: TokenSpacing.xxs) {
                row("Rest")
                row("Hover").previewing(.hover)
                row("Pressed").previewing(.pressed)
                row("Selected", isSelected: true)
                row("Selected, other column", isSelected: true, isActiveColumn: false)
                row("Focus", isFocused: true)
                row("Drop target", isDropTarget: true)
                row("Disabled").disabled(true)
            }
            .padding(TokenSpacing.m)
            .frame(width: 240)
            .background(TokenColor.planeSidebar)
            VStack(spacing: TokenSpacing.s) {
                card("Rest")
                card("Hover").previewing(.hover)
                card("Selected", isSelected: true)
            }
            .padding(TokenSpacing.l)
            .frame(width: 320)
            .background(TokenColor.planeList)
        }
    }

    private func row(_ title: String, isSelected: Bool = false, isActiveColumn: Bool = true, isFocused: Bool = false, isDropTarget: Bool = false) -> BlockRow<some View, some View> {
        BlockRow(isSelected: isSelected, isActiveColumn: isActiveColumn, isDropTarget: isDropTarget, isFocused: isFocused) {
            Label(title, systemImage: "folder.fill")
                .font(TokenFont.body)
        } trailing: {
            BlockKeyHint("12")
        }
    }

    private func card(_ title: String, isSelected: Bool = false) -> BlockRow<some View, some View> {
        BlockRow(isSelected: isSelected, height: nil, style: .card) {
            VStack(alignment: .leading, spacing: TokenSpacing.xxs) {
                Text(title).font(TokenFont.rowTitle)
                Text("A preview of the text in two lines at most.").font(TokenFont.secondary).foregroundStyle(TokenColor.textSecondary)
            }
        } trailing: {
            BlockIconMenu(systemImage: "ellipsis", hint: "More") {
                Button("Pin") {}
            }
        }
    }
}
