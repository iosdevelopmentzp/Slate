import SwiftUI
import SlateDomain
import SlateUI

struct SearchResultsView: View {
    @Environment(SearchStore.self) private var search

    var body: some View {
        let set = search.resultSet
        if set.isEmpty, search.isSearching == false {
            VStack(spacing: 0) {
                empty
                Spacer(minLength: 0)
            }
        } else {
            ScrollViewReader { proxy in
                list(set)
                    .onChange(of: search.highlighted) { _, id in
                        guard let id else { return }
                        proxy.scrollTo(id)
                    }
            }
        }
    }

    @ViewBuilder
    private var empty: some View {
        if search.scope == .listed, search.listedTitle != nil {
            BlockEmpty(systemImage: "magnifyingglass", title: "No notes match.", actionTitle: "Search All Notes", size: .compact) {
                search.searchAllNotes()
            }
        } else {
            BlockEmpty(systemImage: "magnifyingglass", title: "No notes match.", size: .compact)
        }
    }

    private func list(_ set: SearchResultSet) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: TokenSpacing.s) {
                ForEach(set.groups) { group in
                    header(group.title, count: group.rows.count, isFirst: group.id == set.groups.first?.id)
                    ForEach(group.rows) { row in
                        SearchResultRow(model: row)
                            .id(row.resultID)
                    }
                }
                if set.files.isEmpty == false {
                    header("Files", count: set.files.count, isFirst: set.groups.isEmpty)
                    ForEach(set.files) { row in
                        FileSearchRow(model: row)
                            .id(row.resultID)
                    }
                }
                if let limit = set.limitText {
                    Text(limit)
                        .font(TokenFont.meta)
                        .foregroundStyle(TokenColor.textTertiary)
                        .padding(.horizontal, TokenSpacing.m)
                        .padding(.top, TokenSpacing.xs)
                }
            }
            .padding(.horizontal, TokenSpacing.l)
            .padding(.bottom, TokenSpacing.l)
        }
    }

    private func header(_ title: String, count: Int, isFirst: Bool) -> some View {
        BlockSectionHeader(title, count: count)
            .truncationMode(.middle)
            .padding(.top, isFirst ? 0 : TokenSpacing.xl - TokenSpacing.s)
    }
}

#Preview("Light") {
    SearchResultsView()
        .previewEnvironment()
        .frame(width: 320, height: 500)
        .background(TokenColor.planeList)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SearchResultsView()
        .previewEnvironment()
        .frame(width: 320, height: 500)
        .background(TokenColor.planeList)
        .preferredColorScheme(.dark)
}
