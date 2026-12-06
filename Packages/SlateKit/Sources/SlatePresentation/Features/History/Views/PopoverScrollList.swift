import SwiftUI
import SlateUI

struct PopoverScrollList<Rows: RandomAccessCollection, Row: View>: View where Rows.Element: Identifiable {
    let rows: Rows
    let spacing: CGFloat
    private let row: (Rows.Element) -> Row

    @State private var contentHeight: CGFloat = 0

    init(_ rows: Rows, spacing: CGFloat, @ViewBuilder row: @escaping (Rows.Element) -> Row) {
        self.rows = rows
        self.spacing = spacing
        self.row = row
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: spacing) {
                ForEach(rows, content: row)
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                contentHeight = height
            }
        }
        .frame(height: min(contentHeight, TokenLayout.popoverNarrow))
    }
}
