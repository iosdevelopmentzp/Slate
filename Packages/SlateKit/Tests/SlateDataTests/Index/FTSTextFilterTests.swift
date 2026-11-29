import Foundation
import GRDB
import SlateDomain
import Testing
@testable import SlateData

@Suite struct FTSTextFilterTests {
    private let filter = FTSTextFilter(table: "t", columns: ["a", "b"])

    @Test func aLongTextIsAQuotedMatch() throws {
        let rows = try #require(filter.rows(containing: "792"))

        #expect(rows.sql == "SELECT rowid FROM t WHERE t MATCH ?")
        #expect(rows.arguments == [#""792""#.databaseValue])
    }

    @Test func aShortTextIsALikeOnEveryColumn() throws {
        let rows = try #require(filter.rows(containing: "2%"))

        #expect(rows.sql == #"SELECT rowid FROM t WHERE a LIKE ? ESCAPE '\' OR b LIKE ? ESCAPE '\'"#)
        #expect(rows.arguments == [#"%2\%%"#.databaseValue, #"%2\%%"#.databaseValue])
    }

    @Test func punctuationOnlyGivesNoFilter() {
        #expect(filter.rows(containing: "-") == nil)
    }

    @Test func clausesKeepShortWordsAndExcludedTerms() {
        let result = filter.clauses(rowid: "x.rowid", query: SearchQuery(terms: ["engine", "29"], excludedTerms: ["draft"]))

        #expect(result.clauses == [
            #"x.rowid IN (SELECT rowid FROM t WHERE a LIKE ? ESCAPE '\' OR b LIKE ? ESCAPE '\')"#,
            "x.rowid NOT IN (SELECT rowid FROM t WHERE t MATCH ?)",
        ])
        #expect(result.arguments.count == 3)
    }
}
