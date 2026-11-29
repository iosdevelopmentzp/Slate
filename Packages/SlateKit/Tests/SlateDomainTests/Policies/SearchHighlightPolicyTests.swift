import Foundation
import Testing
@testable import SlateDomain

@Suite struct SearchHighlightPolicyTests {
    @Test func rangesMatchAnyPartOfTheTextCaseInsensitive() {
        let text = "Retain cycle in the engine; retained."

        #expect(SearchHighlightPolicy.ranges(of: ["retain"], in: text) == [NSRange(location: 0, length: 6), NSRange(location: 28, length: 6)])
        #expect(SearchHighlightPolicy.ranges(of: ["tain"], in: text) == [NSRange(location: 2, length: 4), NSRange(location: 30, length: 4)])
        #expect(SearchHighlightPolicy.ranges(of: ["792"], in: "BACK-7929") == [NSRange(location: 5, length: 3)])
        #expect(SearchHighlightPolicy.ranges(of: ["xyz"], in: text).isEmpty)
    }

    @Test func titleScorePrefersAPrefix() {
        #expect(SearchHighlightPolicy.titleScore("Retain cycle notes", words: ["retain", "cycle"]) == 2)
        #expect(SearchHighlightPolicy.titleScore("Notes on retain cycle", words: ["retain", "cycle"]) == 1)
        #expect(SearchHighlightPolicy.titleScore("Other", words: ["retain"]) == 0)
    }
}
