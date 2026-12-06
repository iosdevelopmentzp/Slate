import Testing
@testable import SlateUI

@MainActor
@Suite struct SearchFieldLineTests {
    @Test func theLineShowsProgressFirstThenBusy() {
        #expect(SearchFieldLine.form(progress: nil, isBusy: false) == .hidden)
        #expect(SearchFieldLine.form(progress: nil, isBusy: true) == .busy)
        #expect(SearchFieldLine.form(progress: 0.4, isBusy: true) == .fraction(0.4))
        #expect(SearchFieldLine.form(progress: 1.5, isBusy: false) == .fraction(1))
        #expect(SearchFieldLine.height == TokenSpacing.xxs)
    }
}
