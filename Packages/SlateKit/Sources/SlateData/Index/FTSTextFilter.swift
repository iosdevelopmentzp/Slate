import Foundation
import GRDB
import SlateDomain

struct FTSTextFilter: Sendable {
    static let notes = FTSTextFilter(table: "notes_fts", columns: ["title", "body", "tags", "ticket"])
    static let files = FTSTextFilter(table: "files_fts", columns: ["name", "body"])

    let table: String
    let columns: [String]

    func rows(containing text: String) -> (sql: String, arguments: [DatabaseValue])? {
        if FTSMatchBuilder.isLong(text) {
            return ("SELECT rowid FROM \(table) WHERE \(table) MATCH ?", [FTSMatchBuilder.quote(text).databaseValue])
        }
        guard FTSMatchBuilder.hasText(text) else { return nil }
        let pattern = FTSMatchBuilder.likePattern(text).databaseValue
        let any = columns.map { "\($0) LIKE ? ESCAPE '\\'" }.joined(separator: " OR ")
        return ("SELECT rowid FROM \(table) WHERE \(any)", Array(repeating: pattern, count: columns.count))
    }

    func clauses(rowid: String, query: SearchQuery) -> (clauses: [String], arguments: [DatabaseValue]) {
        var clauses: [String] = []
        var arguments: [DatabaseValue] = []
        for text in FTSMatchBuilder.short(query.words) {
            guard let rows = rows(containing: text) else { continue }
            clauses.append("\(rowid) IN (\(rows.sql))")
            arguments += rows.arguments
        }
        for term in query.excludedTerms {
            guard let rows = rows(containing: term) else { continue }
            clauses.append("\(rowid) NOT IN (\(rows.sql))")
            arguments += rows.arguments
        }
        return (clauses, arguments)
    }
}
