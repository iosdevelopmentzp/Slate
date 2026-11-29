import Foundation
import Testing
@testable import SlateData

@Suite struct FTSMatchBuilderTests {
    @Test func wordsAndPhrasesBecomeQuotedTexts() {
        #expect(FTSMatchBuilder.match(terms: ["retain", "cycle"], phrases: ["audio engine"]) == #""retain" "cycle" "audio engine""#)
    }

    @Test func quotesAreDoubled() {
        #expect(FTSMatchBuilder.match(terms: [#"say"hi"#], phrases: []) == #""say""hi""#)
    }

    @Test func punctuationOnlyAndShortWordsAreLeftOut() {
        #expect(FTSMatchBuilder.match(terms: ["(", ":", "-", "ABC-123", "29"], phrases: ["..."]) == #""ABC-123""#)
    }

    @Test func shortWordsAreTheOnesWithTextUnderThreeCharacters() {
        #expect(FTSMatchBuilder.short(["29", "-", "x", "792", "a b"]) == ["29", "x"])
    }

    @Test func likePatternEscapesWildcards() {
        #expect(FTSMatchBuilder.likePattern(#"5%_\"#) == #"%5\%\_\\%"#)
    }
}
